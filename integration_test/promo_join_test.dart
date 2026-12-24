// A participant joins a paid race with a promo code, against a local API
// seeded with LocalRaceDemoSeeder (see README). The seeded "Local Winter
// Half" costs $30; LOCAL10 takes 10% off and RUNFREE makes it free, so the
// join completes without Stripe keys. Reseed to run it again.
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant;
import 'race_timer_test.dart' show tapText, waitFor;

const slug = 'local-winter-half';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant joins a paid race for free with a promo code', (
    tester,
  ) async {
    application.main();
    await loginAsParticipant(tester);

    final before = await getHttp(Endpoints.eventDetail(slug));
    expect(
      before.data['data']['is_joined'],
      isFalse,
      reason: 'Reseed the demo data to reopen the Local Winter Half.',
    );

    Future<void> settle([int ticks = 5]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> tryCode(String code) async {
      final field = await waitFor(
        tester,
        find.byKey(const Key('promo-code-field')),
      );
      await tester.tap(field);
      await settle(2);
      await tester.enterText(field, code);
      await tester.pump();
      await tester.tap(find.byKey(const Key('promo-apply')));
      await settle(3);
    }

    NavigationService.navigateTo(
      Routes.sliderEventDetailsScreen,
      arguments: slug,
    );
    final join = await waitFor(tester, find.text('Join Event'));
    await settle(4);
    await tester.tap(join);
    await waitFor(tester, find.text('Have a promo code?'));

    await tryCode('NOTACODE');
    await waitFor(tester, find.text('Invalid promo code.'));

    await tryCode('local10');
    await waitFor(tester, find.text('LOCAL10: −\$3.00 · You pay \$27.00'));

    await tryCode('RUNFREE');
    await waitFor(tester, find.text('RUNFREE: −\$30.00 · Free with this code'));

    FocusManager.instance.primaryFocus?.unfocus();
    await settle(8);
    await tapText(tester, 'Continue with RUNFREE');

    for (var i = 0; i < 40; i++) {
      await settle(2);
      final after = await getHttp(Endpoints.eventDetail(slug));
      if (after.data['data']['is_joined'] == true) return;
    }
    fail('The participant was not registered.');
  });
}
