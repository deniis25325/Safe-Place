import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class CrimeZoneCard extends StatelessWidget {
  const CrimeZoneCard({
    super.key,
    required this.zone,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
  });

  final CrimeZone zone;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final riskColor = switch (zone.riskLevel) {
      RiskLevel.low => AppColors.success,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.high => AppColors.danger,
    };
    final radius = compact ? 22.0 : 28.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.10),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
          ],
        ),
        child: SafePlaceSurfaceCard(
          radius: radius,
          padding: EdgeInsets.all(compact ? 16 : 20),
          borderColor: isSelected ? AppColors.primary : AppColors.outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          zone.title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          zone.district,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: riskColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      'Riesgo ${zone.riskLevel.label.toLowerCase()}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 12 : 16),
              Text(
                zone.summary,
                maxLines: compact ? 2 : null,
                overflow: compact ? TextOverflow.ellipsis : TextOverflow.visible,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(height: compact ? 12 : 16),
              if (compact)
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _DetailChip(
                            icon: Icons.warning_amber_rounded,
                            label: '${zone.activeReports} activos',
                            compact: true,
                          ),
                          _DetailChip(
                            icon: Icons.trending_up_rounded,
                            label: zone.trendLabel,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                  ],
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _DetailChip(
                      icon: Icons.warning_amber_rounded,
                      label: '${zone.activeReports} reportes activos',
                    ),
                    _DetailChip(
                      icon: Icons.shield_outlined,
                      label: '${zone.resolutionRate}% de resolucion',
                    ),
                    _DetailChip(
                      icon: Icons.trending_up_rounded,
                      label: zone.trendLabel,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 16 : 18, color: AppColors.primaryDark),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
