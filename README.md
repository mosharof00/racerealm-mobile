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

Choose **Start race** for a standard online start or prepare the event for offline timing. During the race, tap a bib to record its finish or use **No Bib** to save a time for later assignment. After leaving the race, reopen it from **Race Timer** on the Organizer home screen. The board shows the number of finishes awaiting sync and retries while open. Reconnect and sync the queue before ending the race.

In **Keypad**, enter a bib and tap **Enter** to queue it. **Record next finish** uses the first queued bib, and **Record same time** saves one elapsed time for all queued bibs. To record a typed bib immediately, tap **Record bib finish**. The phone saves the queue with the race, including while offline.

For the voice prototype, tap **Speak bib** once per command and say each digit, then “enter” or “tap.” For example, “one two three enter” queues bib 123, and “one two three tap” records its finish as soon as the recognizer finalizes the command. The app requires on-device US English recognition, which depends on the device and installed language model. Use the keypad if speech access is unavailable or the command is unclear. Before using voice for official finishes, measure recognition accuracy and the delay from speech to capture on the race devices.

## Prepare an offline race

1. While connected, sign in on each timing phone with the same Organizer account. Open **Race Timer**, choose the event, and open the roster.
2. On the lead phone, select the runners and choose **Prepare offline timing**. Set the number of phones, including the lead, and create the timing plan. On each additional phone, choose **Download existing plan**. Use automatic date and time.
3. On the lead, choose **Refresh plan online** and verify that all phones have joined. Use the same refresh to check the phone’s clock if the saved plan is older than two days. Prepare the plan after the start list is settled.
4. At the start, open the prepared race and tap **Start prepared race** on the lead. Share its start code with the other timing phones. Enter it on each phone under **Join prepared race**. Each device saves finishes locally while disconnected.
5. On secondary phones, use **Finish this phone** and let the app sync. The lead can end the race online after every other phone has finished syncing. The first synced time stays official if two phones capture the same bib. The other capture is retained for review.

## Review and publish results

After ending a race, open **Review results** from Race Control or select the event again from **Race Timer**. Use **Finish review** to assign or dismiss each No Bib capture and choose whether to keep a duplicate time. In **Standings**, the pencil button opens a correction for finish time, Did not finish, or Did not start. Each change requires a reason and appears in **History**.

**Publish results** locks the standings and makes them available on the existing event leaderboard. Equal elapsed milliseconds share an overall place. Filtered views keep that overall place. If a save loses its connection, use **Retry save**. If another organizer session changed the draft, reload the results before making another edit.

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

For the results workflow, run the same command with `integration_test/race_results_test.dart` on Android against a fresh demo database. The test creates and publishes results for the synthetic Local Android 5K event.

## Push notification check

Push needs the Firebase config files from the project's Firebase console: `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`. Both are kept out of git, and the iOS build fails without the plist. The backend needs `FIREBASE_CREDENTIALS` pointing at a service-account key for the same Firebase project, plus a running `php artisan queue:work`.

On an Android emulator with Google Play, or on a phone, run `integration_test/push_notifications_test.dart` the same way as the race timer test against a database seeded with `LocalRaceDemoSeeder`. The test signs in as the demo participant, leaves and rejoins Local Android 5K, and waits for the real "Event Registration Confirmed" push and its entry in the notification list. It cannot answer Android's notification permission prompt. Grant the permission as soon as the test installs the app:

```sh
until adb shell pm grant com.racerealm.app android.permission.POST_NOTIFICATIONS 2>/dev/null; do sleep 0.25; done
```

`integration_test/signed_in_devices_test.dart` runs the same way. It checks the signed-in devices list, signing out another device (its token must stop working at once), and **Sign out of all devices**.

`integration_test/moderation_test.dart` also runs the same way. Another runner posts three times. The participant then reports one post, hides one, and blocks the runner from the third, and each post must leave the feed. Finally the participant unblocks the runner from **Blocked users**.

`integration_test/social_test.dart` runs the same way. The participant likes another runner's post (the server must count the like), comments, replies, and deletes the comment with its reply. Then they create a post, edit it and delete it.

`integration_test/club_detail_test.dart` runs the same way against the seeded **Local Run Club**. The participant opens the club from the Club tab, asks to join, cancels and asks again. The organizer approves through the API. The participant then joins and leaves the club challenge, posts in the club, and leaves the club. The run ends where it started, so it can be repeated.

`integration_test/event_create_test.dart` signs in as the organizer and creates an event with a GPS pin, a 10K distance and an access code. It checks the server stored exactly those values, saves the event unchanged from the edit screen, and checks nothing was overwritten. It also adds a second, paid "VIP" ticket and checks both tickets keep their ids after the edit. Then a runner is refused without the code and accepted with it, and the event is deleted. Before running it, give the emulator a position and location permission:

```sh
adb emu geo fix -119.2921 36.3302
adb shell pm grant com.racerealm.app android.permission.ACCESS_FINE_LOCATION
```

`integration_test/race_search_test.dart` signs in as the participant and opens **Search races**. It searches by name (in any letter case), filters by Virtual and Physical, clears the search and opens a race.

`integration_test/wallet_test.dart` signs in as the organizer and opens **Wallet**. The demo seeder's finished paid race, "Local Fall 10K", gives the organizer $120 to withdraw. The test does the following:

- refuses an amount below the minimum
- withdraws $50 by bank transfer
- withdraws the rest to Stripe with **Max**
- checks that **Withdraw** is refused at $0
- cancels the Stripe request
- checks the Pending tab

At the end it cancels whatever it left pending, so the balance is back to $120 and the test can run again.

`integration_test/shop_test.dart` signs in as the participant and buys from the shop. The demo seeder stocks "Finisher Tee" (sizes and colours, with large blue sold out) and "Race Realm Cap", and gives the participant 1000 points. Each re-seed restocks them and refills the points. The test does the following:

- picks a size and colour; the sold-out combination can't be chosen
- adds 2 tees to the cart
- fills in the delivery address
- pays with points
- checks the confirmation, the points left and **My orders**

Card payment needs Stripe test keys in the backend `.env` (`STRIPE_KEY`, `STRIPE_SECRET`). Without them, checkout offers points only.

The demo seeder also adds "Local Winter Half", an upcoming race whose ticket costs $30, and two promo codes from the demo organizer: `LOCAL10` takes 10% off any of their events, and `RUNFREE` makes the Winter Half free. Each re-seed reopens the race and resets both codes.

- `integration_test/promo_code_test.dart` signs in as the organizer. It creates a code for the Winter Half (ended races are not offered), turns the code off, then deletes it.
- `integration_test/promo_join_test.dart` signs in as the participant and joins the Winter Half. A wrong code is refused, `LOCAL10` shows $27.00, and `RUNFREE` registers the runner without payment, so no Stripe keys are needed. Re-seed before running it again.

Run the two tests one after the other. Clear the app's data in between (`adb -s <device> shell pm clear com.racerealm.app`), so the second test can sign in as the other user.

`integration_test/profile_goals_test.dart` signs in as the participant and opens **Settings → App Settings**. It changes the daily step goal and the target weight (in pounds), then checks that the server saved both and that the list shows the saved values.
