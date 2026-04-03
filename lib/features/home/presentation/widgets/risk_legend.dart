import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class RiskLegend extends StatelessWidget {
  const RiskLegend({
    super.key,
    required this.highCount,
    required this.mediumCount,
    required this.lowCount,
  });

  final int highCount;
  final int mediumCount;
  final int lowCount;

  @override
  Widget build(BuildContext context) {
    return SafePlaceSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        children: [
          _LegendItem(color: AppColors.danger, label: 'Alto', count: highCount),
          _LegendItem(
            color: AppColors.warning,
            label: 'Medio',
            count: mediumCount,
          ),
          _LegendItem(color: AppColors.success, label: 'Bajo', count: lowCount),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text('$label ($count)', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
