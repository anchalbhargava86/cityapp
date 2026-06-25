import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';

class PropertyFilterBar extends StatelessWidget {
  final PropertyType? selected;
  final ValueChanged<PropertyType?> onChanged;

  const PropertyFilterBar({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final filters = <String, PropertyType?>{
      'All': null,
      'Rent': PropertyType.residentialRent,
      'Sale': PropertyType.residentialSale,
      'PG / Hostel': PropertyType.pgHostel,
      'Commercial': PropertyType.commercial,
    };

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: filters.entries.map((e) {
          final isSelected = selected == e.value;
          return GestureDetector(
            onTap: () => onChanged(e.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border),
              ),
              child: Text(
                e.key,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
