// Daily step goal and target weight, against a local API seeded with
// LocalRaceDemoSeeder (see README). The participant changes both in
// Settings → App Settings and the test checks the server saved them.
import 'package:aarongonzales01/features/user/profile/presentation/setting_screen.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant;
import 'race_timer_test.dart' show tapText, waitFor;

Future<Map> currentUser() async {
  final response = await getHttp(Endpoints.getUserInfo());
  return response.data['data']['user'] as Map;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant saves a step goal and a target weight', (
    tester,
  ) async {
    application.main();
    await loginAsParticipant(tester);
    final before = await currentUser();

    Future<void> settle([int ticks = 5]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> pickAndSave(String row) async {
      await tester.ensureVisible(find.text(row));
      await tapText(tester, row);
      final wheel = await waitFor(tester, find.byType(ListWheelScrollView));
      await tester.drag(wheel, const Offset(0, -150));
      await settle(8);
      await tester.tap(find.byKey(const Key('goal-ok')));
      await settle(10);
    }

    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SettingScreen()),
    );
    await waitFor(tester, find.text('App Settings'));
    await tapText(tester, 'App Settings');
    await settle(4);

    await pickAndSave('Daily Step Goal');
    await pickAndSave('Target Weight');

    Map after = await currentUser();
    for (var i = 0; i < 20; i++) {
      if (after['daily_step_goal'] != before['daily_step_goal'] &&
          after['target_weight'] != null &&
          after['target_weight'] != before['target_weight']) {
        break;
      }
      await settle(3);
      after = await currentUser();
    }

    expect(after['daily_step_goal'], isNot(before['daily_step_goal']));
    expect(after['daily_step_goal'], greaterThan(6000));
    expect(after['target_weight'], greaterThan(160));
    // The settings list shows the saved values.
    await waitFor(tester, find.text('${after['daily_step_goal']}'));
    await waitFor(
      tester,
      find.text('${(after['target_weight'] as num).round()} lbs'),
    );
  });
}
