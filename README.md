# Crypto Mining Tycoon

A dark, premium-themed **virtual** idle mining game built with Flutter and
Firebase. There is no real cryptocurrency, blockchain integration, or
real-money payment processing anywhere in this project — "mining" is a
game mechanic, and the in-game currency is **Mining Credits (MC)**, a
fictional point system.

## Tech stack

- Flutter (stable channel, Dart ≥ 3.4, null-safe)
- Firebase Core, Auth (Anonymous), Cloud Firestore, Cloud Storage, Cloud Messaging
- Provider for state management
- Material Design 3, dark theme with green/gold accents
- Clean Architecture: `domain` → `data` → `presentation`

## Project structure

```
lib/
  core/            constants, theme, DI, error types, reusable widgets
  domain/          entities, repository interfaces, use cases (pure Dart)
  data/            models, Firebase data sources, repository implementations
  presentation/    providers (state), screens, widgets
  firebase_options.dart   generated from your google-services.json
  main.dart / app.dart
android/           full Gradle project, minSdk 29 (Android 10+)
firestore.rules / firestore.indexes.json
```

## Firebase setup

1. `android/app/google-services.json` is already populated from the file you
   provided (project `crypto-mining-tycoon-7ab62`).
2. In the [Firebase console](https://console.firebase.google.com) for that
   project, enable:
   - **Authentication → Sign-in method → Anonymous**
   - **Firestore Database** (start in production mode, then deploy
     `firestore.rules` below)
   - **Storage** (default bucket is already referenced in the config)
3. Deploy security rules and indexes (requires the Firebase CLI):
   ```
   firebase deploy --only firestore:rules,firestore:indexes
   ```

## Firestore schema

```
users/{uid}
  username: string
  premium: bool          // default false — set true manually / via admin flow
  balance: number         // default 0
  miningSpeed: number     // default 1
  totalMined: number      // default 0
  createdAt: timestamp
  referredBy: string?
  referralCode: string
  referralCount: number
  isMining: bool
  activeMachine: "basic" | "premium"
  miningStartedAt: timestamp?

mining_history/{sessionId}
  uid, machineType, creditsEarned, startedAt, endedAt, durationSeconds

reward_requests/{requestId}      // generic admin-review queue, NOT a payment API
  uid: string
  amount: number         // must be >= 70 (enforced client-side and in rules)
  status: "Pending" | "Approved" | "Rejected"
  createdAt: timestamp
```

The `reward_requests` collection is intentionally just data. Approving or
rejecting a request is done by a human admin (Firebase console, or a future
admin panel) editing the `status` field directly — the app never contacts a
payment gateway or blockchain network.

### Premium unlock

Flip `premium` to `true` on a user's document (via the Firebase console or
your own admin tooling) and the app automatically unlocks the Premium
Machine for that user — no extra client action needed, since the dashboard
reads `premium` live from Firestore.

## Running the project

1. Install Flutter (stable) and Android Studio with the Android 14 (API 35) SDK.
2. `flutter pub get`
3. Open `android/local.properties` and point `sdk.dir` / `flutter.sdk` at
   your local install paths (a template is already included).
4. `flutter run` (device/emulator on Android 10+, API 29+)

## Building a release APK

```
flutter build apk --release
```

The output APK lands in `build/app/outputs/flutter-apk/app-release.apk`.
The project currently signs release builds with the **debug keystore** so it
builds out of the box; before publishing, generate your own keystore and
wire it into `android/app/build.gradle` (`signingConfigs.release`).

## Tests

```
flutter test
```

Includes a unit test suite for the pure mining-yield calculation
(`test/mining_usecase_test.dart`), which is isolated from Firebase so it
runs instantly with no emulator required.

## Currency & compliance note

"Mining Credits" have no real-world monetary value and are not
redeemable for cryptocurrency, cash, or any other real asset through this
app. The redemption flow under **Redeem Credits** only files a request for
manual admin review inside your own systems — you are responsible for
deciding what (if anything) a redeemed request grants a user, and for any
disclosures that requires in your Play Store listing and in-app copy.
