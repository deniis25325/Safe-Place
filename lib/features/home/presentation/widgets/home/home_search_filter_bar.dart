import 'package:flutter/material.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/presentation/controllers/home_controller.dart';
import 'package:safe_place/features/home/presentation/widgets/risk_filter_chips.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';

class HomeSearchFilterBar extends StatelessWidget {
  const HomeSearchFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterSelected,
    required this.onSearchChanged,
    required this.resultCount,
  });

  final CrimeFilter selectedFilter;
  final ValueChanged<CrimeFilter> onFilterSelected;
  final ValueChanged<String> onSearchChanged;
  final int resultCount;

  @override
  Widget build(BuildContext context) {
    return SafePlaceSurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Buscar zona',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: RiskFilterChips(
                    selectedFilter: selectedFilter,
                    onSelected: onFilterSelected,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.grid_view_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$resultCount',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
