# [APP NAME] — Flutter Project Structure

## Repository Layout

```
cityapp/
├── lib/                          # Mobile app (Android + iOS)
│   ├── main.dart                 # Entry point — Firebase init, Riverpod, router
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart   # Full color system (primary, safety, verified)
│   │   │   └── app_strings.dart  # All user-facing text — i18n-ready
│   │   ├── router/
│   │   │   └── app_router.dart   # go_router — all Phase 1-3 routes
│   │   ├── theme/
│   │   │   └── app_theme.dart    # Material 3 theme (buttons, cards, inputs)
│   │   └── services/
│   │       ├── firebase_service.dart         # Firestore collections, flag system, ratings
│   │       ├── women_safety_service.dart     # SOS, fake call, safe home
│   │       ├── gps_kill_switch_service.dart  # MQTT — Phase 3 vehicle kill switch
│   │       └── payment_service.dart          # Razorpay — tutor ₹49, rentals, tickets
│   ├── features/
│   │   ├── auth/                 # Phone OTP → Locality selection
│   │   ├── city_guide/           # Phase 1 — monuments, eateries, offline
│   │   ├── property/             # Phase 1 — zero commission listings
│   │   ├── jobs/                 # Phase 1 — hyperlocal job board
│   │   ├── community/            # Phase 1 — neighbourhood feed
│   │   ├── handyman/             # Phase 1 — rated directory, availability toggle
│   │   ├── tutors/               # Phase 1 — ₹49/month subscription revenue
│   │   ├── blood_donor/          # Phase 1 — trust builder, blood group search
│   │   ├── hospital/             # Phase 1 — doctor/hospital directory
│   │   ├── buysell/              # Phase 1 — hyperlocal classifieds, safe meetup
│   │   ├── women_safety/         # Phase 1 — SOS, fake call, safe spots
│   │   ├── shop/                 # Phase 2 — local storefronts + delivery
│   │   ├── vehicle_cleaning/     # Phase 2 — doorstep cleaning subscription
│   │   ├── events/               # Phase 2 — listings + ticketing
│   │   ├── vehicle_rental/       # Phase 3 — P2P rental with GPS kill switch
│   │   └── advertising/          # Phase 4 — B2B placement management
│   └── shared/
│       ├── models/models.dart    # AppUser, PropertyListing, ServiceProvider...
│       ├── providers/providers.dart  # Riverpod — auth, SOS, cart, locality
│       └── widgets/
│           └── main_scaffold.dart    # Bottom nav shell
├── admin/                        # Flutter Web admin dashboard
│   └── lib/main.dart             # Dashboard, listings, bans, GPS, advertising
├── pubspec.yaml                  # All dependencies with phase annotations
├── .env.example                  # API key template
├── .env                          # NEVER COMMIT — your real keys
└── .gitignore                    # Protects keys and build artifacts
```

---

## First-Time Setup

### 1. Clone and install Flutter
```bash
flutter pub get
```

### 2. Firebase setup
```bash
# Install Firebase CLI
npm install -g firebase-tools
firebase login

# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure — generates google-services.json and GoogleService-Info.plist
flutterfire configure --project=your-firebase-project-id
```

### 3. Environment variables
```bash
cp .env.example .env
# Fill in: GOOGLE_MAPS_API_KEY, RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET
```

### 4. Android — Add Google Maps key
In `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}"/>
```

### 5. iOS — Add Google Maps key
In `ios/Runner/AppDelegate.swift`:
```swift
GMSServices.provideAPIKey("YOUR_KEY_HERE")
```

### 6. Run
```bash
# Android / iOS
flutter run

# Admin dashboard (Flutter Web)
cd admin && flutter run -d chrome
```

---

## Firestore Security Rules (starter)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Users can only read/write their own profile
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }

    // Property listings — authenticated users can create, owner can edit
    match /property_listings/{id} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.ownerUid;
    }

    // Handymen / Tutors — provider owns their profile
    match /handymen/{id} {
      allow read: if true;
      allow write: if request.auth.uid == resource.data.uid;
    }
    match /tutors/{id} {
      allow read: if true;
      allow write: if request.auth.uid == resource.data.uid;
    }

    // SOS sessions — owner only, emergency read for contacts
    match /sos_sessions/{id} {
      allow read, write: if request.auth.uid == resource.data.uid;
    }

    // Banned phones — admin only
    match /banned_phones/{phone} {
      allow read: if request.auth != null;
      allow write: if false; // Admin SDK only
    }

    // Admin collections — no client access
    match /admin_logs/{id} { allow read, write: if false; }
    match /flagged_content/{id} {
      allow read: if false;
      allow create: if request.auth != null; // Anyone can flag
    }
  }
}
```

---

## Firestore Indexes Needed

Create these in Firebase Console → Firestore → Indexes:

| Collection | Fields | Purpose |
|---|---|---|
| `property_listings` | `locality ASC, isActive ASC, createdAt DESC` | Local property search |
| `handymen` | `locality ASC, isAvailable ASC, rating DESC` | Available handymen by area |
| `tutors` | `locality ASC, isSubscribed ASC, isAvailable ASC, rating DESC` | Paid tutors first |
| `blood_donors` | `bloodGroup ASC, locality ASC, isAvailable ASC` | Emergency blood search |
| `sale_items` | `locality ASC, category ASC, isSold ASC, lastBumpedAt DESC` | Buy/sell browse |
| `community_posts` | `locality ASC, createdAt DESC` | Local feed |
| `safety_alerts` | `locality ASC, isActive ASC, postedAt DESC` | Women safety alerts |

---

## Phase Activation Checklist

### Phase 1 (Months 1-4)
- [ ] Firebase project created and configured
- [ ] Phone OTP auth working
- [ ] Locality selection on first launch
- [ ] Property listings CRUD + flag system
- [ ] Handyman directory with availability toggle
- [ ] Tutor directory with ₹49 Razorpay subscription
- [ ] Blood donor emergency broadcast
- [ ] Women safety SOS + fake call
- [ ] Community feed with locality filter
- [ ] City Guide with offline Hive cache

### Phase 2 (Months 4-9)
- [ ] Shop storefront onboarding flow
- [ ] Rider app (separate Flutter app)
- [ ] Order management + COD flow
- [ ] Cleaning subscription Razorpay recurring
- [ ] Event listings + ticketing

### Phase 3 (Months 8-14)
- [ ] GPS device procurement (Concox/Jimi/Teltonika)
- [ ] MQTT broker setup (AWS IoT or HiveMQ)
- [ ] Vehicle listing with GPS pairing
- [ ] Kill switch tested end-to-end
- [ ] Geofence rules uploaded to device firmware
- [ ] Rental insurance API (Acko/Toffee)

### Phase 4 (Months 12-18)
- [ ] Advertising placement tiers in admin
- [ ] Business onboarding flow
- [ ] Featured listing Razorpay

---

## Tech Stack Summary

| Layer | Technology | Why |
|---|---|---|
| Mobile | Flutter (Dart) | Single codebase: Android + iOS + Web |
| State | Riverpod 2.x | Type-safe, testable, scales to complexity |
| Routing | go_router | Deep linking, shell routes, typed params |
| Backend P1-2 | Firebase | Auth, Firestore, Storage, FCM, Realtime DB |
| Backend P3+ | Node.js + PostgreSQL | When Firestore limits hit at scale |
| Maps | Google Maps Flutter | Geofencing, GPS tracking, safe spots |
| Payments | Razorpay | UPI, cards, India-first |
| GPS (P3) | MQTT + Concox/Jimi | IoT kill switch, offline geofence |
| Admin | Flutter Web | Same codebase, fast to build |
