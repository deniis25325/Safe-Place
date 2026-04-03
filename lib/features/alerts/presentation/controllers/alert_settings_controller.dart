import 'package:flutter/foundation.dart';
import 'package:safe_place/features/alerts/domain/models/zone_alert_settings.dart';

class AlertSettingsController extends ChangeNotifier {
  ZoneAlertSettings _settings = const ZoneAlertSettings();

  ZoneAlertSettings get settings => _settings;

  void toggleEnabled(bool enabled) {
    _settings = _settings.copyWith(enabled: enabled);
    notifyListeners();
  }

  void toggleHighRisk(bool enabled) {
    _settings = _settings.copyWith(alertHighRisk: enabled);
    notifyListeners();
  }

  void toggleMediumRisk(bool enabled) {
    _settings = _settings.copyWith(alertMediumRisk: enabled);
    notifyListeners();
  }

  void toggleLowRisk(bool enabled) {
    _settings = _settings.copyWith(alertLowRisk: enabled);
    notifyListeners();
  }

  void updateRadius(double radiusMeters) {
    _settings = _settings.copyWith(radiusMeters: radiusMeters);
    notifyListeners();
  }

  void toggleBackgroundMonitoring(bool enabled) {
    _settings = _settings.copyWith(backgroundMonitoringEnabled: enabled);
    notifyListeners();
  }
}
