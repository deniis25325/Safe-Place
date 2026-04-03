import 'package:flutter/foundation.dart';
import 'package:safe_place/features/reports/domain/models/safety_report.dart';

class ReportController extends ChangeNotifier {
  final List<SafetyReport> _reports = [];

  List<SafetyReport> get reports => List.unmodifiable(_reports.reversed);

  void addReport({
    required String reporterName,
    required String zoneTitle,
    required SafetyReportType type,
    required String description,
    String? videoPath,
  }) {
    final report = SafetyReport(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      reporterName: reporterName,
      zoneTitle: zoneTitle,
      type: type,
      description: description.trim(),
      createdAt: DateTime.now(),
      statusLabel: 'En revision',
      videoPath: videoPath,
    );

    _reports.add(report);
    notifyListeners();
  }
}
