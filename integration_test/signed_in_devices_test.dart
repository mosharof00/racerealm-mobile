// Signed-in devices against a local API seeded with LocalRaceDemoSeeder.
import 'package:aarongonzales01/features/auth/login/presentation/login_screen.dart';
import 'package:aarongonzales01/features/devices/signed_in_devices_screen.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant, pumpUntil;
import 'race_timer_test.dart' show tapText, waitFor;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant sees and signs out their devices', (tester) async {
    application.main();
    await loginAsParticipant(tester);

    // A second phone signs in to the same account.
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    final other = Dio(
      BaseOptions(
        baseUrl: url,
        headers: {
          'Accept': 'application/json',
          'X-Device-Id': 'second-phone-test',
          'X-Device-Name': 'Second Test Phone (Android 15)',
        },
        validateStatus: (_) => true,
      ),
    );
    final login = await pumpUntil(
      tester,
      other.post(
        '/auth/login',
        data: {'email': 'participant@racerealm.test', 'password': password},
      ),
    );
    expect(login.statusCode, 200);
    final otherToken = login.data['data']['access_token'] as String;
    final asOther = Options(headers: {'Authorization': 'Bearer $otherToken'});
    expect(
      (await pumpUntil(
        tester,
        other.get('/user/devices', options: asOther),
      )).statusCode,
      200,
    );

    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SignedInDevicesScreen()),
    );
    await waitFor(tester, find.text('This device'));
    // The emulator reports its real model and Android version.
    expect(find.textContaining('(Android '), findsWidgets);
    await waitFor(tester, find.text('Second Test Phone (Android 15)'));

    // Tap "Sign out" in that phone's own row.
    final row = find
        .ancestor(
          of: find.text('Second Test Phone (Android 15)'),
          matching: find.byType(Row),
        )
        .first;
    await tester.tap(find.descendant(of: row, matching: find.text('Sign out')));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Second Test Phone (Android 15)').evaluate().isEmpty) break;
    }
    expect(find.text('Second Test Phone (Android 15)'), findsNothing);

    // Its token stops working at once, not when it expires.
    final refused = await pumpUntil(
      tester,
      other.get('/user/devices', options: asOther),
    );
    expect(refused.statusCode, 401);

    await tapText(tester, 'Sign out of all devices');
    await tapText(tester, 'Sign out all');
    await waitFor(tester, find.byType(LoginScreen));
  });
}
