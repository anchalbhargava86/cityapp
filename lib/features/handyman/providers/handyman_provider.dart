import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/firebase_service.dart';
import '../../../shared/models/models.dart';
import '../../../shared/providers/providers.dart';

/// Filter state for handyman list
class HandymanFilter {
  final HandymanCategory? category;
  final bool availableOnly;
  final bool verifiedOnly;
  const HandymanFilter({this.category, this.availableOnly = false, this.verifiedOnly = false});
  HandymanFilter copyWith({HandymanCategory? category, bool? availableOnly, bool? verifiedOnly}) =>
      HandymanFilter(category: category ?? this.category, availableOnly: availableOnly ?? this.availableOnly, verifiedOnly: verifiedOnly ?? this.verifiedOnly);
}

final handymanFilterProvider = StateProvider<HandymanFilter>((ref) => const HandymanFilter());

/// Handyman listings — available first, verified next, highest rated last
/// Uses real-time Firestore so availability toggle reflects instantly
final handymanListProvider = StreamProvider<List<ServiceProvider>>((ref) {
  final filter = ref.watch(handymanFilterProvider);
  final locality = ref.watch(selectedLocalityProvider);

  Query<Map<String, dynamic>> query = FirebaseFirestore.instance
      .collection(FirestoreCollections.handymen)
      .where('type', isEqualTo: 'handyman');

  if (filter.category != null) query = query.where('categories', arrayContains: filter.category!.name);
  if (filter.availableOnly) query = query.where('isAvailable', isEqualTo: true);
  if (filter.verifiedOnly) query = query.where('isAadhaarVerified', isEqualTo: true);
  if (locality != null) query = query.where('locality', isEqualTo: locality);

  return query
      .orderBy('isAvailable', descending: true)   // Available first
      .orderBy('isAadhaarVerified', descending: true)
      .orderBy('rating', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => ServiceProvider.fromFirestore(d)).toList());
});

/// Single handyman detail
final handymanDetailProvider = StreamProvider.family<ServiceProvider?, String>((ref, id) =>
    FirebaseFirestore.instance
        .collection(FirestoreCollections.handymen)
        .doc(id)
        .snapshots()
        .map((d) => d.exists ? ServiceProvider.fromFirestore(d) : null));

/// Toggle availability — instant real-time update
class AvailabilityNotifier extends StateNotifier<bool> {
  final String docId;
  final String collection;
  AvailabilityNotifier({required this.docId, required this.collection, required bool initial}) : super(initial);

  Future<void> toggle() async {
    final next = !state;
    state = next;
    await FirebaseFirestore.instance.collection(collection).doc(docId).update({
      'isAvailable': next,
      'availabilityUpdatedAt': FieldValue.serverTimestamp(),
    });
  }
}

final availabilityProvider = StateNotifierProvider.family<AvailabilityNotifier, bool, ({String docId, String collection, bool initial})>(
  (ref, args) => AvailabilityNotifier(docId: args.docId, collection: args.collection, initial: args.initial),
);
