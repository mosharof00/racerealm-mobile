# Race Realm mobile

Flutter app for Participants and Organizers on Android and iOS. The Laravel API and React admin are maintained in the backend repository.

## Local development

Use Flutter 3.47.7 or the version validated by your team. Android builds use JDK 17. iOS builds use Xcode and CocoaPods. Start the backend first, then run:

```sh
flutter pub get
flutter test
flutter run -d <device-id> --dart-define=RACE_REALM_API_URL=http://127.0.0.1:8775/api
```

Use `10.0.2.2` in place of `127.0.0.1` for the standard Android emulator. Debug Android builds allow HTTP to emulator loopback addresses. Release builds require an HTTPS API endpoint. Use a synthetic dataset for development.

## Service settings

The email login and race workflows can use the local API without Firebase or Stripe project settings. To initialize Firebase, supply all four build defines `RACE_REALM_FIREBASE_API_KEY`, `RACE_REALM_FIREBASE_APP_ID`, `RACE_REALM_FIREBASE_SENDER_ID`, and `RACE_REALM_FIREBASE_PROJECT_ID`. Use settings for the build's platform and environment. Android can also consume its local `android/app/google-services.json` when present. The payment response can supply the Stripe publishable key, or the build can set `RACE_REALM_STRIPE_PUBLISHABLE_KEY`. Use provider test projects for development. Supply native Maps configuration and release signing through the approved project accounts before release.

## Race timer regression

Seed the backend with `LocalRaceDemoSeeder`. On the Android emulator, run:

```sh
flutter test -d <device-id> \
  --dart-define=RACE_REALM_API_URL=http://10.0.2.2:8775/api \
  --dart-define="RACE_REALM_DEMO_PASSWORD=$RACE_REALM_DEMO_PASSWORD" \
  integration_test/race_timer_test.dart
```

Use the iPhone simulator device ID and `127.0.0.1` for iOS. Use only the synthetic fixture accounts and events for this test.
