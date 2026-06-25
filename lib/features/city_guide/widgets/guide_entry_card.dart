import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../models/city_guide_entry.dart';

class GuideEntryCard extends StatelessWidget {
  final CityGuideEntry entry;
  final bool showHindi;
  final VoidCallback onTap;

  const GuideEntryCard({super.key, required this.entry, required this.showHindi, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Photo / emoji thumb
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              child: entry.photoUrls.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: entry.photoUrls.first,
                      width: 110, height: 110, fit: BoxFit.cover,
                      placeholder: (_, __) => _emojiThumb(entry.category),
                      errorWidget: (_, __, ___) => _emojiThumb(entry.category),
                    )
                  : _emojiThumb(entry.category),
            ),

            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category badge
                    Row(children: [
                      _CategoryBadge(category: entry.category),
                      if (entry.isOfflineCached) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.offline_pin, size: 12, color: AppColors.secondary),
                      ],
                    ]),
                    const SizedBox(height: 6),

                    // Name
                    Text(
                      showHindi && entry.nameHindi.isNotEmpty ? entry.nameHindi : entry.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Locality
                    const SizedBox(height: 3),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textSecondary),
                      const SizedBox(width: 3),
                      Text(entry.locality, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    ]),

                    // Description
                    const SizedBox(height: 6),
                    Text(
                      showHindi && entry.descriptionHindi.isNotEmpty ? entry.descriptionHindi : entry.description,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    const SizedBox(height: 8),

                    // Bottom row: rating + timings or price
                    Row(children: [
                      if (entry.rating > 0) ...[
                        const Icon(Icons.star, size: 13, color: Color(0xFFFFA000)),
                        const SizedBox(width: 3),
                        Text('${entry.rating.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 10),
                      ],
                      if (entry.timings != null)
                        Expanded(child: Text(entry.timings!, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (entry.priceRange != null)
                        Text(entry.priceRange!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.success)),
                    ]),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: AppColors.textHint),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emojiThumb(GuideCategory cat) {
    final emoji = switch (cat) {
      GuideCategory.monument => '🕌', GuideCategory.temple => '🛕',
      GuideCategory.restaurant => '🍽️', GuideCategory.streetFood => '🥘',
      GuideCategory.hotel => '🏨', GuideCategory.market => '🛍️',
      GuideCategory.hospital => '🏥', GuideCategory.atm => '🏧',
      GuideCategory.petrolPump => '⛽',
    };
    return Container(
      width: 110, height: 110, color: AppColors.surfaceVariant,
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 36))),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  final GuideCategory category;
  const _CategoryBadge({required this.category});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (category) {
      GuideCategory.monument => ('Monument', const Color(0xFF6A1B9A)),
      GuideCategory.temple => ('Temple', const Color(0xFFE65100)),
      GuideCategory.restaurant => ('Dining', AppColors.success),
      GuideCategory.streetFood => ('Street Food', const Color(0xFFF57C00)),
      GuideCategory.hotel => ('Hotel', AppColors.secondary),
      GuideCategory.market => ('Market', const Color(0xFF1565C0)),
      _ => ('Place', AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(5)),
      child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600)),
    );
  }
}
