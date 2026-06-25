# Current Working State — June 24, 2026

This file tracks exactly what's been fixed and what's still pending, since this
project has been through a long debugging session. Read this before doing
anything else.

## ✅ Fixed and confirmed working on your Mac

1. **Import path bug** in `lib/shared/providers/providers.dart` — was missing
   one `../` level on 4 service imports + the models import. Fixed.
2. **`CardTheme` → `CardThemeData`** in `lib/core/theme/app_theme.dart` line 73
   — newer Flutter SDK renamed this type. Fixed.
3. **`test/widget_test.dart`** — was referencing a default `MyApp` class that
   doesn't exist; rewritten to reference the real `CityApp` class.
4. **Razorpay disabled** — `razorpay_flutter` package has a known bug where it
   ships two Android modules both declaring the `com.razorpay` namespace,
   which newer Android Gradle Plugin versions reject as a build error. The
   dependency is commented out in `pubspec.yaml` and `payment_service.dart`
   is replaced with a no-op stub. **Property, City Guide, and Handyman don't
   need payments**, so this has zero impact on those three features.
5. **`compileSdk` / `targetSdk` set to 36** in `android/app/build.gradle.kts`
   — was resolving to a stale value (33) through `flutter.compileSdkVersion`.
6. **AGP downgraded from 9.0.1 → 8.6.0**, Kotlin plugin downgraded to 1.9.24,
   Gradle wrapper downgraded from 9.1.0 → 8.7. AGP 9.x is too new — Flutter's
   own Gradle integration tooling isn't compatible with it yet (this caused
   the `groovy.xml.QName` crash). AGP 8.6 + Gradle 8.7 is the stable,
   well-supported combination for current Flutter versions.
7. **Duplicate Flutter SDK installs resolved** — there was a second, broken
   Flutter install at `~/development/flutter` (likely from Antigravity)
   that was shadowing the healthy Homebrew install
   (`/opt/homebrew/Caskroom/flutter/stable/flutter`) in your shell PATH via
   `~/.zshrc`. Fixed by removing the conflicting PATH line.

## ⚠️ Still pending — Firebase not yet connected

You have **not yet run `flutterfire configure`**. This means:
- No `lib/firebase_options.dart`
- No `android/app/google-services.json`
- `Firebase.initializeApp()` in `main.dart` will fail at runtime

**This is almost certainly why you're seeing a blank screen / Flutter logo
with no content** — every one of the three built features (Property, City
Guide, Handyman) streams data from Firestore, so without a connected Firebase
project, those screens have nothing to render and the app likely throws on
startup before anything appears.

### To fix — run this next:
```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
cd ~/Documents/projects/cityapp
flutterfire configure --project=your-firebase-project-id
```

Then create the actual Firebase project first at
https://console.firebase.google.com if you haven't already, enable:
- Authentication → Phone sign-in
- Firestore Database (region: asia-south1, test mode)
- Storage

### After Firebase is connected, you'll also need to seed data
The City Guide screen pulls from a `city_guide_entries` Firestore collection
that starts empty. The 6 seed entries (Taj Mahal, Agra Fort, Fatehpur Sikri,
Peshawri, Deviram Sweets, Sadar Bazaar) are defined in
`lib/features/city_guide/models/city_guide_entry.dart` as `CityGuideEntry.seedData`
— these need to be manually pushed to Firestore once, either via the Firebase
Console or a one-time seed script.

Property and Handyman listings will also show an empty state ("No listings
yet") until real data exists in Firestore — this is expected and correct
behavior, not a bug.

## 🔜 Not yet built
- Auth flow (phone OTP screens) — currently stub screens only
- Community Feed, Jobs, Blood Donor, Buy & Sell, Women Safety — stub screens only
- Phase 2/3/4 features — stub screens only
