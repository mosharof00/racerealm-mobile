import 'package:aarongonzales01/features/user/social/data/social_api.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/user/social/social_feeds.dart';
import 'package:aarongonzales01/features/user/social_media_add_post/presentation/social_media_post_screen.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('title and text make one caption and split back', () {
    expect(
      composeCaption(' Long run ', ' Felt great '),
      'Long run\nFelt great',
    );
    expect(composeCaption('', 'Just text'), 'Just text');
    expect(composeCaption('Only a title', ''), 'Only a title');
    expect(splitCaption('Long run\nFelt great\nSecond line'), (
      'Long run',
      'Felt great\nSecond line',
    ));
    expect(splitCaption('No title here'), ('', 'No title here'));
  });

  test('reads a comment with its replies', () {
    final comment = PostComment.fromJson({
      'comment_id': 7,
      'parent_id': null,
      'comment': 'Great pace',
      'commenter': {'username': 'mayalocal', 'name': 'Maya Local'},
      'likes_count': 2,
      'is_liked': true,
      'is_own_comment': false,
      'created_at': '5 minutes ago',
      'replies': [
        {
          'comment_id': 8,
          'parent_id': 7,
          'comment': 'Thanks!',
          'commenter': {'username': 'sam', 'name': 'Sam'},
          'is_own_comment': true,
          'replies': [],
        },
      ],
    });

    expect(comment.id, 7);
    expect(comment.name, 'Maya Local');
    expect(comment.isLiked, isTrue);
    expect(comment.replies.single.parentId, 7);
    expect(comment.replies.single.isOwn, isTrue);
    expect(comment.size, 2);
    expect(PostComment.fromJson({'comment_id': '9'}).name, 'Deleted user');
  });

  test('a change to a post shows in every loaded feed', () {
    Post post(String slug, {int likes = 0}) =>
        Post(slug: slug, likesCount: likes, caption: slug);
    getFeedListRxObj.dataFetcher.add(
      GetFeedListModel(data: Data(posts: [post('a'), post('b')])),
    );
    myPostsRxObj.dataFetcher.add(
      GetFeedListModel(data: Data(posts: [post('a')])),
    );

    SocialFeeds.change('a', (p) => p.copyWith(likesCount: 5));
    SocialFeeds.replace(post('b').copyWith(caption: 'edited'));
    SocialFeeds.addMine(post('new'));

    final feed = getFeedListRxObj.dataFetcher.value.data!.posts!;
    final mine = myPostsRxObj.dataFetcher.value.data!.posts!;
    expect(feed.first.likesCount, 5);
    expect(feed.last.caption, 'edited');
    expect(mine.map((p) => p.slug), ['new', 'a']);
    expect(mine.last.likesCount, 5);

    SocialFeeds.remove((p) => p.slug == 'a');
    expect(getFeedListRxObj.dataFetcher.value.data!.posts!.map((p) => p.slug), [
      'b',
    ]);
    expect(myPostsRxObj.dataFetcher.value.data!.posts!.map((p) => p.slug), [
      'new',
    ]);
  });
}
