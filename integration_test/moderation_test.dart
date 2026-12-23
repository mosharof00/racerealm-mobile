// Report, hide and block in the participant feed, against a local API seeded
// with LocalRaceDemoSeeder (see README).
import 'package:aarongonzales01/features/moderation/blocked_users_screen.dart';
import 'package:aarongonzales01/features/user/social/presentation/social_screen.dart';
import 'package:aarongonzales01/features/user/social/widgets/social_post_card.dart';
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

  testWidgets('A participant reports, hides and blocks from the feed', (
    tester,
  ) async {
    // Another runner posts three times.
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    final runner = Dio(
      BaseOptions(
        baseUrl: url,
        headers: {'Accept': 'application/json', 'X-Device-Id': 'runner-test'},
        validateStatus: (_) => true,
      ),
    );
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final reportMe = 'Report me $stamp';
    final hideMe = 'Hide me $stamp';
    final blockMe = 'Block me $stamp';

    application.main();
    final login = await pumpUntil(
      tester,
      runner.post(
        '/auth/login',
        data: {'email': 'runner102@racerealm.test', 'password': password},
      ),
    );
    expect(login.statusCode, 200);
    final asRunner = Options(
      headers: {
        'Authorization': 'Bearer ${login.data['data']['access_token']}',
      },
    );
    for (final caption in [blockMe, hideMe, reportMe]) {
      final created = await pumpUntil(
        tester,
        runner.post('/v1/posts', data: {'caption': caption}, options: asRunner),
      );
      expect(created.statusCode, 201, reason: '${created.data}');
    }

    await loginAsParticipant(tester);
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SocialScreen()),
    );

    Future<void> openMenu(String caption) async {
      await waitFor(tester, find.text(caption));
      final card = find.ancestor(
        of: find.text(caption),
        matching: find.byType(SocialPostCard),
      );
      final menu = find.descendant(
        of: card,
        matching: find.byIcon(Icons.more_vert),
      );
      await tester.ensureVisible(menu.first);
      await tester.tap(menu.first);
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> gone(String caption) async {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        if (find.text(caption).evaluate().isEmpty) return;
      }
      fail('"$caption" is still in the feed');
    }

    // Report: choose a reason, send, and the post leaves the feed.
    await openMenu(reportMe);
    await tapText(tester, 'Report post');
    await tapText(tester, 'Spam');
    await tapText(tester, 'Send report');
    await gone(reportMe);

    // Hide.
    await openMenu(hideMe);
    await tapText(tester, 'Hide post');
    await gone(hideMe);

    // Block, after confirming.
    await openMenu(blockMe);
    await tapText(tester, 'Block Runner102 Local');
    await waitFor(tester, find.text('Block Runner102 Local?'));
    await tapText(tester, 'Block');
    await gone(blockMe);

    // The runner is listed under Blocked users and can be unblocked.
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const BlockedUsersScreen()),
    );
    await waitFor(tester, find.text('@runner102local'));
    await tapText(tester, 'Unblock');
    await waitFor(tester, find.textContaining('You haven\'t blocked anyone'));

    // Let the toasts and snackbars finish before the test ends.
    await tester.pump(const Duration(seconds: 6));
  });
}
