// Organizer event form against a local API seeded with LocalRaceDemoSeeder
// (see README). Set the emulator's position first, e.g.
// `adb emu geo fix -119.2921 36.3302`, and grant location permission.
// Creates an event with a GPS pin, a 10K distance and an access code, checks
// the server stored exactly that, saves it unchanged from the edit screen,
// checks nothing was overwritten, then deletes it.
import 'package:aarongonzales01/constants/app_constants.dart';
import 'package:aarongonzales01/features/organizer/events/model/event_details_model.dart';
import 'package:aarongonzales01/features/organizer/events/presentation/create_event_screen.dart';
import 'package:aarongonzales01/features/organizer/events/presentation/update_event_screen.dart';
import 'package:aarongonzales01/features/organizer/events/widgets/event_place_fields.dart';
import 'package:aarongonzales01/features/user/user_navigation_menu.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show pumpUntil;
import 'race_timer_test.dart' show tapText, waitFor;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('An organizer creates and edits an event with real details', (
    tester,
  ) async {
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    final api = Dio(
      BaseOptions(
        baseUrl: url,
        headers: {'Accept': 'application/json'},
        validateStatus: (_) => true,
      ),
    );
    final title = 'Harbor 10K ${DateTime.now().millisecondsSinceEpoch}';

    application.main();

    Future<void> settle([int ticks = 10]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    // Sign in as the organizer, signing out whoever an earlier test left.
    final organizerHome = find.text('Race Timer');
    final loginScreen = find.text('Welcome Back to RaceRealm');
    for (var step = 0; step < 4 && organizerHome.evaluate().isEmpty; step++) {
      final shown = await waitFor(
        tester,
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is UserNavigationMenu ||
                  (widget is Text &&
                      {
                        'Skip',
                        'Get started',
                        'Welcome Back to RaceRealm',
                        'Race Timer',
                      }.contains(widget.data)),
            )
            .hitTestable(),
      );
      final shownWidget = tester.widget(shown);
      final label = shownWidget is Text ? shownWidget.data : null;
      if (label == 'Race Timer' || label == 'Welcome Back to RaceRealm') break;
      if (shownWidget is UserNavigationMenu) {
        await appData.write(kKeyIsLoggedIn, false);
        application.main();
        await settle();
        continue;
      }
      await tapText(tester, label!);
    }
    if (organizerHome.evaluate().isEmpty) {
      await waitFor(tester, loginScreen);
      await tester.enterText(
        find.byType(EditableText).at(0),
        'organizer@racerealm.test',
      );
      await tester.enterText(find.byType(EditableText).at(1), password);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump(const Duration(milliseconds: 300));
      await tapText(tester, 'Login');
    }
    await waitFor(tester, organizerHome);

    final login = await pumpUntil(
      tester,
      api.post(
        '/auth/login',
        data: {'email': 'organizer@racerealm.test', 'password': password},
        options: Options(headers: {'X-Device-Id': 'event-form-check'}),
      ),
    );
    expect(login.statusCode, 200);
    final asOrganizer = Options(
      headers: {
        'X-Device-Id': 'event-form-check',
        'Authorization': 'Bearer ${login.data['data']['access_token']}',
      },
    );

    Future<Map<String, dynamic>> stored() async {
      final list = await pumpUntil(
        tester,
        api.get('/v1/events?per_page=50', options: asOrganizer),
      );
      final rows =
          list.data['data']['events'] as List? ??
          list.data['data']['data'] as List;
      final row = rows.firstWhere((event) => event['title'] == title);
      final detail = await pumpUntil(
        tester,
        api.get('/v1/events/${row['slug']}', options: asOrganizer),
      );
      return Map<String, dynamic>.from(detail.data as Map);
    }

    Finder field(String hint) =>
        find.ancestor(of: find.text(hint), matching: find.byType(TextField));

    // Basic info: title and place are required before moving on.
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const CreateEventScreen()),
    );
    await waitFor(tester, find.text('Basic Info'));
    await tapText(tester, 'Next ticketing');
    await settle(3);
    expect(find.text('Basic Info'), findsOneWidget);

    await tester.enterText(field('Enter event title'), title);
    await tester.enterText(field('Venue, city'), 'Visalia, CA');
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(3);
    await tester.ensureVisible(find.text('10K'));
    await settle(2);
    await tester.tap(find.text('10K'));
    await settle(2);
    expect(
      find.descendant(
        of: find.byType(EventDistanceField),
        matching: find.text('10'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Use my location'));
    await tapText(tester, 'Use my location');
    await waitFor(tester, find.textContaining('Pinned at 36.33'));

    // Tickets: an access code needs a real code.
    await tapText(tester, 'Next ticketing');
    await waitFor(tester, find.text('Event Tickets'));
    await tester.tap(find.byType(Switch).at(0)); // Free
    await settle(2);
    await tester.tap(find.byType(Switch).at(2)); // Access code
    await settle(2);
    await tapText(tester, 'Next attendee');
    await settle(3);
    expect(find.text('Event Tickets'), findsOneWidget);
    await tester.enterText(field('Code runners enter to join'), 'HARBOR10');
    await tester.enterText(field('General Entry'), 'Entry');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(3);

    // A second, paid ticket.
    await tester.ensureVisible(find.text('Add ticket'));
    await settle(2);
    await tapText(tester, 'Add ticket');
    await settle(3);
    await tester.ensureVisible(field('e.g. Early bird'));
    await tester.enterText(field('e.g. Early bird'), 'VIP');
    await tester.ensureVisible(field('25'));
    await tester.enterText(field('25'), '40');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(3);

    await tapText(tester, 'Next attendee');
    await settle(3);
    await tapText(tester, 'Next');
    await waitFor(tester, find.text('Date & Time'));

    // Date & time: both are needed before moving on.
    await tapText(tester, 'Next');
    await settle(3);
    expect(find.text('Date & Time'), findsOneWidget);
    Future<void> pickWithOk(String hint) async {
      await tester.tap(find.text(hint));
      await settle(5);
      await tester.tap(find.text('OK').last);
      await settle(5);
    }

    await pickWithOk('DD/MM/YYYY');
    await pickWithOk('Start time');
    await pickWithOk('End time');
    for (final next in ['Next', 'Next']) {
      await tapText(tester, next);
      await settle(3);
    }
    await waitFor(tester, find.text('Optional Settings'));
    await tapText(tester, 'Submit');
    await waitFor(tester, organizerHome);
    await settle();

    var event = await stored();
    var data = event['data'] as Map;
    expect(double.parse('${data['latitude']}'), closeTo(36.3302, 0.001));
    expect(double.parse('${data['longitude']}'), closeTo(-119.2921, 0.001));
    expect(double.parse('${data['distance_meters']}'), 10000);
    expect(data['location_name'], 'Visalia, CA');
    expect(data['tickets'][0]['access_code_enabled'], isTrue);
    expect(data['tickets'][0]['access_code'], 'HARBOR10');
    expect(data['tickets'], hasLength(2));
    expect(data['tickets'][1]['name'], 'VIP');
    expect(double.parse('${data['tickets'][1]['price']}'), 40);
    expect(data['tickets'][1]['is_free'], isFalse);
    final ticketIds = [for (final t in data['tickets'] as List) t['id']];
    final slug = data['slug'] as String;

    // Save it unchanged from the edit screen: nothing may be overwritten.
    final model = EventDetailsModel.fromJson(event);
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        settings: RouteSettings(arguments: model.data),
        builder: (_) => const UpdateEventScreen(),
      ),
    );
    await waitFor(tester, find.textContaining('Pinned at 36.33'));
    expect(
      find.descendant(
        of: find.byType(EventDistanceField),
        matching: find.text('10'),
      ),
      findsOneWidget,
    );
    for (final next in [
      'Next ticketing',
      'Next attendee',
      'Next',
      'Next',
      'Next',
    ]) {
      await tapText(tester, next);
      await settle(3);
    }
    await waitFor(tester, find.text('Optional Settings'));
    await tapText(tester, 'Update Event');
    await waitFor(tester, organizerHome);
    await settle();

    event = await stored();
    data = event['data'] as Map;
    expect(double.parse('${data['latitude']}'), closeTo(36.3302, 0.001));
    expect(double.parse('${data['distance_meters']}'), 10000);
    expect(data['tickets'][0]['access_code'], 'HARBOR10');
    expect([for (final t in data['tickets'] as List) t['id']], ticketIds);

    // A participant needs the code to join.
    final runnerLogin = await pumpUntil(
      tester,
      api.post(
        '/auth/login',
        data: {'email': 'runner103@racerealm.test', 'password': password},
        options: Options(headers: {'X-Device-Id': 'event-form-runner'}),
      ),
    );
    final asRunner = Options(
      headers: {
        'X-Device-Id': 'event-form-runner',
        'Authorization': 'Bearer ${runnerLogin.data['data']['access_token']}',
      },
    );
    final withoutCode = await pumpUntil(
      tester,
      api.post('/v1/events/$slug/join', options: asRunner),
    );
    expect(withoutCode.statusCode, 400);
    final withCode = await pumpUntil(
      tester,
      api.post(
        '/v1/events/$slug/join',
        data: {
          'access_code': 'HARBOR10',
          'attendee_data': {
            'first_name': 'Runner103',
            'email': 'runner103@racerealm.test',
            'phone_number': '5595550103',
            'age': '34',
          },
        },
        options: asRunner,
      ),
    );
    expect(withCode.statusCode, 200, reason: '${withCode.data}');

    // Clean up: the runner leaves (a free ticket), then the event goes.
    final left = await pumpUntil(
      tester,
      api.post('/v1/events/$slug/leave', options: asRunner),
    );
    expect(left.statusCode, 200, reason: '${left.data}');
    final deleted = await pumpUntil(
      tester,
      api.delete('/v1/events/$slug', options: asOrganizer),
    );
    expect(deleted.statusCode, 200, reason: '${deleted.data}');
    await appData.write(kKeyIsLoggedIn, false);
    await tester.pump(const Duration(seconds: 3));
  });
}
