import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/profile_avatar.dart';
import 'package:aarongonzales01/features/moderation/moderation_actions.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/social/data/social_api.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/user/social/social_feeds.dart';
import 'package:aarongonzales01/features/user/social/widgets/social_post_card.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

const _accent = Color(0xFF2196F3);
const _field = Color(0xFF1A2540);

/// A post with its comments: read, reply, like, delete, report and block.
class PostDetailsScreen extends StatefulWidget {
  const PostDetailsScreen({super.key, required this.post});

  final Post post;

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final _api = SocialApi.instance;
  final _input = TextEditingController();
  final _focus = FocusNode();

  late Post _post = widget.post;
  List<PostComment>? _comments;
  bool _failed = false;
  bool _hasMore = false;
  bool _loadingMore = false;
  int _page = 1;
  PostComment? _replyingTo;
  bool _sending = false;

  String get _slug => _post.slug ?? '';
  bool get _isPostOwner => _post.isOwnPost == true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final page = await _api.comments(_slug);
      if (!mounted) return;
      setState(() {
        _comments = page.comments;
        _hasMore = page.hasMore;
        _page = 1;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.comments(_slug, page: _page + 1);
      if (!mounted) return;
      final known = {for (final comment in _comments!) comment.id};
      setState(() {
        _comments = [
          ..._comments!,
          ...page.comments.where((comment) => !known.contains(comment.id)),
        ];
        _hasMore = page.hasMore;
        _page++;
      });
    } catch (_) {
      ToastUtil.showShortToast('Could not load more comments.');
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _setCount(int count) {
    setState(() => _post = _post.copyWith(commentsCount: count));
    SocialFeeds.change(_slug, (post) => post.copyWith(commentsCount: count));
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    final parent = _replyingTo;
    setState(() => _sending = true);
    try {
      final comment = await _api.addComment(_slug, text, parentId: parent?.id);
      if (!mounted) return;
      _input.clear();
      setState(() {
        _replyingTo = null;
        _comments = parent == null
            ? [comment, ...?_comments]
            : [
                for (final item in _comments ?? <PostComment>[])
                  item.id == parent.id
                      ? item.copyWith(replies: [...item.replies, comment])
                      : item,
              ];
      });
      _setCount((_post.commentsCount ?? 0) + 1);
      _focus.unfocus();
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not post your comment.'),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _toggleLike(PostComment comment) async {
    try {
      final (liked, count) = await _api.toggleCommentLike(comment.id);
      if (!mounted) return;
      setState(() {
        _comments = _replace(
          _comments!,
          comment.id,
          (item) => item.copyWith(isLiked: liked, likesCount: count),
        );
      });
    } catch (_) {
      ToastUtil.showShortToast('Could not update the like.');
    }
  }

  Future<void> _delete(PostComment comment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF101B20),
        title: Text(
          'Delete this comment?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          comment.replies.isEmpty
              ? 'It is removed for everyone.'
              : 'It is removed for everyone, with its replies.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final count = await _api.deleteComment(comment.id);
      if (!mounted) return;
      setState(() => _comments = _without(_comments!, comment.id));
      _setCount(count);
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not delete the comment.'),
      );
    }
  }

  Future<void> _block(PostComment comment) async {
    final username = comment.username;
    if (username == null) return;
    final blocked = await Moderation.blockUser(
      context,
      username: username,
      name: comment.name,
    );
    if (!blocked || !mounted) return;
    if (_post.authorUsername == username) {
      Navigator.of(context).pop();
    } else {
      await _load();
    }
  }

  static List<PostComment> _replace(
    List<PostComment> comments,
    int id,
    PostComment Function(PostComment) change,
  ) => [
    for (final comment in comments)
      comment.id == id
          ? change(comment)
          : comment.copyWith(replies: _replace(comment.replies, id, change)),
  ];

  static List<PostComment> _without(List<PostComment> comments, int id) => [
    for (final comment in comments)
      if (comment.id != id)
        comment.copyWith(replies: _without(comment.replies, id)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1628), Color(0xFF0D1B38), Color(0xFF071020)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  children: [
                    const CustomBackButton(),
                    SizedBox(width: 16.w),
                    Text(
                      'Post',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: _accent,
                  onRefresh: _load,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                    children: [
                      SocialPostCard(
                        post: _post,
                        isMyPost: _isPostOwner,
                        openDetailsOnComment: false,
                        onDelete: () => Navigator.of(context).pop(),
                        onEdited: (post) => setState(
                          () => _post = post.copyWith(
                            commentsCount: _post.commentsCount,
                          ),
                        ),
                      ),
                      Text(
                        'Comments',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ..._commentsSection(),
                    ],
                  ),
                ),
              ),
              _inputBar(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _commentsSection() {
    final comments = _comments;
    final muted = GoogleFonts.inter(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 13.sp,
    );
    if (comments == null) {
      return [
        if (_failed) ...[
          Text('Couldn\'t load the comments.', style: muted),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: _load, child: const Text('Try again')),
          ),
        ] else
          Padding(
            padding: EdgeInsets.all(24.w),
            child: const Center(
              child: CircularProgressIndicator(color: _accent),
            ),
          ),
      ];
    }
    if (comments.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Text('No comments yet. Be the first.', style: muted),
        ),
      ];
    }
    return [
      for (final comment in comments) _commentTile(comment),
      if (_hasMore)
        Center(
          child: _loadingMore
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(color: _accent),
                )
              : TextButton(
                  onPressed: _loadMore,
                  child: const Text('Show more comments'),
                ),
        ),
    ];
  }

  Widget _commentTile(PostComment comment, {PostComment? topLevel}) {
    final isReply = topLevel != null;
    final canDelete = comment.isOwn || _isPostOwner;
    final small = GoogleFonts.inter(
      color: Colors.white.withValues(alpha: 0.55),
      fontSize: 11.sp,
    );

    return Padding(
      padding: EdgeInsets.only(left: isReply ? 40.w : 0, top: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProfileAvatar(
                imageUrl: comment.avatar,
                radius: isReply ? 13 : 16,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            comment.name,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: Colors.white,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(comment.createdAt, style: small),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      comment.text,
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13.sp,
                        height: 1.4,
                      ),
                    ),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _toggleLike(comment),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size(40.w, 32.h),
                          ),
                          icon: Icon(
                            comment.isLiked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 16.sp,
                            color: comment.isLiked
                                ? Colors.redAccent
                                : Colors.white54,
                          ),
                          label: Text('${comment.likesCount}', style: small),
                        ),
                        SizedBox(width: 8.w),
                        TextButton(
                          onPressed: () {
                            setState(() => _replyingTo = topLevel ?? comment);
                            _focus.requestFocus();
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size(40.w, 32.h),
                          ),
                          child: Text(
                            'Reply',
                            style: small.copyWith(
                              color: _accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Comment options',
                color: _field,
                icon: Icon(
                  Icons.more_horiz,
                  color: Colors.white.withValues(alpha: 0.5),
                  size: 18.sp,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'delete':
                      _delete(comment);
                    case 'report':
                      Moderation.reportComment(context, comment.id);
                    case 'block':
                      _block(comment);
                  }
                },
                itemBuilder: (_) => [
                  if (canDelete)
                    _item('delete', 'Delete comment', danger: true),
                  if (!comment.isOwn) _item('report', 'Report comment'),
                  if (!comment.isOwn && comment.username != null)
                    _item('block', 'Block ${comment.name}', danger: true),
                ],
              ),
            ],
          ),
          for (final reply in comment.replies)
            _commentTile(reply, topLevel: topLevel ?? comment),
        ],
      ),
    );
  }

  PopupMenuItem<String> _item(
    String value,
    String label, {
    bool danger = false,
  }) => PopupMenuItem(
    value: value,
    child: Text(
      label,
      style: GoogleFonts.inter(
        color: danger ? Colors.redAccent : Colors.white,
        fontSize: 14.sp,
      ),
    ),
  );

  Widget _inputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 8.w, 8.h),
      decoration: const BoxDecoration(color: Color(0xFF0B1424)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_replyingTo != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Replying to ${_replyingTo!.name}',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(color: _accent, fontSize: 12.sp),
                  ),
                ),
                IconButton(
                  tooltip: 'Cancel reply',
                  onPressed: () => setState(() => _replyingTo = null),
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  focusNode: _focus,
                  enabled: !_sending,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 2000,
                  textCapitalization: TextCapitalization.sentences,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: _replyingTo == null
                        ? 'Add a comment…'
                        : 'Write a reply…',
                    hintStyle: GoogleFonts.inter(color: Colors.white38),
                    counterText: '',
                    filled: true,
                    fillColor: _field,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.r),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Send',
                onPressed: _input.text.trim().isEmpty || _sending
                    ? null
                    : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _accent,
                        ),
                      )
                    : const Icon(Icons.send_rounded, color: _accent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
