// Club detail against a local API seeded with LocalRaceDemoSeeder (see
// README): ask to join Local Run Club, cancel, ask again, get approved by the
// organizer, join and leave the club challenge, post in the club, then leave.
// The run ends where it started, so it can be repeated.
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/social/presentation/social_screen.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant, pumpUntil;
import 'race_timer_test.dart' show tapText, waitFor;

const _club = 'local-run-club';
const _challenge = 'local-50k-month';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant joins a club, its challenge and its feed', (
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

    application.main();

    Future<Options> signIn(String email, String device) async {
      final login = await pumpUntil(
        tester,
        api.post(
          '/auth/login',
          data: {'email': email, 'password': password},
          options: Options(headers: {'X-Device-Id': device}),
        ),
      );
      expect(login.statusCode, 200, reason: '$email could not sign in');
      return Options(
        headers: {
          'X-Device-Id': device,
          'Authorization': 'Bearer ${login.data['data']['access_token']}',
        },
      );
    }

    final asOrganizer = await signIn('organizer@racerealm.test', 'club-owner');
    final asRunner = await signIn('participant@racerealm.test', 'club-runner');

    Future<Map<String, dynamic>> clubState() async {
      final response = await pumpUntil(
        tester,
        api.get('/v1/clubs/browse/$_club', options: asRunner),
      );
      expect(response.statusCode, 200);
      return Map<String, dynamic>.from(response.data['data'] as Map);
    }

    Future<bool> inChallenge() async {
      final response = await pumpUntil(
        tester,
        api.get('/v1/clubs/browse/$_club/challenges', options: asRunner),
      );
      final rows = response.data['data']['challenges'] as List;
      return rows.any(
        (row) => row['slug'] == _challenge && row['is_joined'] == true,
      );
    }

    // Start from "not a member" whatever an earlier run left behind.
    if (await inChallenge()) {
      await pumpUntil(
        tester,
        api.post('/v1/challenges/$_challenge/leave', options: asRunner),
      );
    }
    for (var i = 0; i < 2; i++) {
      final state = await clubState();
      if (state['is_joined'] != true && state['is_pending'] != true) break;
      await pumpUntil(
        tester,
        api.post('/v1/clubs/$_club/join', options: asRunner),
      );
    }

    await loginAsParticipant(tester);
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SocialScreen()),
    );

    Future<void> settle([int ticks = 10]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> tapShown(String label) async {
      final target = find.text(label).hitTestable();
      await tester.ensureVisible(await waitFor(tester, find.text(label)));
      await settle(2);
      await tester.tap(await waitFor(tester, target));
      await settle(3);
    }

    // Open the club from the Club tab.
    await tapText(tester, 'Club');
    await tester.tap(await waitFor(tester, find.text('Local Run Club')));
    await waitFor(tester, find.text('Join club').hitTestable());
    expect(find.text('Visalia, CA'), findsWidgets);
    await waitFor(tester, find.text('Local 50K Month'));
    expect(find.text('Goal: 50 km'), findsOneWidget);
    expect(
      find.text('Join the club to take part in its challenges.'),
      findsOneWidget,
    );
    expect(find.text('Post in club'), findsNothing);

    // The organizer's welcome post is pinned at the top of the feed.
    await tester.drag(
      find.byType(CustomScrollView).hitTestable(),
      const Offset(0, -600),
    );
    await settle();
    await waitFor(
      tester,
      find.text('Welcome to Local Run Club! Saturday runs start at 7am.'),
    );
    expect(find.text('Pinned'), findsOneWidget);

    // Ask, cancel, ask again.
    await tapShown('Join club');
    await waitFor(tester, find.text('Requested · Cancel'));
    expect((await clubState())['is_pending'], isTrue);
    await tapShown('Requested · Cancel');
    await waitFor(tester, find.text('Join club'));
    expect((await clubState())['is_pending'], isFalse);
    await tapShown('Join club');
    await waitFor(tester, find.text('Requested · Cancel'));

    // The organizer approves; a pull to refresh shows the runner as a member.
    final accepted = await pumpUntil(
      tester,
      api.post(
        '/v1/clubs/$_club/join-requests/participantlocal/accept',
        options: asOrganizer,
      ),
    );
    expect(accepted.statusCode, 200);
    tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
        .show();
    await settle(15);
    await waitFor(tester, find.text('Joined · Leave club'));
    await waitFor(tester, find.text('Post in club'));

    // Join the challenge, then leave it.
    await tapShown('Join');
    await waitFor(tester, find.text('Leave'));
    expect(await inChallenge(), isTrue);
    await tapShown('Leave');
    await waitFor(tester, find.text('Join'));
    expect(await inChallenge(), isFalse);

    // Post in the club.
    final caption = 'Club long run ${DateTime.now().millisecondsSinceEpoch}';
    await tapText(tester, 'Post in club');
    await waitFor(tester, find.text('Post in Local Run Club'));
    await tester.enterText(find.byType(TextField).at(1), caption);
    await tester.pump();
    await tapText(tester, 'Post');
    await waitFor(tester, find.text(caption));
    final feed = await pumpUntil(
      tester,
      api.get('/v1/posts?club_slug=$_club&per_page=20', options: asRunner),
    );
    final posts = feed.data['data']['posts'] as List;
    final mine = posts.firstWhere((post) => post['caption'] == caption);
    await pumpUntil(
      tester,
      api.delete('/v1/posts/${mine['slug']}', options: asRunner),
    );

    // Leave the club after confirming.
    await tester.drag(
      find.byType(CustomScrollView).hitTestable(),
      const Offset(0, 3000),
    );
    await settle(15);
    await tapShown('Joined · Leave club');
    await waitFor(tester, find.text('Leave Local Run Club?'));
    await tester.tap(find.widgetWithText(TextButton, 'Leave'));
    await waitFor(tester, find.text('Join club'));
    final left = await clubState();
    expect(left['is_joined'], isFalse);
    expect(left['is_pending'], isFalse);

    // The club list shows the same state.
    await tester.drag(
      find.byType(CustomScrollView).hitTestable(),
      const Offset(0, 3000),
    );
    await settle(15);
    await tester.tap(
      await waitFor(tester, find.byType(CustomBackButton).hitTestable()),
    );
    await settle();
    await waitFor(tester, find.text('Join Club'));

    await tester.pump(const Duration(seconds: 6));
  });
}
