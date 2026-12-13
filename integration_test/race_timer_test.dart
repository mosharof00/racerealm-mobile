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
        if (lostStart || lostFinish) {
          if (lostStart) loseStartReply = false;
          if (lostFinish) loseFinishReply = false;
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

      if (phase == 'save') return;

      Navigator.of(tester.element(find.text('Race Control').first)).pop();
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tapText(tester, 'Race Timer');
    await tapText(tester, 'Resume $eventTitle');
    await waitFor(tester, find.text('Pending sync: 2'));
    expect(bib('101', RacerStatus.finished), findsOneWidget);
    expect(bib('102', RacerStatus.finished), findsOneWidget);

    await tapText(tester, 'End race');
    await tester.tap(find.widgetWithText(FilledButton, 'End race'));
    await waitFor(
      tester,
      find.text('Sync all saved finishes before ending the race.'),
    );

    offline = false;
    await tapText(tester, 'Sync now');
    for (var attempt = 0; loseFinishReply && attempt < 60; attempt++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(lostReplies, resume ? 1 : 2);
    await waitFor(tester, find.text('Pending sync: 0'));

    final owner = currentTimingOwner()!;
    final session = (await TimingJournal.instance.recoverableSessions(
      owner,
    )).single;
    final saved = await TimingJournal.instance.captures(session.runKey);
    expect(saved.length, 2);
    expect(saved.first.originalAttendeeId, isNotNull);
    expect(saved.last.originalAttendeeId, isNull);
    expect(saved.last.assignmentSynced, isTrue);
    expect(saved.last.elapsedMs, greaterThanOrEqualTo(saved.first.elapsedMs));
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
    await waitFor(tester, find.text('Race ended'));
    final stopped = await dio.get<Map<String, dynamic>>(path);
    expect(stopped.data!['data']['session_status'], 'completed');
    expect(await TimingJournal.instance.recoverableSessions(owner), isEmpty);
  });
}
