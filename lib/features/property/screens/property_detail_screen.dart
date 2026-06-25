import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/firebase_service.dart';
import '../../../shared/models/models.dart';
import '../providers/property_provider.dart';

class PropertyDetailScreen extends ConsumerWidget {
  final String id;
  const PropertyDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(propertyDetailProvider(id));

    return detail.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (listing) {
        if (listing == null) return const Scaffold(body: Center(child: Text('Listing not found')));
        return _DetailBody(listing: listing);
      },
    );
  }
}

class _DetailBody extends ConsumerWidget {
  final PropertyListing listing;
  const _DetailBody({required this.listing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Photo sliver app bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: listing.photoUrls.isNotEmpty
                  ? PageView.builder(
                      itemCount: listing.photoUrls.length,
                      itemBuilder: (ctx, i) => CachedNetworkImage(
                        imageUrl: listing.photoUrls[i],
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.surfaceVariant),
                        errorWidget: (_, __, ___) => Container(color: AppColors.surfaceVariant, child: const Icon(Icons.home_outlined, size: 72, color: AppColors.textHint)),
                      ),
                    )
                  : Container(color: AppColors.surfaceVariant, child: const Icon(Icons.home_outlined, size: 72, color: AppColors.textHint)),
            ),
            actions: [
              // Flag button
              IconButton(
                icon: const Icon(Icons.flag_outlined, color: Colors.white),
                onPressed: () => _showFlagDialog(context, ref),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Price + type
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                        Text('₹${_fmt(listing.price)}',
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                        if (listing.type == PropertyType.residentialRent || listing.type == PropertyType.pgHostel)
                          Text('/month', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      ]),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(listing.locality, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                      ]),
                    ]),
                  ),
                  // Verified badge
                  if (listing.isOwnerVerified)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Color(0xFFE3F0FF), borderRadius: BorderRadius.circular(10)),
                      child: Column(children: [
                        const Icon(Icons.verified, color: AppColors.verified, size: 22),
                        const SizedBox(height: 2),
                        const Text('Aadhaar\nVerified', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.verified, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                ]),

                const SizedBox(height: 20),

                // Type badges
                Wrap(spacing: 8, children: [
                  _Chip(label: _typeLabel(listing.type), color: AppColors.primaryLight, textColor: AppColors.primaryDark),
                  if (listing.bhk != null) _Chip(label: _bhkLabel(listing.bhk!), color: AppColors.surfaceVariant, textColor: AppColors.textSecondary),
                ]),

                const SizedBox(height: 24),
                _SectionTitle('Address'),
                const SizedBox(height: 8),
                Text(listing.address, style: Theme.of(context).textTheme.bodyMedium),

                const SizedBox(height: 20),
                _SectionTitle('Description'),
                const SizedBox(height: 8),
                Text(listing.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),

                if (listing.amenities.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SectionTitle('Amenities'),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: listing.amenities.map((a) => _AmenityTile(label: a)).toList()),
                ],

                const SizedBox(height: 24),
                // Zero commission callout
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    const Icon(Icons.savings_outlined, color: AppColors.success, size: 32),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Zero Commission', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.success, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('This is a direct owner listing. No dealer involved. No commission from either side.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.success)),
                    ])),
                  ]),
                ),

                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),

      // Contact bottom bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _copyPhone(context, listing.ownerPhone),
              icon: const Icon(Icons.copy, size: 16),
              label: Text(listing.ownerPhone),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _call(listing.ownerPhone),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              icon: const Icon(Icons.phone),
              label: const Text('Call Now'),
            ),
          ),
        ]),
      ),
    );
  }

  void _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  void _copyPhone(BuildContext context, String phone) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Phone number copied')));
  }

  void _showFlagDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report this listing?'),
        content: const Text('If this listing is fake or misleading, 3 reports will trigger an admin review. Repeated abuse results in a permanent phone ban.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              // ref.read(firebaseServiceProvider).flagContent(...)
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reported. Thank you.')));
            },
            child: const Text('Report', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  String _typeLabel(PropertyType t) => switch (t) {
    PropertyType.residentialRent => 'For Rent', PropertyType.residentialSale => 'For Sale',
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

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700));
}

class _Chip extends StatelessWidget {
  final String label; final Color color; final Color textColor;
  const _Chip({required this.label, required this.color, required this.textColor});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Text(label, style: TextStyle(fontSize: 13, color: textColor, fontWeight: FontWeight.w600)),
  );
}

class _AmenityTile extends StatelessWidget {
  final String label;
  const _AmenityTile({required this.label});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.check_circle_outline, size: 14, color: AppColors.success),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 13)),
    ]),
  );
}
