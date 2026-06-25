import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Single source of truth for all Firestore collection names.
/// Never use string literals for collections anywhere else in the codebase.
abstract class FirestoreCollections {
  static const String users = 'users';
  static const String propertyListings = 'property_listings';
  static const String jobListings = 'job_listings';
  static const String communityPosts = 'community_posts';
  static const String handymen = 'handymen';
  static const String tutors = 'tutors';
  static const String tutorSubscriptions = 'tutor_subscriptions';
  static const String bloodDonors = 'blood_donors';
  static const String hospitals = 'hospitals';
  static const String saleItems = 'sale_items';
  static const String safetyAlerts = 'safety_alerts';
  static const String safeSpots = 'safe_spots';
  static const String cityGuideEntries = 'city_guide_entries';

  // Phase 2
  static const String shops = 'shops';
  static const String shopProducts = 'shop_products';
  static const String orders = 'orders';
  static const String cleaningBookings = 'cleaning_bookings';
  static const String events = 'events';

  // Phase 3
  static const String rentalVehicles = 'rental_vehicles';
  static const String rentalBookings = 'rental_bookings';
  static const String gpsDevices = 'gps_devices';

  // Phase 4
  static const String advertisingSlots = 'advertising_slots';
  static const String advertisers = 'advertisers';

  // Admin / Trust
  static const String flaggedContent = 'flagged_content';
  static const String bannedPhones = 'banned_phones';
  static const String adminLogs = 'admin_logs';
}

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── Auth helpers ─────────────────────────────────────────────────────────

  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  Stream<User?> get authStateStream => _auth.authStateChanges();

  // ── Trust & Safety — Phone Ban System ───────────────────────────────────

  /// Check if a phone number is banned before allowing listing creation.
  Future<bool> isPhoneBanned(String phone) async {
    final doc = await _db
        .collection(FirestoreCollections.bannedPhones)
        .doc(phone)
        .get();
    return doc.exists && (doc.data()?['isPermanent'] == true ||
        (doc.data()?['bannedUntil'] as Timestamp?)?.toDate().isAfter(DateTime.now()) == true);
  }

  /// Flag a listing. Auto-triggers admin review at 3 flags.
  Future<void> flagContent({
    required String contentId,
    required String collection,
    required String reporterUid,
    required String reason,
  }) async {
    final batch = _db.batch();

    // Increment flag count on the content
    final contentRef = _db.collection(collection).doc(contentId);
    batch.update(contentRef, {'flagCount': FieldValue.increment(1)});

    // Log the flag
    final flagRef = _db.collection(FirestoreCollections.flaggedContent).doc();
    batch.set(flagRef, {
      'contentId': contentId,
      'collection': collection,
      'reporterUid': reporterUid,
      'reason': reason,
      'flaggedAt': FieldValue.serverTimestamp(),
      'status': 'pending_review',
    });

    await batch.commit();
  }

  // ── Availability Toggle ──────────────────────────────────────────────────

  /// Toggle availability for handymen, tutors, blood donors.
  /// Goes real-time via Firestore so listing disappears from search instantly.
  Future<void> toggleAvailability({
    required String collection,
    required String docId,
    required bool isAvailable,
  }) async {
    await _db.collection(collection).doc(docId).update({
      'isAvailable': isAvailable,
      'availabilityUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Rating System ────────────────────────────────────────────────────────

  Future<void> submitRating({
    required String collection,
    required String providerId,
    required String reviewerUid,
    required double rating,
    required String? comment,
  }) async {
    final batch = _db.batch();

    // Add review document
    final reviewRef = _db
        .collection(collection)
        .doc(providerId)
        .collection('reviews')
        .doc(reviewerUid); // One review per user
    batch.set(reviewRef, {
      'reviewerUid': reviewerUid,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Recalculate average — use Cloud Function in production
    // Here we use a simple increment approach
    final providerRef = _db.collection(collection).doc(providerId);
    batch.update(providerRef, {
      'ratingSum': FieldValue.increment(rating),
      'reviewCount': FieldValue.increment(1),
    });

    await batch.commit();
  }
}
