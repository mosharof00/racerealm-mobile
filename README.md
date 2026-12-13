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

## Organizer race timing

Start the event online to save the race and roster to the phone. During the race, tap a bib to record its finish or use **No Bib** to save a time for later assignment. After leaving the race, reopen it from **Race Timer** on the Organizer home screen. The board shows the number of finishes awaiting sync and retries while open. Reconnect and sync the queue before ending the race. Use one timing phone per event for the current workflow.

In **Keypad**, enter a bib and tap **Enter** to queue it. **Record next finish** uses the first queued bib, and **Record same time** saves one elapsed time for all queued bibs. To record a typed bib immediately, tap **Record bib finish**. The phone saves the queue with the race, including while offline.

## Race timer regression

Seed the backend with `LocalRaceDemoSeeder`. On the Android emulator, run:

```sh
flutter test -d <device-id> \
  --dart-define=RACE_REALM_API_URL=http://10.0.2.2:8775/api \
  --dart-define="RACE_REALM_DEMO_PASSWORD=$RACE_REALM_DEMO_PASSWORD" \
  integration_test/race_timer_test.dart
```

Use the iPhone simulator device ID and `127.0.0.1` for iOS. Use only the synthetic fixture accounts and events for this test.

To exercise storage across two separate app launches, add `--no-uninstall --dart-define=RACE_REALM_TIMING_PHASE=save` to the first run. Run the same command with `RACE_REALM_TIMING_PHASE=resume` on the same device using the same app ID and local API URL. This fixture drops API requests and selected server responses to verify offline capture and replay.
