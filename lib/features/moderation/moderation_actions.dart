import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/moderation/report_sheet.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Report, hide and block, as offered from a post's or comment's menu.
/// Each returns true when it went through, so the caller can drop the
/// content from what it shows.
abstract final class Moderation {
  static final _api = ModerationApi.instance;

  static Future<bool> reportPost(BuildContext context, String slug) async {
    final sent = await ReportSheet.show(
      context,
      title: 'Report post',
      subtitle:
          'Why are you reporting this post? We review every report, and you will not see this post again.',
      onSubmit: (reason, details) => _api.reportPost(slug, reason, details),
    );
    if (sent) {
      removeFromFeeds((post) => post.slug == slug);
      ToastUtil.showShortToast('Thanks. We will review this post.');
    }
    return sent;
  }

  static Future<bool> reportComment(BuildContext context, int commentId) async {
    final sent = await ReportSheet.show(
      context,
      title: 'Report comment',
      subtitle: 'Why are you reporting this comment? We review every report.',
      onSubmit: (reason, details) =>
          _api.reportComment(commentId, reason, details),
    );
    if (sent) ToastUtil.showShortToast('Thanks. We will review this comment.');
    return sent;
  }

  static Future<bool> hidePost(String slug) async {
    try {
      await _api.hidePost(slug);
      removeFromFeeds((post) => post.slug == slug);
      ToastUtil.showShortToast('Post hidden.');
      return true;
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not hide the post.'),
      );
      return false;
    }
  }

  /// Asks first, then blocks. Blocking hides each person's posts and
  /// comments from the other and ends any follow between them.
  static Future<bool> blockUser(
    BuildContext context, {
    required String username,
    required String name,
  }) async {
    final displayName = name.trim().isEmpty ? '@$username' : name;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF101B20),
        title: Text(
          'Block $displayName?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'You will not see each other\'s posts or comments, and you will stop following each other. '
          'They are not told. You can unblock them in Settings.',
          style: GoogleFonts.inter(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Block',
              style: TextStyle(color: Color(0xFFFF2D55)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return false;

    try {
      await _api.block(username);
      removeFromFeeds(
        (post) =>
            post.authorUsername == username ||
            (post.postCreator?.isClub != true &&
                post.postCreator?.slug == username),
      );
      ToastUtil.showShortToast('You blocked $displayName.');
      return true;
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not block $displayName.'),
      );
      return false;
    }
  }

  /// Drops matching posts from the loaded participant feeds at once,
  /// without waiting for a reload.
  static void removeFromFeeds(bool Function(Post post) matches) {
    for (final subject in [
      getFeedListRxObj.dataFetcher,
      getFollowingFeedListRxObj.dataFetcher,
    ]) {
      if (!subject.hasValue) continue;
      final model = subject.value;
      final posts = model.data?.posts;
      if (posts == null || !posts.any(matches)) continue;
      subject.add(
        model.copyWith(
          data: model.data!.copyWith(
            posts: posts.where((post) => !matches(post)).toList(),
          ),
        ),
      );
    }
  }
}
