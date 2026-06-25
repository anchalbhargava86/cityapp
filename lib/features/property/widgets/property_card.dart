import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';

class PropertyCard extends StatelessWidget {
  final PropertyListing listing;
  final VoidCallback onTap;
  const PropertyCard({super.key, required this.listing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: listing.photoUrls.isNotEmpty
                  ? CachedNetworkImage(imageUrl: listing.photoUrls.first, height: 180, width: double.infinity, fit: BoxFit.cover,
                      placeholder: (_, __) => _placeholder(), errorWidget: (_, __, ___) => _placeholder())
                  : _placeholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  _Badge(label: _typeLabel(listing.type), bg: AppColors.primaryLight, fg: AppColors.primaryDark),
                  if (listing.bhk != null) ...[const SizedBox(width: 6), _Badge(label: _bhkLabel(listing.bhk!), bg: AppColors.surfaceVariant, fg: AppColors.textSecondary)],
                  const Spacer(),
                  if (listing.isOwnerVerified) Row(children: [
                    const Icon(Icons.verified, color: AppColors.verified, size: 14),
                    const SizedBox(width: 3),
                    const Text('Verified', style: TextStyle(fontSize: 11, color: AppColors.verified, fontWeight: FontWeight.w600)),
                  ]),
                ]),
                const SizedBox(height: 10),
                Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  Text('₹${_fmt(listing.price)}', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  if (listing.type == PropertyType.residentialRent || listing.type == PropertyType.pgHostel)
                    Text('/month', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 3),
                  Text(listing.locality, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                ]),
                const SizedBox(height: 8),
                Text(listing.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                if (listing.amenities.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(spacing: 6, runSpacing: 4, children: listing.amenities.take(4).map((a) => _AmenityChip(label: a)).toList()),
                ],
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(6)),
                    child: const Text('Direct Owner · No Dealer', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: onTap,
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary, minimumSize: Size.zero, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    icon: const Icon(Icons.phone, size: 14),
                    label: const Text('Contact', style: TextStyle(fontSize: 13)),
                  ),
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(height: 180, color: AppColors.surfaceVariant, child: const Center(child: Icon(Icons.home_outlined, size: 52, color: AppColors.textHint)));

  String _typeLabel(PropertyType t) => switch (t) {
    PropertyType.residentialRent => 'Rent', PropertyType.residentialSale => 'Sale',
    PropertyType.commercial => 'Commercial', PropertyType.pgHostel => 'PG / Hostel',
  };
  String _bhkLabel(BhkType b) => switch (b) {
    BhkType.rk => 'RK', BhkType.bhk1 => '1 BHK', BhkType.bhk2 => '2 BHK',
    BhkType.bhk3 => '3 BHK', BhkType.bhk4plus => '4+ BHK',
  };
  String _fmt(double p) {
    if (p >= 10000000) return '${(p/10000000).toStringAsFixed(1)}Cr';
    if (p >= 100000) return '${(p/100000).toStringAsFixed(1)}L';
    if (p >= 1000) return '${(p/1000).toStringAsFixed(0)}K';
    return p.toStringAsFixed(0);
  }
}

class _Badge extends StatelessWidget {
  final String label; final Color bg; final Color fg;
  const _Badge({required this.label, required this.bg, required this.fg});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
    child: Text(label, style: TextStyle(fontSize: 11, color: fg, fontWeight: FontWeight.w600)),
  );
}

class _AmenityChip extends StatelessWidget {
  final String label;
  const _AmenityChip({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
    child: Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
  );
}
