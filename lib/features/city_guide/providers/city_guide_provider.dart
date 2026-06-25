import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/city_guide_entry.dart';

const _hiveBox = 'city_guide_cache';

/// Fetches all guide entries by category.
/// Null category = all entries (home screen).
final cityGuideProvider = StreamProvider.family<List<CityGuideEntry>, GuideCategory?>(
  (ref, category) {
    Query<Map<String, dynamic>> query =
        FirebaseFirestore.instance.collection('city_guide_entries');
    if (category != null) query = query.where('category', isEqualTo: category.name);
    query = query.orderBy('rating', descending: true);

    return query.snapshots().map(
        (s) => s.docs.map((d) => CityGuideEntry.fromFirestore(d)).toList());
  },
);

/// Single entry detail
final cityGuideDetailProvider = StreamProvider.family<CityGuideEntry?, String>(
  (ref, id) => FirebaseFirestore.instance
      .collection('city_guide_entries')
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? CityGuideEntry.fromFirestore(d) : null),
);

/// Offline-cached entries for tourists with no connectivity.
/// Seeded at first launch from CityGuideEntry.seedData.
final offlineCityGuideProvider = FutureProvider<List<CityGuideEntry>>((ref) async {
  await Hive.initFlutter();
  if (!Hive.isBoxOpen(_hiveBox)) await Hive.openBox(_hiveBox);
  final box = Hive.box(_hiveBox);

  // Seed if empty
  if (box.isEmpty) {
    for (final entry in CityGuideEntry.seedData) {
      await box.put(entry['name'], entry);
    }
  }

  return box.values.map((raw) {
    final d = Map<String, dynamic>.from(raw as Map);
    return CityGuideEntry(
      id: d['name'],
      name: d['name'],
      nameHindi: d['nameHindi'] ?? '',
      category: GuideCategory.values.byName(d['category']),
      description: d['description'],
      descriptionHindi: d['descriptionHindi'] ?? '',
      locality: d['locality'],
      lat: (d['lat'] as num?)?.toDouble(),
      lng: (d['lng'] as num?)?.toDouble(),
      timings: d['timings'],
      entryFee: d['entryFee'],
      priceRange: d['priceRange'],
      specialty: d['specialty'],
      tips: List<String>.from(d['tips'] ?? []),
      rating: (d['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: d['reviewCount'] ?? 0,
      isOfflineCached: true,
    );
  }).toList();
});

/// Language toggle — used to switch name/description between EN and HI
final showHindiProvider = StateProvider<bool>((ref) => false);
