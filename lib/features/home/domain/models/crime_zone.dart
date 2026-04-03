enum RiskLevel { low, medium, high }

extension RiskLevelLabel on RiskLevel {
  String get label => switch (this) {
    RiskLevel.low => 'Bajo',
    RiskLevel.medium => 'Medio',
    RiskLevel.high => 'Alto',
  };

  int get priority => switch (this) {
    RiskLevel.low => 1,
    RiskLevel.medium => 2,
    RiskLevel.high => 3,
  };
}

class CrimeZone {
  const CrimeZone({
    required this.id,
    required this.title,
    required this.district,
    required this.riskLevel,
    required this.activeReports,
    required this.resolutionRate,
    required this.trendLabel,
    required this.summary,
    required this.latitude,
    required this.longitude,
    required this.mapX,
    required this.mapY,
  });

  final String id;
  final String title;
  final String district;
  final RiskLevel riskLevel;
  final int activeReports;
  final int resolutionRate;
  final String trendLabel;
  final String summary;
  final double latitude;
  final double longitude;
  final double mapX;
  final double mapY;
}
