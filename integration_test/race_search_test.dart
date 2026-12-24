// Participant race search against a local API seeded with
// LocalRaceDemoSeeder (see README): search by name, filter by type and
// activity, then open a race.
import 'package:aarongonzales01/features/user/home/presentation/search_races_screen.dart';
import 'package:aarongonzales01/features/user/home/presentation/slider_event_details_screen.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant;
import 'race_timer_test.dart' show tapText, waitFor;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant searches, filters and opens a race', (
    tester,
  ) async {
    application.main();
    await loginAsParticipant(tester);
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SearchRacesScreen()),
    );

    Future<void> settle([int ticks = 10]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> gone(Finder target) async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (target.evaluate().isEmpty) return;
      }
      fail('$target is still shown');
    }

    // Upcoming races show before any search.
    await waitFor(tester, find.text('Upcoming races'));
    await settle();
    await tester.scrollUntilVisible(
      find.text('Local Android 5K'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    // A search narrows the list, whatever the letter case.
    await tester.enterText(find.byType(TextField), 'ANDROID');
    await waitFor(tester, find.text('Results'));
    await waitFor(tester, find.text('Local Android 5K'));
    await gone(find.text('Local iOS 5K'));

    // Virtual races: the demo races are physical, so none match.
    await tapText(tester, 'Virtual Races');
    await waitFor(
      tester,
      find.text('No races match. Try another word or clear the filters.'),
    );
    await tapText(tester, 'Physical Races');
    await waitFor(tester, find.text('Local Android 5K'));

    // Clearing the search and opening the race.
    await tester.enterText(find.byType(TextField), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(10);
    await tester.scrollUntilVisible(
      find.text('Local iOS 5K'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.text('Local Android 5K'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(3);
    await tester.tap(find.text('Local Android 5K'));
    await settle();
    await waitFor(tester, find.byType(SliderEventDetailsScreen));
    await waitFor(tester, find.text('Already Joined'));
    await tester.pump(const Duration(seconds: 3));
  });
}
