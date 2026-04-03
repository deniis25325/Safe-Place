import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/home/domain/models/user_map_location.dart';
import 'package:safe_place/features/home/presentation/widgets/map/map_action_menu.dart';
import 'package:safe_place/features/home/presentation/widgets/map/map_overlay_chip.dart';
import 'package:safe_place/features/home/presentation/widgets/map/selected_zone_preview_card.dart';

class GoogleCrimeMapScene extends StatefulWidget {
  const GoogleCrimeMapScene({
    super.key,
    required this.zones,
    required this.selectedZone,
    required this.userLocation,
    required this.locationFocusRequest,
    required this.onZoneSelected,
    required this.onLocateUserPressed,
  });

  final List<CrimeZone> zones;
  final CrimeZone? selectedZone;
  final UserMapLocation? userLocation;
  final int locationFocusRequest;
  final ValueChanged<String> onZoneSelected;
  final VoidCallback onLocateUserPressed;

  @override
  State<GoogleCrimeMapScene> createState() => _GoogleCrimeMapSceneState();
}

class _GoogleCrimeMapSceneState extends State<GoogleCrimeMapScene> {
  final Completer<GoogleMapController> _mapController = Completer();

  static const _defaultTarget = LatLng(-33.4489, -70.6693);
  static const _initialZoom = 11.8;

  @override
  void didUpdateWidget(covariant GoogleCrimeMapScene oldWidget) {
    super.didUpdateWidget(oldWidget);

    final nextZone = widget.selectedZone;
    if (nextZone != null && oldWidget.selectedZone?.id != nextZone.id) {
      _animateToZone(nextZone);
    }

    if (oldWidget.locationFocusRequest != widget.locationFocusRequest &&
        widget.userLocation != null) {
      _animateToUser(widget.userLocation!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final initialZone = widget.selectedZone;

    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: initialZone == null
                    ? _defaultTarget
                    : LatLng(initialZone.latitude, initialZone.longitude),
                zoom: _initialZoom,
              ),
              mapType: MapType.normal,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              myLocationEnabled: widget.userLocation != null,
              compassEnabled: false,
              mapToolbarEnabled: false,
              markers: _buildMarkers(),
              polygons: _buildPolygons(),
              onMapCreated: (controller) {
                if (!_mapController.isCompleted) {
                  _mapController.complete(controller);
                }
              },
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: MapOverlayChip(
              icon: Icons.map_rounded,
              label: '${widget.zones.length} zonas',
            ),
          ),
          Positioned(
            right: 14,
            bottom: widget.selectedZone == null ? 14 : 120,
            child: MapCenterButton(onPressed: widget.onLocateUserPressed),
          ),
          if (widget.selectedZone != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 14,
              child: SelectedZonePreviewCard(zone: widget.selectedZone!),
            ),
        ],
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    return widget.zones.map((zone) {
      return Marker(
        markerId: MarkerId(zone.id),
        position: LatLng(zone.latitude, zone.longitude),
        infoWindow: InfoWindow(title: zone.title, snippet: zone.district),
        icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(zone.riskLevel)),
        onTap: () => widget.onZoneSelected(zone.id),
      );
    }).toSet()..addAll(_buildUserMarker());
  }

  Set<Marker> _buildUserMarker() {
    final userLocation = widget.userLocation;
    if (userLocation == null) {
      return {};
    }

    return {
      Marker(
        markerId: const MarkerId('user-location'),
        position: LatLng(userLocation.latitude, userLocation.longitude),
        infoWindow: const InfoWindow(title: 'Tu ubicacion'),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        zIndexInt: 2,
      ),
    };
  }

  Set<Polygon> _buildPolygons() {
    return widget.zones.indexed.map((entry) {
      final index = entry.$1;
      final zone = entry.$2;
      final isSelected = zone.id == widget.selectedZone?.id;

      return Polygon(
        polygonId: PolygonId('zone-${zone.id}'),
        points: _zonePolygonPoints(zone, index),
        consumeTapEvents: true,
        strokeWidth: isSelected ? 3 : 2,
        strokeColor: isSelected
            ? AppColors.primaryDark
            : AppColors.white.withValues(alpha: 0.95),
        fillColor: _zoneColor(
          zone.riskLevel,
        ).withValues(alpha: isSelected ? 0.40 : 0.26),
        onTap: () => widget.onZoneSelected(zone.id),
      );
    }).toSet();
  }

  List<LatLng> _zonePolygonPoints(CrimeZone zone, int index) {
    final lat = zone.latitude;
    final lng = zone.longitude;
    final latRadius = 0.009 + (index.isEven ? 0.002 : 0.0);
    final lngRadius = 0.012 + ((index % 3) * 0.0015);

    return [
      LatLng(lat + latRadius, lng - lngRadius * 0.25),
      LatLng(lat + latRadius * 0.55, lng + lngRadius),
      LatLng(lat - latRadius * 0.42, lng + lngRadius * 0.9),
      LatLng(lat - latRadius, lng + lngRadius * 0.1),
      LatLng(lat - latRadius * 0.52, lng - lngRadius),
      LatLng(lat + latRadius * 0.48, lng - lngRadius * 0.92),
    ];
  }

  Future<void> _animateToZone(CrimeZone zone) async {
    if (!_mapController.isCompleted) {
      return;
    }

    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(zone.latitude, zone.longitude), 13.4),
    );
  }

  Future<void> _animateToUser(UserMapLocation location) async {
    if (!_mapController.isCompleted) {
      return;
    }

    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        15.6,
      ),
    );
  }

  double _markerHue(RiskLevel level) {
    return switch (level) {
      RiskLevel.low => BitmapDescriptor.hueGreen,
      RiskLevel.medium => BitmapDescriptor.hueYellow,
      RiskLevel.high => BitmapDescriptor.hueRed,
    };
  }

  Color _zoneColor(RiskLevel level) {
    return switch (level) {
      RiskLevel.low => AppColors.success,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.high => AppColors.danger,
    };
  }
}
