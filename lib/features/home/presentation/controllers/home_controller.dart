import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:safe_place/features/alerts/data/local_zone_notification_service.dart';
import 'package:safe_place/features/alerts/domain/models/zone_alert_settings.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/domain/models/user_map_location.dart';
import 'package:safe_place/features/home/domain/repositories/crime_repository.dart';

enum CrimeFilter { all, low, medium, high }

extension CrimeFilterLabel on CrimeFilter {
  String get label => switch (this) {
    CrimeFilter.all => 'Todas',
    CrimeFilter.low => 'Bajo',
    CrimeFilter.medium => 'Medio',
    CrimeFilter.high => 'Alto',
  };
}

class HomeController extends ChangeNotifier {
  HomeController(this._crimeRepository, this._notificationService) {
    _zones = _crimeRepository.getZones();
    _selectedZoneId = _zones.isEmpty ? null : _zones.first.id;
  }

  final CrimeRepository _crimeRepository;
  final LocalZoneNotificationService _notificationService;

  late final List<CrimeZone> _zones;
  CrimeFilter _selectedFilter = CrimeFilter.all;
  String _searchQuery = '';
  String? _selectedZoneId;
  UserMapLocation? _userLocation;
  int _locationFocusRequest = 0;
  bool _isLocatingUser = false;
  bool _isBackgroundMonitoringActive = false;
  String? _lastNotifiedZoneId;
  ZoneAlertSettings _activeAlertSettings = const ZoneAlertSettings();
  StreamSubscription<Position>? _positionSubscription;

  CrimeFilter get selectedFilter => _selectedFilter;
  UserMapLocation? get userLocation => _userLocation;
  int get locationFocusRequest => _locationFocusRequest;
  bool get isLocatingUser => _isLocatingUser;
  bool get isBackgroundMonitoringActive => _isBackgroundMonitoringActive;

  List<CrimeZone> get visibleZones {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final filtered = _zones.where((zone) {
      final matchesFilter = switch (_selectedFilter) {
        CrimeFilter.all => true,
        CrimeFilter.low => zone.riskLevel == RiskLevel.low,
        CrimeFilter.medium => zone.riskLevel == RiskLevel.medium,
        CrimeFilter.high => zone.riskLevel == RiskLevel.high,
      };

      final matchesQuery =
          normalizedQuery.isEmpty ||
          zone.title.toLowerCase().contains(normalizedQuery) ||
          zone.district.toLowerCase().contains(normalizedQuery);

      return matchesFilter && matchesQuery;
    }).toList();

    filtered.sort(
      (a, b) => b.riskLevel.priority.compareTo(a.riskLevel.priority),
    );
    return filtered;
  }

  CrimeZone? get selectedZone {
    final candidates = visibleZones;
    if (candidates.isEmpty) {
      return null;
    }

    return candidates.firstWhere(
      (zone) => zone.id == _selectedZoneId,
      orElse: () => candidates.first,
    );
  }

  int get highRiskCount =>
      _zones.where((zone) => zone.riskLevel == RiskLevel.high).length;

  int get mediumRiskCount =>
      _zones.where((zone) => zone.riskLevel == RiskLevel.medium).length;

  int get lowRiskCount =>
      _zones.where((zone) => zone.riskLevel == RiskLevel.low).length;

  void setFilter(CrimeFilter filter) {
    if (_selectedFilter == filter) {
      return;
    }

    _selectedFilter = filter;
    _keepSelectionVisible();
    notifyListeners();
  }

  void updateSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }

    _searchQuery = value;
    _keepSelectionVisible();
    notifyListeners();
  }

  void selectZone(String zoneId) {
    if (_selectedZoneId == zoneId) {
      return;
    }

    _selectedZoneId = zoneId;
    notifyListeners();
  }

  Future<String?> focusOnUserLocation() async {
    if (_isLocatingUser) {
      return null;
    }

    _isLocatingUser = true;
    notifyListeners();

    try {
      final permissionMessage = await _ensureLocationReady(
        requestBackgroundPermission: false,
      );
      if (permissionMessage != null) {
        return permissionMessage;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      _userLocation = UserMapLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      _locationFocusRequest++;
      return null;
    } catch (_) {
      return 'No pudimos obtener tu ubicacion actual. Intenta nuevamente.';
    } finally {
      _isLocatingUser = false;
      notifyListeners();
    }
  }

  String? buildZoneAlertMessage(ZoneAlertSettings settings) {
    final userLocation = _userLocation;
    if (userLocation == null || !settings.enabled) {
      return null;
    }

    final nearbyAlert = _findNearestAlertZone(userLocation, settings);
    if (nearbyAlert == null) {
      return null;
    }

    return 'Alerta: estas a ${nearbyAlert.distanceMeters.round()} m de '
        '${nearbyAlert.zone.title}, zona de riesgo '
        '${nearbyAlert.zone.riskLevel.label.toLowerCase()}.';
  }

  Future<String?> syncBackgroundMonitoring(ZoneAlertSettings settings) async {
    _activeAlertSettings = settings;

    if (!settings.enabled || !settings.backgroundMonitoringEnabled) {
      await _stopBackgroundMonitoring();
      return null;
    }

    final permissionMessage = await _ensureLocationReady(
      requestBackgroundPermission: true,
    );
    if (permissionMessage != null) {
      await _stopBackgroundMonitoring();
      return permissionMessage;
    }

    if (_positionSubscription != null) {
      _isBackgroundMonitoringActive = true;
      notifyListeners();
      return null;
    }

    await _notificationService.initialize();

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: _buildBackgroundLocationSettings(),
    ).listen(_handleBackgroundPosition);

    _isBackgroundMonitoringActive = true;
    notifyListeners();
    return null;
  }

  void _keepSelectionVisible() {
    final currentVisibleZones = visibleZones;
    if (currentVisibleZones.isEmpty) {
      _selectedZoneId = null;
      return;
    }

    if (!currentVisibleZones.any((zone) => zone.id == _selectedZoneId)) {
      _selectedZoneId = currentVisibleZones.first.id;
    }
  }

  Future<String?> _ensureLocationReady({
    required bool requestBackgroundPermission,
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return 'Activa el GPS del telefono para usar el monitoreo de zonas.';
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (requestBackgroundPermission &&
        permission == LocationPermission.whileInUse) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      return 'Necesitamos permiso de ubicacion para monitorear zonas cercanas.';
    }

    if (permission == LocationPermission.deniedForever) {
      return 'La ubicacion esta bloqueada. Activa "Siempre" desde ajustes del sistema.';
    }

    if (requestBackgroundPermission &&
        permission != LocationPermission.always) {
      return 'Para alertas en segundo plano, cambia el permiso de ubicacion a "Siempre".';
    }

    return null;
  }

  Future<void> _stopBackgroundMonitoring() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    _lastNotifiedZoneId = null;
    if (_isBackgroundMonitoringActive) {
      _isBackgroundMonitoringActive = false;
      notifyListeners();
    }
  }

  void _handleBackgroundPosition(Position position) {
    _userLocation = UserMapLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
    _locationFocusRequest++;

    final userLocation = _userLocation;
    final nearbyAlert = userLocation == null
        ? null
        : _findNearestAlertZone(userLocation, _activeAlertSettings);

    if (nearbyAlert == null) {
      _lastNotifiedZoneId = null;
      notifyListeners();
      return;
    }

    if (_lastNotifiedZoneId != nearbyAlert.zone.id) {
      _lastNotifiedZoneId = nearbyAlert.zone.id;
      _notificationService.showZoneAlert(
        zone: nearbyAlert.zone,
        distanceMeters: nearbyAlert.distanceMeters,
      );
    }

    notifyListeners();
  }

  LocationSettings _buildBackgroundLocationSettings() {
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 80,
        intervalDuration: const Duration(seconds: 20),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Safe Place activo',
          notificationText:
              'Monitoreando zonas cercanas para avisarte si cambia el riesgo.',
          notificationChannelName: 'Monitoreo Safe Place',
          setOngoing: true,
        ),
      );
    }

    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.otherNavigation,
        distanceFilter: 80,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      );
    }

    return const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 80,
    );
  }

  _NearbyZoneAlert? _findNearestAlertZone(
    UserMapLocation userLocation,
    ZoneAlertSettings settings,
  ) {
    _NearbyZoneAlert? nearestAlert;

    for (final zone in _zones) {
      if (!settings.acceptsRiskLevel(zone.riskLevel)) {
        continue;
      }

      final distance = Geolocator.distanceBetween(
        userLocation.latitude,
        userLocation.longitude,
        zone.latitude,
        zone.longitude,
      );

      if (distance > settings.radiusMeters) {
        continue;
      }

      if (nearestAlert == null || distance < nearestAlert.distanceMeters) {
        nearestAlert = _NearbyZoneAlert(zone: zone, distanceMeters: distance);
      }
    }

    return nearestAlert;
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}

class _NearbyZoneAlert {
  const _NearbyZoneAlert({required this.zone, required this.distanceMeters});

  final CrimeZone zone;
  final double distanceMeters;
}
