import 'package:flutter/material.dart';
import 'package:safe_place/features/home/presentation/controllers/home_controller.dart';

class RiskFilterChips extends StatelessWidget {
  const RiskFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  final CrimeFilter selectedFilter;
  final ValueChanged<CrimeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: CrimeFilter.values.map((filter) {
        return ChoiceChip(
          label: Text(filter.label),
          selected: selectedFilter == filter,
          onSelected: (_) => onSelected(filter),
        );
      }).toList(),
    );
  }
}
