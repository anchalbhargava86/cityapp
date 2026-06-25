import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';
import '../providers/handyman_provider.dart';
import '../widgets/handyman_card.dart';
import '../widgets/handyman_category_bar.dart';

class HandymanListScreen extends ConsumerWidget {
  const HandymanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(handymanFilterProvider);
    final handymen = ref.watch(handymanListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Handyman Directory'),
            Text('Verified · Rated · Available Now',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Category scroll bar
          HandymanCategoryBar(
            selected: filter.category,
            onChanged: (c) => ref.read(handymanFilterProvider.notifier).update((s) => s.copyWith(category: c)),
          ),

          // Filter toggles
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(children: [
              _ToggleChip(
                label: 'Available Now',
                icon: Icons.circle,
                iconColor: AppColors.success,
                isOn: filter.availableOnly,
                onToggle: (v) => ref.read(handymanFilterProvider.notifier).update((s) => s.copyWith(availableOnly: v)),
              ),
              const SizedBox(width: 10),
              _ToggleChip(
                label: 'Aadhaar Verified',
                icon: Icons.verified,
                iconColor: AppColors.verified,
                isOn: filter.verifiedOnly,
                onToggle: (v) => ref.read(handymanFilterProvider.notifier).update((s) => s.copyWith(verifiedOnly: v)),
              ),
            ]),
          ),

          // List
          Expanded(
            child: handymen.when(
              loading: () => _skeletons(),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) => list.isEmpty
                  ? _empty(context)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      itemCount: list.length,
                      itemBuilder: (ctx, i) => HandymanCard(
                        provider: list[i],
                        onTap: () => context.push('/handyman/${list[i].id}'),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletons() => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: 5,
    itemBuilder: (_, __) => Container(
      height: 100, margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(14)),
    ),
  );

  Widget _empty(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.handyman_outlined, size: 64, color: AppColors.textHint),
      const SizedBox(height: 16),
      Text('No handymen found', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text('Try removing filters', style: Theme.of(context).textTheme.bodySmall),
    ],
  ));
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool isOn;
  final ValueChanged<bool> onToggle;

  const _ToggleChip({required this.label, required this.icon, required this.iconColor, required this.isOn, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onToggle(!isOn),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isOn ? iconColor.withOpacity(0.1) : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isOn ? iconColor : AppColors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: isOn ? iconColor : AppColors.textHint),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: isOn ? iconColor : AppColors.textSecondary)),
        ]),
      ),
    );
  }
}
