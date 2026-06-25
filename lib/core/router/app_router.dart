import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Shell / Scaffold ─────────────────────────────────────────────────────────
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/phone_auth_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/locality_select_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

// ── Phase 1 Features ─────────────────────────────────────────────────────────
import '../../features/city_guide/screens/city_guide_screen.dart';
import '../../features/city_guide/screens/city_guide_detail_screen.dart';
import '../../features/property/screens/property_list_screen.dart';
import '../../features/property/screens/property_detail_screen.dart';
import '../../features/property/screens/post_property_screen.dart';
import '../../features/jobs/screens/job_list_screen.dart';
import '../../features/jobs/screens/job_detail_screen.dart';
import '../../features/jobs/screens/post_job_screen.dart';
import '../../features/community/screens/community_feed_screen.dart';
import '../../features/community/screens/create_post_screen.dart';
import '../../features/handyman/screens/handyman_list_screen.dart';
import '../../features/handyman/screens/handyman_detail_screen.dart';
import '../../features/tutors/screens/tutor_list_screen.dart';
import '../../features/tutors/screens/tutor_detail_screen.dart';
import '../../features/tutors/screens/tutor_subscribe_screen.dart';
import '../../features/blood_donor/screens/blood_donor_screen.dart';
import '../../features/hospital/screens/hospital_directory_screen.dart';
import '../../features/buysell/screens/buy_sell_screen.dart';
import '../../features/buysell/screens/sell_item_screen.dart';
import '../../features/buysell/screens/item_detail_screen.dart';
import '../../features/women_safety/screens/safety_home_screen.dart';
import '../../features/women_safety/screens/sos_active_screen.dart';
import '../../features/women_safety/screens/safe_spots_screen.dart';
import '../../features/women_safety/screens/safe_home_screen.dart';

// ── Phase 2 Features ─────────────────────────────────────────────────────────
import '../../features/shop/screens/shop_list_screen.dart';
import '../../features/shop/screens/shop_detail_screen.dart';
import '../../features/shop/screens/cart_screen.dart';
import '../../features/vehicle_cleaning/screens/cleaning_booking_screen.dart';
import '../../features/events/screens/events_list_screen.dart';
import '../../features/events/screens/event_detail_screen.dart';
import '../../features/events/screens/create_event_screen.dart';

// ── Phase 3 Features ─────────────────────────────────────────────────────────
import '../../features/vehicle_rental/screens/rental_list_screen.dart';
import '../../features/vehicle_rental/screens/rental_detail_screen.dart';
import '../../features/vehicle_rental/screens/list_vehicle_screen.dart';
import '../../features/vehicle_rental/screens/gps_control_screen.dart';

abstract class AppRoutes {
  // Auth
  static const splash = '/';
  static const phoneAuth = '/auth/phone';
  static const otp = '/auth/otp';
  static const localitySelect = '/auth/locality';

  // Main shell
  static const home = '/home';

  // Phase 1
  static const cityGuide = '/city-guide';
  static const cityGuideDetail = '/city-guide/:id';
  static const property = '/property';
  static const propertyDetail = '/property/:id';
  static const postProperty = '/property/post';
  static const jobs = '/jobs';
  static const jobDetail = '/jobs/:id';
  static const postJob = '/jobs/post';
  static const community = '/community';
  static const createPost = '/community/post';
  static const handyman = '/handyman';
  static const handymanDetail = '/handyman/:id';
  static const tutors = '/tutors';
  static const tutorDetail = '/tutors/:id';
  static const tutorSubscribe = '/tutors/subscribe';
  static const bloodDonor = '/blood-donor';
  static const hospital = '/hospital';
  static const buySell = '/buy-sell';
  static const sellItem = '/buy-sell/sell';
  static const itemDetail = '/buy-sell/:id';
  static const safety = '/safety';
  static const sosActive = '/safety/sos';
  static const safeSpots = '/safety/safe-spots';
  static const safeHome = '/safety/safe-home';

  // Phase 2
  static const shops = '/shops';
  static const shopDetail = '/shops/:id';
  static const cart = '/shops/cart';
  static const vehicleCleaning = '/vehicle-cleaning';
  static const events = '/events';
  static const eventDetail = '/events/:id';
  static const createEvent = '/events/create';

  // Phase 3
  static const vehicleRental = '/vehicle-rental';
  static const rentalDetail = '/vehicle-rental/:id';
  static const listVehicle = '/vehicle-rental/list';
  static const gpsControl = '/vehicle-rental/gps/:vehicleId';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    routes: [
      // ── Auth flow ───────────────────────────────────────────────────────────
      GoRoute(path: AppRoutes.splash, builder: (ctx, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.phoneAuth, builder: (ctx, state) => const PhoneAuthScreen()),
      GoRoute(path: AppRoutes.otp, builder: (ctx, state) => OtpScreen(phone: state.extra as String)),
      GoRoute(path: AppRoutes.localitySelect, builder: (ctx, state) => const LocalitySelectScreen()),

      // ── Main app shell with bottom nav ─────────────────────────────────────
      ShellRoute(
        builder: (ctx, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, builder: (ctx, state) => const CityGuideScreen()),
          GoRoute(path: AppRoutes.community, builder: (ctx, state) => const CommunityFeedScreen()),
          GoRoute(path: AppRoutes.safety, builder: (ctx, state) => const SafetyHomeScreen()),
        ],
      ),

      // ── Phase 1 ────────────────────────────────────────────────────────────
      GoRoute(path: AppRoutes.cityGuide, builder: (ctx, state) => const CityGuideScreen()),
      GoRoute(path: AppRoutes.cityGuideDetail, builder: (ctx, state) => CityGuideDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.property, builder: (ctx, state) => const PropertyListScreen()),
      GoRoute(path: AppRoutes.propertyDetail, builder: (ctx, state) => PropertyDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.postProperty, builder: (ctx, state) => const PostPropertyScreen()),
      GoRoute(path: AppRoutes.jobs, builder: (ctx, state) => const JobListScreen()),
      GoRoute(path: AppRoutes.jobDetail, builder: (ctx, state) => JobDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.postJob, builder: (ctx, state) => const PostJobScreen()),
      GoRoute(path: AppRoutes.createPost, builder: (ctx, state) => const CreatePostScreen()),
      GoRoute(path: AppRoutes.handyman, builder: (ctx, state) => const HandymanListScreen()),
      GoRoute(path: AppRoutes.handymanDetail, builder: (ctx, state) => HandymanDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.tutors, builder: (ctx, state) => const TutorListScreen()),
      GoRoute(path: AppRoutes.tutorDetail, builder: (ctx, state) => TutorDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.tutorSubscribe, builder: (ctx, state) => const TutorSubscribeScreen()),
      GoRoute(path: AppRoutes.bloodDonor, builder: (ctx, state) => const BloodDonorScreen()),
      GoRoute(path: AppRoutes.hospital, builder: (ctx, state) => const HospitalDirectoryScreen()),
      GoRoute(path: AppRoutes.buySell, builder: (ctx, state) => const BuySellScreen()),
      GoRoute(path: AppRoutes.sellItem, builder: (ctx, state) => const SellItemScreen()),
      GoRoute(path: AppRoutes.itemDetail, builder: (ctx, state) => ItemDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.sosActive, builder: (ctx, state) => const SosActiveScreen()),
      GoRoute(path: AppRoutes.safeSpots, builder: (ctx, state) => const SafeSpotsScreen()),
      GoRoute(path: AppRoutes.safeHome, builder: (ctx, state) => const SafeHomeScreen()),

      // ── Phase 2 ────────────────────────────────────────────────────────────
      GoRoute(path: AppRoutes.shops, builder: (ctx, state) => const ShopListScreen()),
      GoRoute(path: AppRoutes.shopDetail, builder: (ctx, state) => ShopDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.cart, builder: (ctx, state) => const CartScreen()),
      GoRoute(path: AppRoutes.vehicleCleaning, builder: (ctx, state) => const CleaningBookingScreen()),
      GoRoute(path: AppRoutes.events, builder: (ctx, state) => const EventsListScreen()),
      GoRoute(path: AppRoutes.eventDetail, builder: (ctx, state) => EventDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.createEvent, builder: (ctx, state) => const CreateEventScreen()),

      // ── Phase 3 ────────────────────────────────────────────────────────────
      GoRoute(path: AppRoutes.vehicleRental, builder: (ctx, state) => const RentalListScreen()),
      GoRoute(path: AppRoutes.rentalDetail, builder: (ctx, state) => RentalDetailScreen(id: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.listVehicle, builder: (ctx, state) => const ListVehicleScreen()),
      GoRoute(path: AppRoutes.gpsControl, builder: (ctx, state) => GpsControlScreen(vehicleId: state.pathParameters['vehicleId']!)),
    ],
  );
});
