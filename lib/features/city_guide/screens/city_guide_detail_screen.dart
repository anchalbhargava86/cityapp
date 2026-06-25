import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../models/city_guide_entry.dart';
import '../providers/city_guide_provider.dart';

class CityGuideDetailScreen extends ConsumerWidget {
  final String id;
  const CityGuideDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(cityGuideDetailProvider(id));
    final showHindi = ref.watch(showHindiProvider);

    return detail.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (entry) {
        if (entry == null) return const Scaffold(body: Center(child: Text('Not found')));
        return _DetailBody(entry: entry, showHindi: showHindi);
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  final CityGuideEntry entry;
  final bool showHindi;
  const _DetailBody({required this.entry, required this.showHindi});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: entry.photoUrls.isNotEmpty
                  ? CachedNetworkImage(imageUrl: entry.photoUrls.first, fit: BoxFit.cover,
                      placeholder: (_, __) => _emojiHero(entry.category),
                      errorWidget: (_, __, ___) => _emojiHero(entry.category))
                  : _emojiHero(entry.category),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Name
                Text(
                  showHindi && entry.nameHindi.isNotEmpty ? entry.nameHindi : entry.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),

                // Rating + locality
                Row(children: [
                  if (entry.rating > 0) ...[
                    const Icon(Icons.star, size: 16, color: Color(0xFFFFA000)),
                    const SizedBox(width: 4),
                    Text('${entry.rating.toStringAsFixed(1)} (${entry.reviewCount} reviews)',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 12),
                  ],
                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 3),
                  Text(entry.locality, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                ]),

                const SizedBox(height: 20),

                // Info tiles
                if (entry.timings != null) _InfoTile(icon: Icons.access_time, label: 'Timings', value: entry.timings!),
                if (entry.entryFee != null) _InfoTile(icon: Icons.confirmation_number_outlined, label: 'Entry Fee', value: entry.entryFee!),
                if (entry.priceRange != null) _InfoTile(icon: Icons.currency_rupee, label: 'Price Range', value: entry.priceRange!),
                if (entry.specialty != null) _InfoTile(icon: Icons.star_border, label: 'Best for', value: entry.specialty!),
                if (entry.phone != null) _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: entry.phone!, onTap: () => _call(entry.phone!)),

                const SizedBox(height: 20),

                // Description
                Text('About', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  showHindi && entry.descriptionHindi.isNotEmpty ? entry.descriptionHindi : entry.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7),
                ),

                // Local Tips
                if (entry.tips.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Row(children: [
                    const Text('💡', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text('Local Tips', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 12),
                  ...entry.tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 6, height: 6,
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(tip, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5))),
                    ]),
                  )),
                ],

                // Map
                if (entry.lat != null && entry.lng != null) ...[
                  const SizedBox(height: 24),
                  Text('Location', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 200,
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(entry.lat!, entry.lng!),
                          zoom: 16,
                        ),
                        markers: {
                          Marker(markerId: const MarkerId('place'), position: LatLng(entry.lat!, entry.lng!), infoWindow: InfoWindow(title: entry.name)),
                        },
                        zoomControlsEnabled: false,
                        myLocationButtonEnabled: false,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _openMaps(entry.lat!, entry.lng!, entry.name),
                    icon: const Icon(Icons.directions),
                    label: const Text('Get Directions'),
                  ),
                ],

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emojiHero(GuideCategory cat) {
    final emoji = switch (cat) {
      GuideCategory.monument => '🕌', GuideCategory.temple => '🛕',
      GuideCategory.restaurant => '🍽️', GuideCategory.streetFood => '🥘',
      GuideCategory.hotel => '🏨', GuideCategory.market => '🛍️',
      _ => '📍',
    };
    return Container(
      color: AppColors.secondary,
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 80))),
    );
  }

  void _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  void _openMaps(double lat, double lng, String name) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _InfoTile({required this.icon, required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: AppColors.secondary),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: onTap != null ? AppColors.primary : AppColors.textPrimary,
              decoration: onTap != null ? TextDecoration.underline : null,
            )),
          ]),
        ]),
      ),
    );
  }
}
