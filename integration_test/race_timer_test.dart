import 'package:aarongonzales01/features/organizer/race timer/widgets/racer_grid_card.dart';
import 'package:aarongonzales01/features/organizer/race timer/offline/timing_journal.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<Finder> waitFor(WidgetTester tester, Finder target) async {
  for (var attempt = 0; attempt < 80; attempt++) {
    await tester.pump(const Duration(milliseconds: 200));
    if (target.evaluate().isNotEmpty) return target.first;
  }
  final labels = tester
      .widgetList<Text>(find.byType(Text))
      .map((item) => item.data)
      .whereType<String>()
      .take(35)
      .join(' · ');
  fail('Timed out waiting for $target. Visible labels: $labels');
}

Future<void> tapText(WidgetTester tester, String label) async {
  final target = await waitFor(tester, find.text(label));
  await tester.ensureVisible(target);
  await tester.tap(await waitFor(tester, find.text(label).hitTestable()));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> tapBibDigits(WidgetTester tester, String bib) async {
  for (final digit in bib.split('')) {
    final finder = find.byKey(ValueKey('timing-digit-$digit'));
    final button = await waitFor(tester, finder);
    await tester.ensureVisible(button);
    await tester.tap(await waitFor(tester, finder.hitTestable()));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Organizer can resume and sync offline bib and No Bib finishes', (
    tester,
  ) async {
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    const phase = String.fromEnvironment('RACE_REALM_TIMING_PHASE');
    const resume = phase == 'resume';
    expect(
      password,
      isNotEmpty,
      reason: 'Set the local demo fixture password.',
    );
    final eventTitle = defaultTargetPlatform == TargetPlatform.iOS
        ? 'Local iOS 5K'
        : 'Local Android 5K';
    application.main();
    final firstScreen = find.text('Welcome Back to RaceRealm').hitTestable();
    final home = find.text('Race Timer');
    for (
      var step = 0;
      step < 3 && firstScreen.evaluate().isEmpty && home.evaluate().isEmpty;
      step++
    ) {
      await waitFor(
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
      if (firstScreen.evaluate().isNotEmpty || home.evaluate().isNotEmpty) {
        break;
      }
      if (find.text('Get started').hitTestable().evaluate().isNotEmpty) {
        await tapText(tester, 'Get started');
      } else {
        await tapText(tester, 'Skip');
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
    await waitFor(tester, find.text('Race Timer'));
    final dio = DioSingleton.instance.dio;
    var offline = resume;
    var loseStartReply = true;
    var loseFinishReply = true;
    var loseStopReply = true;
    var lostReplies = 0;
    final network = InterceptorsWrapper(
      onRequest: (request, handler) {
        if (offline) {
          handler.reject(
            DioException(
              requestOptions: request,
              type: DioExceptionType.connectionError,
            ),
          );
        } else {
          handler.next(request);
        }
      },
      onResponse: (response, handler) {
        final path = response.requestOptions.path;
        final lostStart = loseStartReply && path.endsWith('/race/start');
        final lostFinish =
            loseFinishReply && path.endsWith('/race/finish-captures');
        final lostStop = loseStopReply && path.endsWith('/race/stop');
        if (lostStart || lostFinish || lostStop) {
          if (lostStart) loseStartReply = false;
          if (lostFinish) loseFinishReply = false;
          if (lostStop) {
            loseStopReply = false;
            offline = true;
          }
          lostReplies++;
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
    dio.interceptors.add(network);
    addTearDown(() => dio.interceptors.remove(network));

    Finder bib(String number, RacerStatus status) => find.byWidgetPredicate(
      (widget) =>
          widget is RacerGridCard &&
          widget.bib == number &&
          widget.status == status,
    );
    if (!resume) {
      await tapText(tester, 'Race Timer');
      final dropdown = find.byWidgetPredicate(
        (widget) => widget is DropdownButton,
      );
      await tester.tap(await waitFor(tester, dropdown));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(
        (await waitFor(tester, find.text(eventTitle).hitTestable())),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tapText(tester, 'Next');
      await waitFor(tester, find.text('101').hitTestable());
      final allRacers = await waitFor(tester, find.byType(Checkbox));
      await tester.tap(allRacers);
      await tester.pump(const Duration(milliseconds: 400));
      await tapText(tester, 'Start race');
      for (var attempt = 0; loseStartReply && attempt < 60; attempt++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(lostReplies, 1);
      await tapText(tester, 'Start race');
      await waitFor(tester, find.text('Race Control'));
      await waitFor(tester, find.text('Pending sync: 0'));

      offline = true;
      final runner = await waitFor(tester, bib('101', RacerStatus.notRecorded));
      await tester.ensureVisible(runner);
      await tester.tap(runner);
      await tester.tap(runner);
      await waitFor(tester, bib('101', RacerStatus.finished));
      await waitFor(tester, find.text('Pending sync: 1'));

      await tapText(tester, 'No Bib');
      await waitFor(tester, find.text('Pending sync: 2'));
      await tapText(tester, 'Assign');
      final number = await waitFor(tester, find.textContaining('102 ·'));
      await tester.ensureVisible(number);
      await tester.tap(number);
      await waitFor(tester, bib('102', RacerStatus.finished));

      await tapText(tester, 'Keypad');
      await tapBibDigits(tester, '103');
      await tapText(tester, 'Enter');
      await waitFor(tester, find.text('Queued bibs (1)'));
      await tapBibDigits(tester, '104');
      await tapText(tester, 'Enter');
      await waitFor(tester, find.text('Queued bibs (2)'));
      expect(find.text('Pending sync: 2'), findsOneWidget);
      if (phase == 'save') return;

      Navigator.of(tester.element(find.text('Race Control').first)).pop();
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tapText(tester, 'Race Timer');
    await tapText(tester, 'Resume $eventTitle');
    await waitFor(tester, find.text('Pending sync: 2'));
    expect(bib('101', RacerStatus.finished), findsOneWidget);
    expect(bib('102', RacerStatus.finished), findsOneWidget);

    final owner = currentTimingOwner()!;
    final session = (await TimingJournal.instance.recoverableSessions(
      owner,
    )).single;
    final ids = {for (final runner in session.runners) runner.bib: runner.id};
    expect(await TimingJournal.instance.queuedRunners(session.runKey), [
      ids['103'],
      ids['104'],
    ]);

    await tapText(tester, 'End race');
    await tester.tap(find.widgetWithText(FilledButton, 'End race'));
    await waitFor(
      tester,
      find.text('Sync all saved finishes before ending the race.'),
    );

    await tapText(tester, 'Keypad');
    await tapBibDigits(tester, '999');
    await tapText(tester, 'Enter');
    await waitFor(tester, find.text('This bib is not on the start list.'));
    await tapText(tester, 'Clear');
    await tapBibDigits(tester, '103');
    await tapText(tester, 'Enter');
    await waitFor(tester, find.text('This runner is already queued.'));
    await tapText(tester, 'Clear');

    await tapText(tester, 'Record same time');
    await waitFor(tester, find.text('Pending sync: 4'));
    await tapBibDigits(tester, '105');
    await tapText(tester, 'Enter');
    await waitFor(tester, find.text('Queued bibs (1)'));
    await tapBibDigits(tester, '106');
    await tapText(tester, 'Enter');
    await waitFor(tester, find.text('Queued bibs (2)'));
    await tapText(tester, 'Record next finish');
    await waitFor(tester, find.text('Queued bibs (1)'));
    await tapText(tester, 'Record next finish');
    await waitFor(tester, find.text('Pending sync: 6'));
    await tapBibDigits(tester, '107');
    await tapText(tester, 'Record bib finish');
    await waitFor(tester, find.text('Pending sync: 7'));

    offline = false;
    for (var attempt = 0; loseFinishReply && attempt < 60; attempt++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(lostReplies, resume ? 1 : 2);
    await waitFor(tester, find.text('Pending sync: 0'));

    final saved = await TimingJournal.instance.captures(session.runKey);
    expect(saved.length, 7);
    expect(saved[0].originalAttendeeId, ids['101']);
    expect(saved[1].attendeeId, ids['102']);
    expect(saved[1].originalAttendeeId, isNull);
    expect(saved[1].assignmentSynced, isTrue);
    expect(saved.map((capture) => capture.attendeeId), [
      for (var bib = 101; bib <= 107; bib++) ids[bib.toString()],
    ]);
    expect(saved[2].elapsedMs, saved[3].elapsedMs);
    expect(saved[4].elapsedMs, lessThan(saved[5].elapsedMs));
    expect(saved[5].elapsedMs, lessThan(saved[6].elapsedMs));
    expect(await TimingJournal.instance.queuedRunners(session.runKey), isEmpty);
    final path = '/v1/events/${session.eventSlug}/race/participants';
    final response = await dio.get<Map<String, dynamic>>(path);
    final data = response.data!['data'] as Map<String, dynamic>;
    expect(data['run_key'], session.runKey);
    expect(data['unassigned_finishes'], isEmpty);
    final participants = (data['participants'] as List)
        .cast<Map<String, dynamic>>();
    for (final capture in saved) {
      final result = participants.singleWhere(
        (runner) => runner['id'] == capture.attendeeId,
      );
      expect(result['race_status'], 'finished');
      expect(result['recorded_time_ms'], capture.elapsedMs);
    }

    await tapText(tester, 'End race');
    await tester.tap(find.widgetWithText(FilledButton, 'End race'));
    const waitingForClose =
        'Timing stopped. Waiting for the server to confirm the race ended.';
    await waitFor(tester, find.text(waitingForClose));
    await waitFor(tester, find.textContaining('Waiting for a connection.'));
    expect(loseStopReply, isFalse);

    final waiting = (await TimingJournal.instance.recoverableSessions(
      owner,
    )).single;
    expect(waiting.stopRequestedAtMs, isNotNull);
    Navigator.of(tester.element(find.text('Race Control').first)).pop();
    await tester.pump(const Duration(milliseconds: 600));
    await tapText(tester, 'Race Timer');
    await tapText(tester, 'Resume $eventTitle');
    await waitFor(tester, find.text(waitingForClose));
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'No Bib'))
          .onPressed,
      isNull,
    );

    offline = false;
    await tapText(tester, 'Sync now');
    await waitFor(tester, find.text('Race ended'));
    final stopped = await dio.get<Map<String, dynamic>>(path);
    expect(stopped.data!['data']['session_status'], 'completed');
    expect(await TimingJournal.instance.recoverableSessions(owner), isEmpty);
  });
}
