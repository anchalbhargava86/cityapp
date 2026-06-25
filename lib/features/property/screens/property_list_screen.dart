import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/models/models.dart';
import '../providers/property_provider.dart';
import '../widgets/property_card.dart';
import '../widgets/property_filter_bar.dart';

class PropertyListScreen extends ConsumerStatefulWidget {
  const PropertyListScreen({super.key});
  @override
  ConsumerState<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends ConsumerState<PropertyListScreen> {
  PropertyType? _selectedType;

  @override
  Widget build(BuildContext context) {
    final listings = ref.watch(propertyListingsProvider(_selectedType));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Property Listings'),
            Text('Zero Commission · Direct Owner',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.success, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Zero commission banner
          Container(
            width: double.infinity,
            color: AppColors.successLight,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, color: AppColors.success, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No dealers. No commission. Owner posts directly.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          // Filter chips
          PropertyFilterBar(
            selected: _selectedType,
            onChanged: (t) => setState(() => _selectedType = t),
          ),
          // Listings
          Expanded(
            child: listings.when(
              loading: () => _buildSkeletons(),
              error: (e, _) => Center(child: Text('Error loading listings')),
              data: (items) => items.isEmpty
                  ? _buildEmpty(context)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: items.length,
                      itemBuilder: (ctx, i) => PropertyCard(
                        listing: items[i],
                        onTap: () => context.push('/property/${items[i].id}'),
                      ),
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.postProperty),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Post Property',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildSkeletons() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        height: 220,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.home_work_outlined, size: 72, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('No listings yet in this area',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Be the first to post — it\'s free',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push(AppRoutes.postProperty),
            child: const Text('Post Your Property'),
          ),
        ],
      ),
    );
  }
}
