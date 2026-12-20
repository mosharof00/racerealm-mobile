import 'package:aarongonzales01/features/user/profile/presentation/rank_wise_event_leaderboard_participant_screen.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uuid/uuid.dart';

import 'race_timer_test.dart' show tapText, waitFor;

const title = 'Local Android 5K';
const slug = 'local-android-5k';
const race = '/v1/events/$slug/race';

Future<void> login(WidgetTester tester) async {
  const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
  expect(password, isNotEmpty);
  final home = find.text('Race Timer');
  for (var step = 0; step < 4; step++) {
    final ready = await waitFor(
      tester,
      find
          .byWidgetPredicate(
            (widget) =>
                widget is Text &&
                {
                  'Skip',
                  'Get started',
                  'Welcome Back to RaceRealm',
                  'Race Timer',
                }.contains(widget.data),
          )
          .hitTestable(),
    );
    final label = tester.widget<Text>(ready).data!;
    if (label == 'Skip' || label == 'Get started') {
      await tapText(tester, label);
    } else {
      break;
    }
  }
  if (home.evaluate().isEmpty) {
    await waitFor(tester, find.byType(EditableText));
    await tester.enterText(
      find.byType(EditableText).at(0),
      'organizer@racerealm.test',
    );
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 300));
    await tapText(tester, 'Login');
  }
  await waitFor(tester, home);
}

Finder input(String label) => find
    .byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    )
    .hitTestable();

Future<void> submitReason(WidgetTester tester, String reason) async {
  await tester.enterText(await waitFor(tester, input('Reason')), reason);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tapText(tester, 'Save');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Organizers review, retry, and publish race results', (
    tester,
  ) async {
    application.main();
    await login(tester);
    final dio = DioSingleton.instance.dio;
    final roster =
        (await dio.get('$race/participants')).data['data']['participants']
            as List;
    expect(roster.length, greaterThanOrEqualTo(7));
    final ids = {
      for (final row in roster) row['bib_number'] as String: row['id'] as int,
    };
    final plan =
        (await dio.post(
              '$race/timing-plan',
              data: {
                'device_id': const Uuid().v4(),
                'device_count': 1,
                'attendee_ids': ids.values.toList(),
              },
            )).data['data']
            as Map;
    final timing = {
      'run_key': plan['run_key'],
      'device_id': plan['lead_device_id'],
    };
    await dio.post(
      '$race/timing-start',
      data: {...timing, 'started_at_ms': plan['server_time_ms']},
    );
    await dio.post(
      '$race/finish-captures',
      data: {
        ...timing,
        'captures': [
          {
            'operation_id': const Uuid().v4(),
            'elapsed_ms': 10001,
            'attendee_id': ids['101'],
          },
          {
            'operation_id': const Uuid().v4(),
            'elapsed_ms': 9999,
            'attendee_id': ids['101'],
          },
          {'operation_id': const Uuid().v4(), 'elapsed_ms': 9999},
          {
            'operation_id': const Uuid().v4(),
            'elapsed_ms': 10201,
            'attendee_id': ids['103'],
          },
        ],
      },
    );
    await dio.post('$race/stop', data: timing);

    final home = tester.element(find.text('Race Timer').first);
    Navigator.of(home, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => const RankWiseEventLeaderboardParticipantScreen(
          title: title,
          eventSlug: slug,
        ),
      ),
    );
    await waitFor(tester, find.text('Results have not been published yet.'));
    Navigator.of(
      tester.element(find.text('Results have not been published yet.')),
    ).pop();
    await tester.pump(const Duration(milliseconds: 500));

    await tapText(tester, 'Race Timer');
    final dropdown = find.byWidgetPredicate(
      (widget) => widget is DropdownButton,
    );
    await tester.tap(await waitFor(tester, dropdown));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.tap(await waitFor(tester, find.text(title).hitTestable()));
    await tester.pump(const Duration(milliseconds: 400));
    await tapText(tester, 'Next');
    await tapText(tester, 'Review results');

    await waitFor(tester, find.text('Draft results'));
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Publish results'),
          )
          .onPressed,
      isNull,
    );
    await tapText(tester, 'Finish review (2)');
    var lostReply = false;
    final loss = InterceptorsWrapper(
      onResponse: (response, handler) {
        if (!lostReply &&
            response.requestOptions.path == '$race/results/actions') {
          lostReply = true;
          handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              type: DioExceptionType.connectionError,
            ),
          );
        } else {
          handler.next(response);
        }
      },
    );
    dio.interceptors.add(loss);
    addTearDown(() => dio.interceptors.remove(loss));
    await tapText(tester, 'Use this time');
    await submitReason(tester, 'Verified backup timing.');
    await tapText(tester, 'Retry save');
    await waitFor(tester, find.text('Finish review (1)'));

    await tapText(tester, 'Assign');
    await tester.enterText(
      await waitFor(tester, input('Find bib or runner')),
      '102',
    );
    await tester.tap(
      await waitFor(tester, find.textContaining('102 ·').hitTestable()),
    );
    await submitReason(tester, 'Matched bib to finish sheet.');
    await waitFor(tester, find.text('Finish review (0)'));
    await tapText(tester, 'Standings');
    await waitFor(tester, find.text('#3'));

    final last = ids.containsKey('225') ? '225' : '107';
    await tester.enterText(
      await waitFor(tester, input('Find bib or runner')),
      last,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    final edit = await waitFor(
      tester,
      find
          .byWidgetPredicate(
            (widget) =>
                widget is IconButton &&
                widget.tooltip?.startsWith('Correct $last') == true,
          )
          .hitTestable(),
    );
    await tester.tap(edit);
    await tester.tap(
      await waitFor(tester, find.byType(DropdownButton<String>).hitTestable()),
    );
    await tapText(tester, 'Did not start');
    await submitReason(tester, 'Verified start sheet.');
    await waitFor(tester, find.text('Did not start'));
    await tapText(tester, 'History');
    await waitFor(tester, find.text('Used duplicate time'));
    expect(find.text('Used duplicate time'), findsOneWidget);

    await tapText(tester, 'Publish results');
    await tapText(tester, 'Publish');
    await waitFor(tester, find.text('Published'));
    final review = (await dio.get('$race/results')).data['data'] as Map;
    expect((review['standings'] as List).length, roster.length);
    expect(review['revision'], 4);
    expect((review['history'] as List).length, 4);
    final official =
        (await dio.get('/v1/events/$slug/leaderboard?search=102')).data['data']
            as Map;
    expect(official['leaderboard'].single['recorded_time_ms'], 9999);
    expect(official['leaderboard'].single['rank'], 1);

    final context = tester.element(find.text('Published'));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RankWiseEventLeaderboardParticipantScreen(
          title: title,
          eventSlug: slug,
        ),
      ),
    );
    await waitFor(tester, find.text('00:00:09.999'));
    expect(find.text('00:00:09.999'), findsWidgets);
  });
}
