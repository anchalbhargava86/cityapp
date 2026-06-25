import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/models.dart';
import '../../../shared/providers/providers.dart';
import '../providers/handyman_provider.dart';

class HandymanDetailScreen extends ConsumerWidget {
  final String id;
  const HandymanDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(handymanDetailProvider(id));
    return detail.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (p) => p == null ? const Scaffold(body: Center(child: Text('Not found'))) : _DetailBody(provider: p),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  final ServiceProvider provider;
  const _DetailBody({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final isOwner = currentUser?.uid == provider.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(provider.name),
        actions: [
          if (isOwner)
            // Own profile — show availability toggle in app bar
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _AvailabilityToggle(provider: provider),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Profile header
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primaryLight,
                backgroundImage: provider.photoUrl != null ? NetworkImage(provider.photoUrl!) : null,
                child: provider.photoUrl == null
                    ? Text(provider.name[0].toUpperCase(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary))
                    : null,
              ),
              Positioned(
                bottom: 2, right: 2,
                child: Container(
                  width: 16, height: 16,
                  decoration: BoxDecoration(
                    color: provider.isAvailable ? AppColors.success : AppColors.textHint,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
            ]),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(provider.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700))),
                if (provider.isAadhaarVerified)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE3F0FF), borderRadius: BorderRadius.circular(8)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.verified, color: AppColors.verified, size: 14),
                      const SizedBox(width: 4),
                      const Text('Verified', style: TextStyle(fontSize: 11, color: AppColors.verified, fontWeight: FontWeight.w600)),
                    ]),
                  ),
              ]),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: provider.isAvailable ? AppColors.successLight : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(provider.isAvailable ? '🟢 Available Now' : '⚫ Currently Busy',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: provider.isAvailable ? AppColors.success : AppColors.textSecondary)),
              ),
              const SizedBox(height: 8),
              if (provider.reviewCount > 0)
                Row(children: [
                  ...List.generate(5, (i) => Icon(
                    i < provider.rating.floor() ? Icons.star : (i < provider.rating ? Icons.star_half : Icons.star_border),
                    size: 16, color: const Color(0xFFFFA000),
                  )),
                  const SizedBox(width: 6),
                  Text('${provider.rating.toStringAsFixed(1)} · ${provider.reviewCount} reviews',
                      style: Theme.of(context).textTheme.bodySmall),
                ]),
            ])),
          ]),

          const SizedBox(height: 24),

          // Locality
          Row(children: [
            const Icon(Icons.location_on_outlined, color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 6),
            Text('Serves: ${provider.locality}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          ]),

          const SizedBox(height: 20),

          // Services offered
          Text('Services Offered', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: provider.categories.map((c) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_catEmoji(c), style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(_catLabel(c), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primaryDark)),
              ]),
            )).toList(),
          ),

          if (provider.bio != null) ...[
            const SizedBox(height: 24),
            Text('About', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(provider.bio!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
          ],

          // Trust box
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: provider.isAadhaarVerified ? const Color(0xFFE3F0FF) : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(provider.isAadhaarVerified ? Icons.verified_user : Icons.info_outline,
                  color: provider.isAadhaarVerified ? AppColors.verified : AppColors.textSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(provider.isAadhaarVerified ? 'Aadhaar Verified Professional' : 'Unverified Profile',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14,
                        color: provider.isAadhaarVerified ? AppColors.verified : AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(provider.isAadhaarVerified
                    ? 'This professional\'s identity has been verified with Aadhaar. Higher trust, confirmed real person.'
                    : 'This profile has not been Aadhaar-verified. Exercise normal caution.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: provider.isAadhaarVerified ? const Color(0xFF1565C0) : AppColors.textSecondary)),
              ])),
            ]),
          ),

          const SizedBox(height: 32),
          // Report
          Center(
            child: TextButton.icon(
              onPressed: () => _showReport(context),
              icon: const Icon(Icons.flag_outlined, size: 16, color: AppColors.textHint),
              label: const Text('Report this profile', style: TextStyle(color: AppColors.textHint, fontSize: 13)),
            ),
          ),
          const SizedBox(height: 80),
        ]),
      ),

      // Contact bottom bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () { Clipboard.setData(ClipboardData(text: provider.phone)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Number copied'))); },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(provider.phone),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: provider.isAvailable ? () => _call(provider.phone) : null,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, disabledBackgroundColor: AppColors.textHint),
              icon: const Icon(Icons.phone),
              label: Text(provider.isAvailable ? 'Call Now' : 'Currently Busy'),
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

  void _showReport(BuildContext context) => showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Report Profile?'),
      content: const Text('3 reports trigger an admin review. Fake profiles result in a permanent phone ban from all app services.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reported. Thank you.'))); },
            child: const Text('Report', style: TextStyle(color: AppColors.error))),
      ],
    ),
  );

  String _catLabel(String c) => switch (c) {
    'electrical' => 'Electrician', 'plumbing' => 'Plumber', 'carpentry' => 'Carpenter',
    'painting' => 'Painter', 'acRepair' => 'AC Repair', 'pestControl' => 'Pest Control',
    'applianceRepair' => 'Appliance Repair', 'welding' => 'Welding', _ => c,
  };
  String _catEmoji(String c) => switch (c) {
    'electrical' => '⚡', 'plumbing' => '🚿', 'carpentry' => '🪚',
    'painting' => '🖌️', 'acRepair' => '❄️', 'pestControl' => '🐜',
    'applianceRepair' => '🔌', 'welding' => '🔥', _ => '🔧',
  };
}

// Availability toggle — only shown to the profile owner
class _AvailabilityToggle extends ConsumerWidget {
  final ServiceProvider provider;
  const _AvailabilityToggle({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (docId: provider.id, collection: 'handymen', initial: provider.isAvailable);
    final isAvailable = ref.watch(availabilityProvider(args));

    return GestureDetector(
      onTap: () => ref.read(availabilityProvider(args).notifier).toggle(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isAvailable ? AppColors.successLight : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 8, color: isAvailable ? AppColors.success : AppColors.textHint),
          const SizedBox(width: 5),
          Text(isAvailable ? 'Available' : 'Go Online',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isAvailable ? AppColors.success : AppColors.textSecondary)),
        ]),
      ),
    );
  }
}
