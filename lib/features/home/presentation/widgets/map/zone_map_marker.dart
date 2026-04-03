import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';

class ZoneMapMarker extends StatelessWidget {
  const ZoneMapMarker({
    super.key,
    required this.riskLevel,
    required this.isSelected,
    required this.onTap,
  });

  final RiskLevel riskLevel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (riskLevel) {
      RiskLevel.low => AppColors.success,
      RiskLevel.medium => AppColors.warning,
      RiskLevel.high => AppColors.danger,
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: isSelected ? 42 : 36,
        height: isSelected ? 42 : 36,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.primaryDark : AppColors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.14),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          Icons.location_on_rounded,
          color: color,
          size: isSelected ? 28 : 24,
        ),
      ),
    );
  }
}
