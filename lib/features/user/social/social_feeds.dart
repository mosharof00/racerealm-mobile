import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:rxdart/rxdart.dart';

/// Keeps the loaded participant feeds (Feed, Following, My posts) in step
/// after a change, without waiting for a reload.
abstract final class SocialFeeds {
  static List<BehaviorSubject<GetFeedListModel>> get _feeds => [
    getFeedListRxObj.dataFetcher,
    getFollowingFeedListRxObj.dataFetcher,
    myPostsRxObj.dataFetcher,
  ];

  /// Drops matching posts.
  static void remove(bool Function(Post post) matches) =>
      _update((posts) => posts.where((post) => !matches(post)).toList());

  /// Puts [post] in place of the loaded post with the same slug.
  static void replace(Post post) => _update(
    (posts) => [for (final item in posts) item.slug == post.slug ? post : item],
  );

  /// Applies [change] to the post with [slug] wherever it is loaded.
  static void change(String slug, Post Function(Post post) change) => _update(
    (posts) => [
      for (final item in posts) item.slug == slug ? change(item) : item,
    ],
  );

  /// Puts a new post at the top of My posts.
  static void addMine(Post post) {
    final subject = myPostsRxObj.dataFetcher;
    final model = subject.hasValue ? subject.value : GetFeedListModel();
    final posts = model.data?.posts ?? const <Post>[];
    subject.add(
      model.copyWith(
        data: (model.data ?? Data()).copyWith(posts: [post, ...posts]),
      ),
    );
  }

  static void _update(List<Post> Function(List<Post> posts) edit) {
    for (final subject in _feeds) {
      if (!subject.hasValue) continue;
      final model = subject.value;
      final posts = model.data?.posts;
      if (posts == null) continue;
      subject.add(
        model.copyWith(data: model.data!.copyWith(posts: edit(posts))),
      );
    }
  }
}
