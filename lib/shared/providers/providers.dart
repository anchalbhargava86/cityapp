import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firebase_service.dart';
import '../../core/services/women_safety_service.dart';
import '../../core/services/gps_kill_switch_service.dart';
import '../../core/services/payment_service.dart';
import '../models/models.dart';

// ── Core Services ─────────────────────────────────────────────────────────────

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

final womenSafetyServiceProvider = Provider<WomenSafetyService>((ref) {
  final firebase = ref.watch(firebaseServiceProvider);
  final service = WomenSafetyService(firebase);
  ref.onDispose(service.dispose);
  return service;
});

final gpsServiceProvider = Provider<GpsKillSwitchService>((ref) {
  final service = GpsKillSwitchService();
  ref.onDispose(service.dispose);
  return service;
});

final paymentServiceProvider = Provider<PaymentService>((ref) {
  final service = PaymentService()..initialize();
  ref.onDispose(service.dispose);
  return service;
});

// ── Auth State ────────────────────────────────────────────────────────────────

/// Emits Firebase auth state. Used by router to guard routes.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).valueOrNull != null;
});

// ── Current User ─────────────────────────────────────────────────────────────

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  final uid = authState.valueOrNull?.uid;
  if (uid == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection(FirestoreCollections.users)
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
});

// ── Selected Locality ─────────────────────────────────────────────────────────

/// User's selected locality in Agra (e.g. "Taj Ganj", "Civil Lines").
/// Drives the community feed and local search radius.
/// Persists to SharedPreferences via the notifier.
final selectedLocalityProvider = StateProvider<String?>((ref) => null);

// ── Language Toggle (English / Hindi) ────────────────────────────────────────

enum AppLanguage { english, hindi }

final appLanguageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.english);

// ── SOS State ────────────────────────────────────────────────────────────────

class SosState {
  final bool isActive;
  final String? sessionId;
  final DateTime? startedAt;

  const SosState({this.isActive = false, this.sessionId, this.startedAt});

  SosState copyWith({bool? isActive, String? sessionId, DateTime? startedAt}) {
    return SosState(
      isActive: isActive ?? this.isActive,
      sessionId: sessionId ?? this.sessionId,
      startedAt: startedAt ?? this.startedAt,
    );
  }
}

class SosNotifier extends StateNotifier<SosState> {
  final WomenSafetyService _safetyService;

  SosNotifier(this._safetyService) : super(const SosState());

  Future<void> activate(List<String> contactPhones) async {
    final sessionId = await _safetyService.activateSos(contactPhones: contactPhones);
    state = SosState(isActive: true, sessionId: sessionId, startedAt: DateTime.now());
  }

  Future<void> cancel() async {
    await _safetyService.cancelSos();
    state = const SosState();
  }
}

final sosProvider = StateNotifierProvider<SosNotifier, SosState>((ref) {
  final safetyService = ref.watch(womenSafetyServiceProvider);
  return SosNotifier(safetyService);
});

// ── Cart (Phase 2 — Shop Orders) ──────────────────────────────────────────────

class CartItem {
  final String productId;
  final String shopId;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.productId,
    required this.shopId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
}

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CartItem item) {
    final existing = state.where((i) => i.productId == item.productId).toList();
    if (existing.isNotEmpty) {
      existing.first.quantity++;
      state = [...state];
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String productId) {
    state = state.where((i) => i.productId != productId).toList();
  }

  void clearCart() => state = [];

  double get total => state.fold(0, (sum, item) => sum + (item.price * item.quantity));
  int get itemCount => state.fold(0, (sum, item) => sum + item.quantity);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

final cartTotalProvider = Provider<double>((ref) {
  return ref.watch(cartProvider.notifier).total;
});
