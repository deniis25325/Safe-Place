import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/reports/domain/models/safety_report.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class ReportHistoryScreen extends StatelessWidget {
  const ReportHistoryScreen({super.key, required this.reportController});

  final ReportController reportController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.homeBackgroundTop,
              AppColors.homeBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: reportController,
            builder: (context, _) {
              final reports = reportController.reports;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Volver',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Historial de denuncias',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (reports.isEmpty)
                    const SafePlaceSurfaceCard(
                      child: Text(
                        'Aun no hay denuncias. Puedes crear una desde el menu superior.',
                      ),
                    )
                  else
                    ...reports.map(
                      (report) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ReportHistoryCard(report: report),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ReportHistoryCard extends StatelessWidget {
  const _ReportHistoryCard({required this.report});

  final SafetyReport report;

  @override
  Widget build(BuildContext context) {
    return SafePlaceSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  report.type.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusPill(label: report.statusLabel),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.zoneTitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            report.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MetaChip(
                icon: Icons.schedule_rounded,
                label:
                    '${report.createdAt.day.toString().padLeft(2, '0')}/'
                    '${report.createdAt.month.toString().padLeft(2, '0')} '
                    '${report.createdAt.hour.toString().padLeft(2, '0')}:'
                    '${report.createdAt.minute.toString().padLeft(2, '0')}',
              ),
              if (report.hasVideo)
                const _MetaChip(
                  icon: Icons.videocam_rounded,
                  label: 'Video adjunto',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.warning,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryDark),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
