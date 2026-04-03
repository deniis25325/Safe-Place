import 'package:safe_place/features/home/domain/models/crime_zone.dart';

class ZoneAlertSettings {
  const ZoneAlertSettings({
    this.enabled = true,
    this.alertHighRisk = true,
    this.alertMediumRisk = true,
    this.alertLowRisk = false,
    this.radiusMeters = 1200,
    this.backgroundMonitoringEnabled = false,
  });

  final bool enabled;
  final bool alertHighRisk;
  final bool alertMediumRisk;
  final bool alertLowRisk;
  final double radiusMeters;
  final bool backgroundMonitoringEnabled;

  bool acceptsRiskLevel(RiskLevel level) {
    if (!enabled) {
      return false;
    }

    return switch (level) {
      RiskLevel.high => alertHighRisk,
      RiskLevel.medium => alertMediumRisk,
      RiskLevel.low => alertLowRisk,
    };
  }

  ZoneAlertSettings copyWith({
    bool? enabled,
    bool? alertHighRisk,
    bool? alertMediumRisk,
    bool? alertLowRisk,
    double? radiusMeters,
    bool? backgroundMonitoringEnabled,
  }) {
    return ZoneAlertSettings(
      enabled: enabled ?? this.enabled,
      alertHighRisk: alertHighRisk ?? this.alertHighRisk,
      alertMediumRisk: alertMediumRisk ?? this.alertMediumRisk,
      alertLowRisk: alertLowRisk ?? this.alertLowRisk,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      backgroundMonitoringEnabled:
          backgroundMonitoringEnabled ?? this.backgroundMonitoringEnabled,
    );
  }
}
