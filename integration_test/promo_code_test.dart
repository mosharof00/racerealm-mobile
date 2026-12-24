// Promo codes against a local API seeded with LocalRaceDemoSeeder (see
// README). The organizer creates a code for one of their own events, sees it
// in the list, turns it off and deletes it, so the test can run again.
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'race_results_test.dart' show login;
import 'race_timer_test.dart' show tapText, waitFor;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('An organizer creates a code for their event and turns it off', (
    tester,
  ) async {
    application.main();
    await login(tester);
    final code = 'E2E${DateTime.now().millisecondsSinceEpoch % 100000}';

    Future<void> settle([int ticks = 5]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> type(Key key, String text) async {
      final field = await waitFor(tester, find.byKey(key));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await settle(2);
      await tester.enterText(field, text);
      await tester.pump();
    }

    NavigationService.navigateTo(Routes.createPromoCodeScreen);
    await waitFor(tester, find.text('Create Promo Code'));
    // The organizer's own upcoming events load; the ended Fall 10K does not.
    await waitFor(tester, find.byKey(const Key('promo-event-dropdown')));
    expect(find.text('Local Fall 10K'), findsNothing);

    await type(const Key('promo-name'), 'Winter launch');
    await type(const Key('promo-code'), code);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(8);

    await tester.ensureVisible(find.text('Multiple Events'));
    await tapText(tester, 'Multiple Events');
    await settle();
    final winter = find.byKey(const Key('promo-event-local-winter-half'));
    await tester.ensureVisible(await waitFor(tester, winter));
    if (tester.widget<Checkbox>(winter).value != true) {
      await tester.tap(winter);
      await settle();
    }

    final submit = find.byKey(const Key('promo-submit'));
    await tester.ensureVisible(submit);
    await settle(4);
    await tester.tap(submit);
    await waitFor(tester, find.text(code));

    // The server holds the code, for the organizer's own events only.
    final created = await getHttp('/v1/promo-codes?per_page=50');
    final promo = (created.data['data']['promo_codes'] as List)
        .cast<Map>()
        .firstWhere((p) => p['code'] == code);
    final slugs = [for (final e in promo['events'] as List) e['slug']];
    expect(slugs, contains('local-winter-half'));
    expect(promo['status'], 'active');

    // Turn it off from the details screen.
    final slug = promo['slug'] as String;
    NavigationService.navigateTo(
      Routes.promoCodeDetailsScreen,
      arguments: <String, String>{
        'slug': slug,
        'code': code,
        'status': 'active',
      },
    );
    final toggle = await waitFor(
      tester,
      find.byKey(const Key('promo-inactive-switch')),
    );
    await tester.ensureVisible(toggle);
    await settle(4);
    await tester.tap(toggle);
    await settle(10);
    final details = await getHttp('/v1/promo-codes/$slug');
    expect(details.data['data']['status'], 'inactive');

    await deleteHttp('/v1/promo-codes/$slug');
  });
}
