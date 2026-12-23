// End-to-end push check against a local API seeded with LocalRaceDemoSeeder,
// with `php artisan queue:work` running and FIREBASE_CREDENTIALS set for the
// same Firebase project as the app's google-services.json. Needs an Android
// emulator or phone with Google Play services, and notification permission
// granted to the app (see README).
// ignore_for_file: deprecated_member_use
import 'package:aarongonzales01/features/notifications/presentation/notifications_screen.dart';
import 'package:aarongonzales01/features/user/user_navigation_menu.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/push_notifications.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'race_timer_test.dart' show tapText, waitFor;

const slug = 'local-android-5k';
const confirmation = 'Event Registration Confirmed';

Future<void> loginAsParticipant(WidgetTester tester) async {
  const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
  expect(password, isNotEmpty);
  final home = find.byType(UserNavigationMenu);
  for (var step = 0; step < 4 && home.evaluate().isEmpty; step++) {
    final ready = await waitFor(
      tester,
      find
          .byWidgetPredicate(
            (widget) =>
                (widget is Text &&
                    {
                      'Skip',
                      'Get started',
                      'Welcome Back to RaceRealm',
                    }.contains(widget.data)) ||
                widget is UserNavigationMenu,
          )
          .hitTestable(),
    );
    final widget = tester.widget(ready);
    if (widget is Text && widget.data != 'Welcome Back to RaceRealm') {
      await tapText(tester, widget.data!);
    } else {
      break;
    }
  }
  if (home.evaluate().isEmpty) {
    await waitFor(tester, find.byType(EditableText));
    await tester.enterText(
      find.byType(EditableText).at(0),
      'participant@racerealm.test',
    );
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 300));
    await tapText(tester, 'Login');
  }
  await waitFor(tester, home);
}

Future<T> pumpUntil<T>(
  WidgetTester tester,
  Future<T> future, {
  Duration timeout = const Duration(seconds: 90),
}) async {
  T? value;
  Object? error;
  var done = false;
  future.then(
    (result) {
      value = result;
      done = true;
    },
    onError: (Object e) {
      error = e;
      done = true;
    },
  );
  final deadline = DateTime.now().add(timeout);
  while (!done) {
    if (DateTime.now().isAfter(deadline)) fail('Timed out after $timeout');
    await tester.pump(const Duration(milliseconds: 250));
  }
  if (error != null) throw error!;
  return value as T;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Joining an event delivers a real push and lists it in the app', (
    tester,
  ) async {
    application.main();
    await loginAsParticipant(tester);

    // The home screen already registered the phone; run the same step again
    // and wait for it so the server has the token before the trigger.
    await pumpUntil(tester, PushNotifications.onSignedIn());
    final token = await pumpUntil(
      tester,
      FirebaseMessaging.instance.getToken(),
    );
    expect(token, isNotNull, reason: 'Firebase did not issue a push token');

    final received = FirebaseMessaging.onMessage
        .firstWhere((message) => message.notification?.title == confirmation)
        .timeout(const Duration(seconds: 90));

    // Rejoin the free demo event: the server queues the confirmation push.
    final dio = DioSingleton.instance.dio;
    final event = (await dio.get('/v1/events/$slug')).data['data'] as Map;
    final ticketId = (event['tickets'] as List).first['id'];
    try {
      await dio.post('/v1/events/$slug/leave');
    } catch (_) {
      // Not joined yet.
    }
    await dio.post('/v1/events/$slug/join', data: {'ticket_id': ticketId});

    final message = await pumpUntil(tester, received);
    expect(message.notification?.body, contains('Local Android 5K'));
    expect(message.data['event_slug'], slug);

    // Android shows the foreground banner, and the list has the entry.
    await waitFor(tester, find.text(confirmation));
    expect(PushNotifications.unreadCount.value, greaterThan(0));
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()),
    );
    await waitFor(tester, find.text('Today'));
    await waitFor(
      tester,
      find.descendant(
        of: find.byType(NotificationsScreen),
        matching: find.text(confirmation),
      ),
    );

    // Let the 4-second in-app banner finish so no animation outlives the test.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  });
}
