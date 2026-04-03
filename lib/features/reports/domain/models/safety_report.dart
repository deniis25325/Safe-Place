import 'package:safe_place/features/home/domain/models/crime_zone.dart';

enum SafetyReportType {
  suspiciousActivity,
  theft,
  violence,
  harassment,
  emergency,
  other,
}

extension SafetyReportTypeLabel on SafetyReportType {
  String get label => switch (this) {
    SafetyReportType.suspiciousActivity => 'Actividad sospechosa',
    SafetyReportType.theft => 'Robo o hurto',
    SafetyReportType.violence => 'Agresion',
    SafetyReportType.harassment => 'Acoso',
    SafetyReportType.emergency => 'Emergencia',
    SafetyReportType.other => 'Otro',
  };
}

class SafetyReport {
  const SafetyReport({
    required this.id,
    required this.reporterName,
    required this.zoneTitle,
    required this.type,
    required this.description,
    required this.createdAt,
    required this.statusLabel,
    this.videoPath,
  });

  final String id;
  final String reporterName;
  final String zoneTitle;
  final SafetyReportType type;
  final String description;
  final DateTime createdAt;
  final String statusLabel;
  final String? videoPath;

  bool get hasVideo => videoPath != null && videoPath!.isNotEmpty;

  static String resolveZoneTitle(CrimeZone? zone) {
    return zone?.title ?? 'Zona no especificada';
  }
}
