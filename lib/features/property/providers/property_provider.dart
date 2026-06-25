import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../shared/models/models.dart';
import '../../../shared/providers/providers.dart';

/// Fetches property listings filtered by type and user's selected locality.
/// Verified owners always appear first, then newest first.
final propertyListingsProvider = StreamProvider.family<List<PropertyListing>, PropertyType?>(
  (ref, type) {
    final locality = ref.watch(selectedLocalityProvider);

    Query<Map<String, dynamic>> query = FirebaseFirestore.instance
        .collection(FirestoreCollections.propertyListings)
        .where('isActive', isEqualTo: true);

    if (type != null) query = query.where('type', isEqualTo: type.name);
    if (locality != null) query = query.where('locality', isEqualTo: locality);

    return query
        .orderBy('isOwnerVerified', descending: true) // Verified owners first
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => PropertyListing.fromFirestore(d)).toList());
  },
);

/// Single property listing detail
final propertyDetailProvider = StreamProvider.family<PropertyListing?, String>(
  (ref, id) {
    return FirebaseFirestore.instance
        .collection(FirestoreCollections.propertyListings)
        .doc(id)
        .snapshots()
        .map((d) => d.exists ? PropertyListing.fromFirestore(d) : null);
  },
);

/// Provider for posting a new property listing
class PostPropertyNotifier extends StateNotifier<AsyncValue<void>> {
  PostPropertyNotifier() : super(const AsyncValue.data(null));
  final _db = FirebaseFirestore.instance;

  Future<String?> post({
    required String ownerUid,
    required String ownerPhone,
    required PropertyType type,
    BhkType? bhk,
    required double price,
    required String locality,
    required String address,
    required String description,
    required List<String> amenities,
    List<String> photoUrls = const [],
  }) async {
    state = const AsyncValue.loading();
    try {
      final doc = await _db.collection(FirestoreCollections.propertyListings).add({
        'ownerUid': ownerUid,
        'ownerPhone': ownerPhone,
        'isOwnerVerified': false, // Set via admin after Aadhaar check
        'type': type.name,
        'bhk': bhk?.name,
        'price': price,
        'locality': locality,
        'address': address,
        'description': description,
        'photoUrls': photoUrls,
        'amenities': amenities,
        'flagCount': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      state = const AsyncValue.data(null);
      return doc.id;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}

final postPropertyProvider =
    StateNotifierProvider<PostPropertyNotifier, AsyncValue<void>>(
  (_) => PostPropertyNotifier(),
);
