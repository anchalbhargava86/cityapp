import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../models/city_guide_entry.dart';
import '../providers/city_guide_provider.dart';
import '../widgets/guide_entry_card.dart';
import '../widgets/category_tab_bar.dart';

class CityGuideScreen extends ConsumerStatefulWidget {
  const CityGuideScreen({super.key});
  @override
  ConsumerState<CityGuideScreen> createState() => _CityGuideScreenState();
}

class _CityGuideScreenState extends ConsumerState<CityGuideScreen> {
  GuideCategory? _category;
  bool _isOffline = false;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    setState(() => _isOffline = result == ConnectivityResult.none);
  }

  @override
  Widget build(BuildContext context) {
    final showHindi = ref.watch(showHindiProvider);

    // Use offline cache if no connectivity
    final entries = _isOffline
        ? ref.watch(offlineCityGuideProvider)
        : ref.watch(cityGuideProvider(_category));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Hero App Bar ────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            floating: true,
            pinned: true,
            backgroundColor: AppColors.secondary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.secondary, AppColors.secondaryDark],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Row(children: [
                          Text('🕌', style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 10),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(showHindi ? 'आगरा गाइड' : 'Agra City Guide',
                                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                            Text(showHindi ? 'स्थानीय लोगों द्वारा बनाया गया' : 'Built by locals, for locals & tourists',
                                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                          ]),
                          const Spacer(),
                          // Hindi/English toggle
                          GestureDetector(
                            onTap: () => ref.read(showHindiProvider.notifier).state = !showHindi,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                              child: Text(showHindi ? 'EN' : 'हिं', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        // Search bar
                        Container(
                          height: 42,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                            decoration: InputDecoration(
                              hintText: showHindi ? 'खोजें...' : 'Search monuments, food, hotels...',
                              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textHint),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Offline banner ──────────────────────────────────────────────
          if (_isOffline)
            SliverToBoxAdapter(
              child: Container(
                color: const Color(0xFFFFF8E1),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  const Icon(Icons.offline_pin, color: Color(0xFFF57C00), size: 16),
                  const SizedBox(width: 8),
                  const Text('Offline mode — showing cached guide', style: TextStyle(fontSize: 12, color: Color(0xFF795548))),
                ]),
              ),
            ),

          // ── Category tabs ───────────────────────────────────────────────
          SliverPersistentHeader(
            pinned: true,
            delegate: _CategoryHeaderDelegate(
              child: CategoryTabBar(
                selected: _category,
                onChanged: (c) => setState(() => _category = c),
                showHindi: showHindi,
              ),
            ),
          ),

          // ── Entries ─────────────────────────────────────────────────────
          if (_isOffline)
            ref.watch(offlineCityGuideProvider).when(
              loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverFillRemaining(child: Center(child: Text('Error: $e'))),
              data: (items) => _buildList(items, showHindi),
            )
          else
            ref.watch(cityGuideProvider(_category)).when(
              loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverFillRemaining(child: Center(child: Text('Error: $e'))),
              data: (items) => _buildList(items, showHindi),
            ),
        ],
      ),
    );
  }

  Widget _buildList(List<CityGuideEntry> items, bool showHindi) {
    final filtered = _searchQuery.isEmpty
        ? items
        : items.where((e) =>
            e.name.toLowerCase().contains(_searchQuery) ||
            e.locality.toLowerCase().contains(_searchQuery) ||
            (e.specialty?.toLowerCase().contains(_searchQuery) ?? false)).toList();

    if (filtered.isEmpty) {
      return SliverFillRemaining(
        child: Center(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 56, color: AppColors.textHint),
            const SizedBox(height: 12),
            Text('No results for "$_searchQuery"', style: Theme.of(context).textTheme.titleMedium),
          ],
        )),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) => GuideEntryCard(
          entry: filtered[i],
          showHindi: showHindi,
          onTap: () => context.push('/city-guide/${filtered[i].id}'),
        ),
        childCount: filtered.length,
      ),
    );
  }
}

class _CategoryHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  const _CategoryHeaderDelegate({required this.child});
  @override double get minExtent => 56;
  @override double get maxExtent => 56;
  @override bool shouldRebuild(_) => true;
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;
}
