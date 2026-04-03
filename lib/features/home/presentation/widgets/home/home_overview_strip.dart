import 'package:flutter/material.dart';
import 'package:safe_place/core/config/app_config.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class HomeOverviewStrip extends StatelessWidget {
  const HomeOverviewStrip({
    super.key,
    required this.currentUserName,
    required this.highRiskCount,
    required this.mediumRiskCount,
    required this.lowRiskCount,
  });

  final String currentUserName;
  final int highRiskCount;
  final int mediumRiskCount;
  final int lowRiskCount;

  @override
  Widget build(BuildContext context) {
    return SafePlaceSurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 620;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Monitoreo de zonas',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  _LiveStatusPill(isGoogleReady: AppConfig.hasGoogleMapsApiKey),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                currentUserName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              if (isCompact)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickStat(
                      label: 'Alto',
                      value: '$highRiskCount',
                      color: AppColors.danger,
                    ),
                    _QuickStat(
                      label: 'Medio',
                      value: '$mediumRiskCount',
                      color: AppColors.warning,
                    ),
                    _QuickStat(
                      label: 'Bajo',
                      value: '$lowRiskCount',
                      color: AppColors.success,
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _QuickStat(
                        label: 'Alto',
                        value: '$highRiskCount',
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickStat(
                        label: 'Medio',
                        value: '$mediumRiskCount',
                        color: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _QuickStat(
                        label: 'Bajo',
                        value: '$lowRiskCount',
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveStatusPill extends StatelessWidget {
  const _LiveStatusPill({required this.isGoogleReady});

  final bool isGoogleReady;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isGoogleReady ? Icons.check_circle_rounded : Icons.map_outlined,
            size: 16,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 8),
          Text(
            isGoogleReady ? 'Maps ready' : 'Demo map',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
