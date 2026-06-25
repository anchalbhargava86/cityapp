import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';

class HandymanCategoryBar extends StatelessWidget {
  final HandymanCategory? selected;
  final ValueChanged<HandymanCategory?> onChanged;

  const HandymanCategoryBar({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cats = <HandymanCategory?, _Meta>{
      null: _Meta('All', '🔧'),
      HandymanCategory.electrical: _Meta('Electrical', '⚡'),
      HandymanCategory.plumbing: _Meta('Plumbing', '🚿'),
      HandymanCategory.carpentry: _Meta('Carpentry', '🪚'),
      HandymanCategory.painting: _Meta('Painting', '🖌️'),
      HandymanCategory.acRepair: _Meta('AC Repair', '❄️'),
      HandymanCategory.pestControl: _Meta('Pest Control', '🐜'),
      HandymanCategory.applianceRepair: _Meta('Appliances', '🔌'),
      HandymanCategory.welding: _Meta('Welding', '🔥'),
    };

    return Container(
      color: AppColors.surface,
      child: SizedBox(
        height: 64,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          children: cats.entries.map((e) {
            final isSelected = selected == e.key;
            return GestureDetector(
              onTap: () => onChanged(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(e.value.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(e.value.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : AppColors.textSecondary)),
                ]),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _Meta { final String label; final String emoji; const _Meta(this.label, this.emoji); }
