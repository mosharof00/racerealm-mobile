import 'package:aarongonzales01/features/moderation/moderation_actions.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/moderation/report_sheet.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads who wrote a post, also for club posts', () {
    final post = Post.fromJson({
      'slug': 'club-run',
      'post_creator': {
        'slug': 'harbor-runners',
        'name': 'Harbor Runners',
        'is_club': true,
      },
      'author': {'username': 'mayalocal', 'name': 'Maya Local'},
      'is_own_post': false,
    });

    expect(post.authorUsername, 'mayalocal');
    expect(post.authorName, 'Maya Local');
    expect(post.isOwnPost, isFalse);
    expect(Post.fromJson({'slug': 'old'}).authorUsername, isNull);
  });

  test('report reasons match the backend keys', () {
    expect(ReportReason.all.map((r) => r.key), [
      'spam',
      'harassment',
      'hate',
      'violence',
      'nudity',
      'false_information',
      'other',
    ]);
    expect(ReportReason.all.where((r) => r.needsDetails).single.key, 'other');
  });

  test('blocking drops that person\'s posts from both loaded feeds', () {
    Post post(String slug, String author, {bool club = false}) => Post(
      slug: slug,
      authorUsername: club ? author : null,
      postCreator: PostCreator(slug: club ? 'a-club' : author, isClub: club),
    );
    final feed = GetFeedListModel(
      data: Data(
        posts: [
          post('a', 'maya'),
          post('b', 'sam'),
          post('c', 'maya', club: true),
        ],
      ),
    );
    getFeedListRxObj.dataFetcher.add(feed);
    getFollowingFeedListRxObj.dataFetcher.add(
      GetFeedListModel(data: Data(posts: [post('d', 'maya')])),
    );

    Moderation.removeFromFeeds(
      (p) =>
          p.authorUsername == 'maya' ||
          (p.postCreator?.isClub != true && p.postCreator?.slug == 'maya'),
    );

    expect(getFeedListRxObj.dataFetcher.value.data!.posts!.map((p) => p.slug), [
      'b',
    ]);
    expect(getFollowingFeedListRxObj.dataFetcher.value.data!.posts, isEmpty);
  });

  group('report sheet', () {
    Future<void> open(
      WidgetTester tester,
      Future<void> Function(String, String?) onSubmit,
      void Function(bool) onClosed,
    ) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          child: MaterialApp(
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () async => onClosed(
                  await ReportSheet.show(
                    context,
                    title: 'Report post',
                    subtitle: 'Why?',
                    onSubmit: onSubmit,
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    ElevatedButton sendButton(WidgetTester tester) =>
        tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Send report'),
        );

    testWidgets('sends the chosen reason and closes', (tester) async {
      String? sentReason;
      bool? closedWith;
      await open(
        tester,
        (reason, details) async => sentReason = reason,
        (v) => closedWith = v,
      );

      expect(sendButton(tester).onPressed, isNull);
      await tester.tap(find.text('Spam'));
      await tester.pump();
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();

      expect(sentReason, 'spam');
      expect(closedWith, isTrue);
    });

    testWidgets('"Something else" needs details', (tester) async {
      String? sentDetails;
      await open(
        tester,
        (reason, details) async => sentDetails = details,
        (_) {},
      );

      await tester.tap(find.text('Something else'));
      await tester.pump();
      expect(sendButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField), 'Fake race results');
      await tester.pump();
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();

      expect(sentDetails, 'Fake race results');
    });

    testWidgets('stays open and explains when sending fails', (tester) async {
      bool? closedWith;
      await open(
        tester,
        (_, _) async => throw Exception('offline'),
        (v) => closedWith = v,
      );

      await tester.tap(find.text('Hate speech'));
      await tester.pump();
      await tester.tap(find.text('Send report'));
      await tester.pumpAndSettle();

      expect(closedWith, isNull);
      expect(find.textContaining('Could not send the report'), findsOneWidget);
    });
  });
}
