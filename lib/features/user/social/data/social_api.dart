import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';

/// A comment on a post, with its replies.
final class PostComment {
  const PostComment({
    required this.id,
    required this.parentId,
    required this.text,
    required this.username,
    required this.name,
    required this.avatar,
    required this.likesCount,
    required this.isLiked,
    required this.isOwn,
    required this.createdAt,
    required this.replies,
  });

  final int id;
  final int? parentId;
  final String text;
  final String? username;
  final String name;
  final String? avatar;
  final int likesCount;
  final bool isLiked;
  final bool isOwn;
  final String createdAt;
  final List<PostComment> replies;

  factory PostComment.fromJson(Map<String, dynamic> json) {
    final commenter = json['commenter'] is Map
        ? Map<String, dynamic>.from(json['commenter'] as Map)
        : const <String, dynamic>{};
    final replies = json['replies'];
    return PostComment(
      id: _int(json['comment_id']),
      parentId: json['parent_id'] == null ? null : _int(json['parent_id']),
      text: json['comment']?.toString() ?? '',
      username: commenter['username']?.toString(),
      name:
          commenter['name']?.toString() ??
          commenter['username']?.toString() ??
          'Deleted user',
      avatar: commenter['avatar']?.toString(),
      likesCount: _int(json['likes_count']),
      isLiked: json['is_liked'] == true,
      isOwn: json['is_own_comment'] == true,
      createdAt: json['created_at']?.toString() ?? '',
      replies: [
        if (replies is List)
          for (final reply in replies.whereType<Map>())
            PostComment.fromJson(Map<String, dynamic>.from(reply)),
      ],
    );
  }

  PostComment copyWith({
    int? likesCount,
    bool? isLiked,
    List<PostComment>? replies,
  }) => PostComment(
    id: id,
    parentId: parentId,
    text: text,
    username: username,
    name: name,
    avatar: avatar,
    likesCount: likesCount ?? this.likesCount,
    isLiked: isLiked ?? this.isLiked,
    isOwn: isOwn,
    createdAt: createdAt,
    replies: replies ?? this.replies,
  );

  /// This comment and its replies.
  int get size => 1 + replies.fold(0, (sum, reply) => sum + reply.size);
}

/// One page of comments.
final class CommentPage {
  const CommentPage(this.comments, {required this.hasMore});

  final List<PostComment> comments;
  final bool hasMore;
}

/// Posts, likes, comments and follows for the participant social screens.
final class SocialApi {
  SocialApi._();
  static final SocialApi instance = SocialApi._();

  Future<Post> createPost({
    required String caption,
    List<String> imagePaths = const [],
    String? clubSlug,
  }) async {
    final form = FormData.fromMap({
      'club_slug': ?clubSlug,
      if (caption.trim().isNotEmpty) 'caption': caption.trim(),
      if (imagePaths.isNotEmpty)
        'images[]': [
          for (final path in imagePaths)
            await MultipartFile.fromFile(path, filename: path.split('/').last),
        ],
    });
    final response = await postHttp(Endpoints.createSocialFeed(), form);
    return Post.fromJson(_data(response));
  }

  Future<Post> updateCaption(String slug, String caption) async {
    final response = await postHttp(Endpoints.updateSocialPost(slug), {
      'caption': caption.trim(),
    });
    return Post.fromJson(_data(response));
  }

  Future<void> deletePost(String slug) =>
      deleteHttp(Endpoints.deleteSocialFeed(slug));

  /// Returns whether the post is now liked, and its like count.
  Future<(bool, int)> toggleLike(String slug) async {
    final data = _data(await postHttp(Endpoints.likeSocialFeed(slug)));
    return (data['is_liked'] == true, _int(data['likes_count']));
  }

  Future<(bool, int)> toggleCommentLike(int commentId) async {
    final data = _data(await postHttp(Endpoints.likeComment(commentId)));
    return (data['is_liked'] == true, _int(data['likes_count']));
  }

  Future<CommentPage> comments(String slug, {int page = 1}) async {
    final response = await getHttp(
      '${Endpoints.allComments(slug)}?page=$page&per_page=20',
    );
    final data = _data(response);
    final rows = data['comments'];
    final pagination = data['pagination'] is Map
        ? data['pagination'] as Map
        : const {};
    return CommentPage(
      [
        if (rows is List)
          for (final row in rows.whereType<Map>())
            PostComment.fromJson(Map<String, dynamic>.from(row)),
      ],
      hasMore: _int(pagination['current_page']) < _int(pagination['last_page']),
    );
  }

  Future<PostComment> addComment(
    String slug,
    String text, {
    int? parentId,
  }) async {
    final response = await postHttp(Endpoints.allComments(slug), {
      'comment': text.trim(),
      'parent_id': ?parentId,
    });
    return PostComment.fromJson(_data(response));
  }

  /// Deletes a comment and its replies; returns the post's comment count.
  Future<int> deleteComment(int commentId) async {
    final data = _data(await deleteHttp(Endpoints.deleteComment(commentId)));
    return _int(data['comments_count']);
  }

  /// Returns whether the user now follows [username].
  Future<bool> toggleFollow(String username) async {
    final data = _data(await postHttp(Endpoints.followUser(username)));
    return data['is_following'] == true;
  }

  Map<String, dynamic> _data(Response response) {
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    return data is Map ? Map<String, dynamic>.from(data) : {};
  }
}

int _int(Object? value) =>
    value is int ? value : int.tryParse('${value ?? ''}') ?? 0;
