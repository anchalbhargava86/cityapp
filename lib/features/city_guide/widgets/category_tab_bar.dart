import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../models/city_guide_entry.dart';

class CategoryTabBar extends StatelessWidget {
  final GuideCategory? selected;
  final ValueChanged<GuideCategory?> onChanged;
  final bool showHindi;

  const CategoryTabBar({super.key, required this.selected, required this.onChanged, this.showHindi = false});

  @override
  Widget build(BuildContext context) {
    final categories = <GuideCategory?, _CatMeta>{
      null: _CatMeta('All', 'सभी', '🗺️'),
      GuideCategory.monument: _CatMeta('Monuments', 'स्मारक', '🕌'),
      GuideCategory.temple: _CatMeta('Temples', 'मंदिर', '🛕'),
      GuideCategory.restaurant: _CatMeta('Dining', 'भोजन', '🍽️'),
      GuideCategory.streetFood: _CatMeta('Street Food', 'स्ट्रीट फूड', '🥘'),
      GuideCategory.hotel: _CatMeta('Hotels', 'होटल', '🏨'),
      GuideCategory.market: _CatMeta('Markets', 'बाज़ार', '🛍️'),
    };

    return Container(
      color: AppColors.surface,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        children: categories.entries.map((e) {
          final isSelected = selected == e.key;
          return GestureDetector(
            onTap: () => onChanged(e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.secondary : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? AppColors.secondary : AppColors.border),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(e.value.emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 5),
                Text(
                  showHindi ? e.value.hindi : e.value.english,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : AppColors.textSecondary),
                ),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CatMeta {
  final String english;
  final String hindi;
  final String emoji;
  const _CatMeta(this.english, this.hindi, this.emoji);
}
