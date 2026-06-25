import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────────────────────────────────────
// USER MODEL
// ─────────────────────────────────────────────────────────────────────────────

enum UserRole { resident, tourist, serviceProvider, shopOwner, admin }

class AppUser {
  final String uid;
  final String phone;
  final String? name;
  final String? locality;       // Selected locality in Agra
  final String? city;           // For multi-city expansion
  final bool isAadhaarVerified;
  final UserRole role;
  final bool isBanned;
  final DateTime? bannedUntil;
  final int flagCount;          // Community flags received
  final DateTime createdAt;

  const AppUser({
    required this.uid,
    required this.phone,
    this.name,
    this.locality,
    this.city = 'Agra',
    this.isAadhaarVerified = false,
    this.role = UserRole.resident,
    this.isBanned = false,
    this.bannedUntil,
    this.flagCount = 0,
    required this.createdAt,
  });

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      phone: d['phone'],
      name: d['name'],
      locality: d['locality'],
      city: d['city'] ?? 'Agra',
      isAadhaarVerified: d['isAadhaarVerified'] ?? false,
      role: UserRole.values.byName(d['role'] ?? 'resident'),
      isBanned: d['isBanned'] ?? false,
      bannedUntil: d['bannedUntil'] != null ? (d['bannedUntil'] as Timestamp).toDate() : null,
      flagCount: d['flagCount'] ?? 0,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'phone': phone,
    'name': name,
    'locality': locality,
    'city': city,
    'isAadhaarVerified': isAadhaarVerified,
    'role': role.name,
    'isBanned': isBanned,
    'bannedUntil': bannedUntil,
    'flagCount': flagCount,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

// ─────────────────────────────────────────────────────────────────────────────
// PROPERTY LISTING
// ─────────────────────────────────────────────────────────────────────────────

enum PropertyType { residentialRent, residentialSale, commercial, pgHostel }
enum BhkType { rk, bhk1, bhk2, bhk3, bhk4plus }

class PropertyListing {
  final String id;
  final String ownerUid;
  final String ownerPhone;
  final bool isOwnerVerified;
  final PropertyType type;
  final BhkType? bhk;
  final double price;            // Rent/month or sale price
  final String locality;
  final String address;
  final String description;
  final List<String> photoUrls;
  final List<String> amenities;
  final int flagCount;
  final bool isActive;
  final DateTime createdAt;

  const PropertyListing({
    required this.id,
    required this.ownerUid,
    required this.ownerPhone,
    this.isOwnerVerified = false,
    required this.type,
    this.bhk,
    required this.price,
    required this.locality,
    required this.address,
    required this.description,
    this.photoUrls = const [],
    this.amenities = const [],
    this.flagCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  factory PropertyListing.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return PropertyListing(
      id: doc.id,
      ownerUid: d['ownerUid'],
      ownerPhone: d['ownerPhone'],
      isOwnerVerified: d['isOwnerVerified'] ?? false,
      type: PropertyType.values.byName(d['type']),
      bhk: d['bhk'] != null ? BhkType.values.byName(d['bhk']) : null,
      price: (d['price'] as num).toDouble(),
      locality: d['locality'],
      address: d['address'],
      description: d['description'],
      photoUrls: List<String>.from(d['photoUrls'] ?? []),
      amenities: List<String>.from(d['amenities'] ?? []),
      flagCount: d['flagCount'] ?? 0,
      isActive: d['isActive'] ?? true,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SERVICE PROVIDER (Handyman / Tutor)
// ─────────────────────────────────────────────────────────────────────────────

enum ProviderType { handyman, tutor }
enum HandymanCategory { electrical, plumbing, carpentry, painting, acRepair, pestControl, applianceRepair, welding }

class ServiceProvider {
  final String id;
  final String uid;
  final String name;
  final String phone;
  final ProviderType type;
  final List<String> categories;   // HandymanCategory names or subjects for tutors
  final String locality;
  final bool isAvailable;          // Availability toggle
  final bool isAadhaarVerified;
  final double rating;
  final int reviewCount;
  final String? bio;
  final String? photoUrl;
  // Tutor-specific
  final List<String>? subjects;
  final List<String>? classesTaught;
  final double? monthlyFee;
  final bool? isSubscribed;        // ₹49/month subscription active
  final DateTime? subscriptionExpiry;

  const ServiceProvider({
    required this.id,
    required this.uid,
    required this.name,
    required this.phone,
    required this.type,
    required this.categories,
    required this.locality,
    this.isAvailable = true,
    this.isAadhaarVerified = false,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.bio,
    this.photoUrl,
    this.subjects,
    this.classesTaught,
    this.monthlyFee,
    this.isSubscribed,
    this.subscriptionExpiry,
  });

  factory ServiceProvider.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ServiceProvider(
      id: doc.id,
      uid: d['uid'],
      name: d['name'],
      phone: d['phone'],
      type: ProviderType.values.byName(d['type']),
      categories: List<String>.from(d['categories'] ?? []),
      locality: d['locality'],
      isAvailable: d['isAvailable'] ?? true,
      isAadhaarVerified: d['isAadhaarVerified'] ?? false,
      rating: (d['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: d['reviewCount'] ?? 0,
      bio: d['bio'],
      photoUrl: d['photoUrl'],
      subjects: d['subjects'] != null ? List<String>.from(d['subjects']) : null,
      classesTaught: d['classesTaught'] != null ? List<String>.from(d['classesTaught']) : null,
      monthlyFee: (d['monthlyFee'] as num?)?.toDouble(),
      isSubscribed: d['isSubscribed'],
      subscriptionExpiry: d['subscriptionExpiry'] != null ? (d['subscriptionExpiry'] as Timestamp).toDate() : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// JOB LISTING
// ─────────────────────────────────────────────────────────────────────────────

class JobListing {
  final String id;
  final String posterUid;
  final String businessName;
  final String jobTitle;
  final String description;
  final String locality;
  final double? salaryMin;
  final double? salaryMax;
  final String contactPhone;
  final bool isActive;
  final int flagCount;
  final DateTime createdAt;

  const JobListing({
    required this.id,
    required this.posterUid,
    required this.businessName,
    required this.jobTitle,
    required this.description,
    required this.locality,
    this.salaryMin,
    this.salaryMax,
    required this.contactPhone,
    this.isActive = true,
    this.flagCount = 0,
    required this.createdAt,
  });

  factory JobListing.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return JobListing(
      id: doc.id,
      posterUid: d['posterUid'],
      businessName: d['businessName'],
      jobTitle: d['jobTitle'],
      description: d['description'],
      locality: d['locality'],
      salaryMin: (d['salaryMin'] as num?)?.toDouble(),
      salaryMax: (d['salaryMax'] as num?)?.toDouble(),
      contactPhone: d['contactPhone'],
      isActive: d['isActive'] ?? true,
      flagCount: d['flagCount'] ?? 0,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOOD DONOR
// ─────────────────────────────────────────────────────────────────────────────

enum BloodGroup { aPos, aNeg, bPos, bNeg, abPos, abNeg, oPos, oNeg }

class BloodDonor {
  final String id;
  final String uid;
  final String name;
  final String phone;
  final BloodGroup bloodGroup;
  final String locality;
  final bool isAvailable;          // Toggle off after donating
  final DateTime? lastDonatedAt;
  final int donationCount;

  const BloodDonor({
    required this.id,
    required this.uid,
    required this.name,
    required this.phone,
    required this.bloodGroup,
    required this.locality,
    this.isAvailable = true,
    this.lastDonatedAt,
    this.donationCount = 0,
  });

  factory BloodDonor.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return BloodDonor(
      id: doc.id,
      uid: d['uid'],
      name: d['name'],
      phone: d['phone'],
      bloodGroup: BloodGroup.values.byName(d['bloodGroup']),
      locality: d['locality'],
      isAvailable: d['isAvailable'] ?? true,
      lastDonatedAt: d['lastDonatedAt'] != null ? (d['lastDonatedAt'] as Timestamp).toDate() : null,
      donationCount: d['donationCount'] ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BUY & SELL ITEM
// ─────────────────────────────────────────────────────────────────────────────

enum ItemCondition { brandNew, likeNew, good, fair }
enum ItemCategory { electronics, furniture, clothing, books, vehicles, appliances, toys, sports, musical, other }

class SaleItem {
  final String id;
  final String sellerUid;
  final String sellerPhone;
  final bool isSellerVerified;
  final String title;
  final String description;
  final double price;
  final ItemCondition condition;
  final ItemCategory category;
  final String locality;
  final List<String> photoUrls;
  final bool isSold;
  final int flagCount;
  final DateTime createdAt;
  final DateTime? lastBumpedAt;   // Free bump every 48h

  const SaleItem({
    required this.id,
    required this.sellerUid,
    required this.sellerPhone,
    this.isSellerVerified = false,
    required this.title,
    required this.description,
    required this.price,
    required this.condition,
    required this.category,
    required this.locality,
    this.photoUrls = const [],
    this.isSold = false,
    this.flagCount = 0,
    required this.createdAt,
    this.lastBumpedAt,
  });

  factory SaleItem.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return SaleItem(
      id: doc.id,
      sellerUid: d['sellerUid'],
      sellerPhone: d['sellerPhone'],
      isSellerVerified: d['isSellerVerified'] ?? false,
      title: d['title'],
      description: d['description'],
      price: (d['price'] as num).toDouble(),
      condition: ItemCondition.values.byName(d['condition']),
      category: ItemCategory.values.byName(d['category']),
      locality: d['locality'],
      photoUrls: List<String>.from(d['photoUrls'] ?? []),
      isSold: d['isSold'] ?? false,
      flagCount: d['flagCount'] ?? 0,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      lastBumpedAt: d['lastBumpedAt'] != null ? (d['lastBumpedAt'] as Timestamp).toDate() : null,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PHASE 3 — VEHICLE (Rental)
// ─────────────────────────────────────────────────────────────────────────────

enum VehicleType { bike, scooty, bicycle }

class RentalVehicle {
  final String id;
  final String ownerUid;
  final String ownerPhone;
  final VehicleType type;
  final String make;               // e.g. Honda Activa
  final String locality;
  final double ratePerHour;
  final double ratePerDay;
  final List<String> photoUrls;
  final bool isAvailable;
  final bool isGpsInstalled;
  final String? gpsDeviceId;       // Links to MQTT topic for kill switch
  final double rating;
  final int reviewCount;
  final DateTime createdAt;

  const RentalVehicle({
    required this.id,
    required this.ownerUid,
    required this.ownerPhone,
    required this.type,
    required this.make,
    required this.locality,
    required this.ratePerHour,
    required this.ratePerDay,
    this.photoUrls = const [],
    this.isAvailable = true,
    this.isGpsInstalled = false,
    this.gpsDeviceId,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.createdAt,
  });

  factory RentalVehicle.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return RentalVehicle(
      id: doc.id,
      ownerUid: d['ownerUid'],
      ownerPhone: d['ownerPhone'],
      type: VehicleType.values.byName(d['type']),
      make: d['make'],
      locality: d['locality'],
      ratePerHour: (d['ratePerHour'] as num).toDouble(),
      ratePerDay: (d['ratePerDay'] as num).toDouble(),
      photoUrls: List<String>.from(d['photoUrls'] ?? []),
      isAvailable: d['isAvailable'] ?? true,
      isGpsInstalled: d['isGpsInstalled'] ?? false,
      gpsDeviceId: d['gpsDeviceId'],
      rating: (d['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: d['reviewCount'] ?? 0,
      createdAt: (d['createdAt'] as Timestamp).toDate(),
    );
  }
}
