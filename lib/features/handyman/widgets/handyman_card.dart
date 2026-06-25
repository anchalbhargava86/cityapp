import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';

class HandymanCard extends StatelessWidget {
  final ServiceProvider provider;
  final VoidCallback onTap;

  const HandymanCard({super.key, required this.provider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: provider.isAvailable ? AppColors.border : AppColors.border.withOpacity(0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Avatar with availability dot
            Stack(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primaryLight,
                  backgroundImage: provider.photoUrl != null ? NetworkImage(provider.photoUrl!) : null,
                  child: provider.photoUrl == null
                      ? Text(provider.name[0].toUpperCase(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.primary))
                      : null,
                ),
                Positioned(
                  bottom: 1, right: 1,
                  child: Container(
                    width: 13, height: 13,
                    decoration: BoxDecoration(
                      color: provider.isAvailable ? AppColors.success : AppColors.textHint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text(provider.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis),
                  ),
                  if (provider.isAadhaarVerified) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: AppColors.verified, size: 16),
                  ],
                ]),
                const SizedBox(height: 4),

                // Categories
                Text(
                  provider.categories.map((c) => _catLabel(c)).join(' · '),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                Row(children: [
                  // Availability
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: provider.isAvailable ? AppColors.successLight : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      provider.isAvailable ? 'Available' : 'Busy',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                          color: provider.isAvailable ? AppColors.success : AppColors.textHint),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Rating
                  if (provider.reviewCount > 0) ...[
                    const Icon(Icons.star, size: 13, color: Color(0xFFFFA000)),
                    const SizedBox(width: 3),
                    Text('${provider.rating.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    Text(' (${provider.reviewCount})',
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],

                  const Spacer(),
                  // Locality
                  const Icon(Icons.location_on_outlined, size: 12, color: AppColors.textHint),
                  const SizedBox(width: 2),
                  Text(provider.locality, style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
                ]),
              ]),
            ),

            const SizedBox(width: 10),
            // Arrow
            const Icon(Icons.chevron_right, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }

  String _catLabel(String cat) => switch (cat) {
    'electrical' => 'Electrician', 'plumbing' => 'Plumber',
    'carpentry' => 'Carpenter', 'painting' => 'Painter',
    'acRepair' => 'AC Repair', 'pestControl' => 'Pest Control',
    'applianceRepair' => 'Appliances', 'welding' => 'Welder',
    _ => cat,
  };
}
