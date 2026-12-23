// Participant social against a local API seeded with LocalRaceDemoSeeder
// (see README): like, comment, reply, delete a comment, then create, edit
// and delete a post.
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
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

  testWidgets('A participant likes, comments and manages their own posts', (
    tester,
  ) async {
    const password = String.fromEnvironment('RACE_REALM_DEMO_PASSWORD');
    final runner = Dio(
      BaseOptions(
        baseUrl: url,
        headers: {'Accept': 'application/json', 'X-Device-Id': 'runner-social'},
        validateStatus: (_) => true,
      ),
    );
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final theirs = 'Harbor loop $stamp';
    final myTitle = 'Tempo run $stamp';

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
    final created = await pumpUntil(
      tester,
      runner.post('/v1/posts', data: {'caption': theirs}, options: asRunner),
    );
    expect(created.statusCode, 201);
    final theirSlug = created.data['data']['slug'] as String;

    await loginAsParticipant(tester);
    NavigationService.navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SocialScreen()),
    );

    Finder card(String caption) => find.ancestor(
      of: find.text(caption),
      matching: find.byType(SocialPostCard),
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

    // Like the runner's post; the server counts it.
    await waitFor(tester, find.text(theirs));
    final like = find.byKey(ValueKey('like-$theirSlug'));
    await tester.ensureVisible(like);
    await settle(3);
    await tester.tap(await waitFor(tester, like.hitTestable()));
    await settle();
    final shown = await pumpUntil(
      tester,
      runner.get('/v1/posts/$theirSlug', options: asRunner),
    );
    expect(shown.data['data']['likes_count'], 1);

    // Comment, reply, then delete the comment with its reply.
    await tester.tap(
      await waitFor(
        tester,
        find.byKey(ValueKey('comments-$theirSlug')).hitTestable(),
      ),
    );
    await waitFor(tester, find.text('No comments yet. Be the first.'));
    await tester.enterText(find.byType(TextField), 'Nice pace $stamp');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await waitFor(tester, find.text('Nice pace $stamp'));
    await tapText(tester, 'Reply');
    await tester.enterText(find.byType(TextField), 'Same route tomorrow?');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await waitFor(tester, find.text('Same route tomorrow?'));

    await tester.tap(find.byTooltip('Comment options').first);
    await settle(3);
    await tapText(tester, 'Delete comment');
    await waitFor(tester, find.text('Delete this comment?'));
    await tapText(tester, 'Delete');
    await gone(find.text('Nice pace $stamp'));
    expect(find.text('Same route tomorrow?'), findsNothing);
    final afterDelete = await pumpUntil(
      tester,
      runner.get('/v1/posts/$theirSlug', options: asRunner),
    );
    expect(afterDelete.data['data']['comments_count'], 0);
    await tester.tap(find.byType(CustomBackButton).hitTestable());
    await settle();

    // Create a post; it shows under My post.
    await tapText(tester, 'Add post');
    await waitFor(tester, find.text('Create post'));
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), myTitle);
    await tester.enterText(fields.at(1), 'Six by one kilometre');
    await tester.pump();
    await tapText(tester, 'Post');
    await waitFor(tester, find.text('$myTitle\nSix by one kilometre'));

    // Edit it.
    Future<void> openMenu(String caption) async {
      final menu = find.descendant(
        of: card(caption),
        matching: find.byIcon(Icons.more_vert),
      );
      await tester.ensureVisible(menu);
      await tester.tap(menu);
      await settle(3);
    }

    await openMenu('$myTitle\nSix by one kilometre');
    await tapText(tester, 'Edit');
    await waitFor(tester, find.text('Edit post'));
    await tester.enterText(
      find.byType(TextField).at(1),
      'Eight by one kilometre',
    );
    await tester.pump();
    await tapText(tester, 'Save');
    await waitFor(tester, find.text('$myTitle\nEight by one kilometre'));

    // Delete it.
    await openMenu('$myTitle\nEight by one kilometre');
    await tapText(tester, 'Delete');
    await waitFor(tester, find.text('Delete this post?'));
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await gone(find.text('$myTitle\nEight by one kilometre'));

    await tester.pump(const Duration(seconds: 6));
  });
}
