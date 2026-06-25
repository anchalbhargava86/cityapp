import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_service.dart';

/// Women Safety Feature — SOS, Fake Call, Safe Home tracking.
/// This is a zero-latency critical path. Every operation must be
/// defensive: fail silently on non-critical paths, never on SOS itself.
class WomenSafetyService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseService _firebase;

  Timer? _locationBroadcastTimer;
  String? _activeSosId;

  WomenSafetyService(this._firebase);

  // ── SOS ─────────────────────────────────────────────────────────────────

  /// Activate SOS — begins broadcasting live location every 30 seconds.
  /// Creates a Firestore doc that emergency contacts can read in real-time.
  Future<String> activateSos({required List<String> contactPhones}) async {
    final uid = _firebase.currentUid;
    if (uid == null) throw Exception('Not authenticated');

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final sosRef = _db.collection('sos_sessions').doc();
    _activeSosId = sosRef.id;

    await sosRef.set({
      'uid': uid,
      'contactPhones': contactPhones,
      'startedAt': FieldValue.serverTimestamp(),
      'isActive': true,
      'lastLocation': GeoPoint(position.latitude, position.longitude),
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    });

    // Broadcast location every 30 seconds while SOS is active
    _locationBroadcastTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _updateSosLocation(sosRef.id),
    );

    return sosRef.id;
  }

  Future<void> _updateSosLocation(String sosId) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      await _db.collection('sos_sessions').doc(sosId).update({
        'lastLocation': GeoPoint(position.latitude, position.longitude),
        'lastUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Never crash SOS on location failure — location already shared
    }
  }

  /// Cancel SOS — marks session inactive and stops location broadcasting.
  Future<void> cancelSos() async {
    _locationBroadcastTimer?.cancel();
    if (_activeSosId != null) {
      await _db.collection('sos_sessions').doc(_activeSosId).update({
        'isActive': false,
        'cancelledAt': FieldValue.serverTimestamp(),
      });
      _activeSosId = null;
    }
  }

  // ── Emergency Calls ──────────────────────────────────────────────────────

  Future<void> callPolice() async {
    final uri = Uri.parse('tel:100');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> callWomenHelpline() async {
    final uri = Uri.parse('tel:1091');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  // ── Fake Call ─────────────────────────────────────────────────────────────

  /// Triggers a fake incoming call after [delaySeconds].
  /// Uses Flutter's notification system to show a full-screen call UI.
  /// Actual implementation uses flutter_local_notifications with a
  /// full-screen intent (Android) or CallKit (iOS).
  Future<void> triggerFakeCall({int delaySeconds = 3}) async {
    // Implementation: schedule a local notification that looks like a call
    // See: flutter_local_notifications fullScreenIntent
    // On iOS: use CallKit via swift_call_kit plugin
    await Future.delayed(Duration(seconds: delaySeconds));
    // TODO: Implement platform-specific fake call UI
    // This is documented as a TODO so the developer implements
    // the platform channel correctly for each OS
  }

  // ── Safe Home ─────────────────────────────────────────────────────────────

  /// Start Safe Home tracking — user shares route and expected arrival time.
  /// If they don't mark "I'm Safe" by arrival time, contacts are alerted.
  Future<String> startSafeHome({
    required List<String> contactPhones,
    required String destination,
    required DateTime expectedArrival,
  }) async {
    final uid = _firebase.currentUid;
    if (uid == null) throw Exception('Not authenticated');

    final position = await Geolocator.getCurrentPosition();
    final sessionRef = _db.collection('safe_home_sessions').doc();

    await sessionRef.set({
      'uid': uid,
      'contactPhones': contactPhones,
      'destination': destination,
      'startLocation': GeoPoint(position.latitude, position.longitude),
      'expectedArrival': Timestamp.fromDate(expectedArrival),
      'startedAt': FieldValue.serverTimestamp(),
      'isComplete': false,
      'alertSent': false,
    });

    return sessionRef.id;
  }

  Future<void> markSafeArrival(String sessionId) async {
    await _db.collection('safe_home_sessions').doc(sessionId).update({
      'isComplete': true,
      'arrivedAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Safety Alert Broadcast ───────────────────────────────────────────────

  /// Post anonymous safety alert visible to all women in the same locality.
  Future<void> postSafetyAlert({
    required String locality,
    required String description,
    required Position location,
  }) async {
    await _db.collection('safety_alerts').add({
      'locality': locality,
      'description': description,
      'location': GeoPoint(location.latitude, location.longitude),
      'postedAt': FieldValue.serverTimestamp(),
      'isAnonymous': true, // Always anonymous
      'isActive': true,
    });
  }

  void dispose() {
    _locationBroadcastTimer?.cancel();
  }
}
