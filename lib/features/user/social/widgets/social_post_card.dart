import 'package:aarongonzales01/common_widgets/profile_avatar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/social/data/social_api.dart';
import 'package:aarongonzales01/features/user/social/presentation/post_details_screen.dart';
import 'package:aarongonzales01/features/user/social/social_feeds.dart';
import 'package:aarongonzales01/features/user/social_media_add_post/presentation/social_media_post_screen.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:share_plus/share_plus.dart';
import 'package:aarongonzales01/features/moderation/moderation_actions.dart';
import 'package:aarongonzales01/helpers/url_lunch.dart';

class SocialPostCard extends StatefulWidget {
  final Post post;
  final bool isFollowingTab;
  final bool isMyPost;
  final VoidCallback? onDelete;
  final ValueChanged<Post>? onEdited;

  /// Set on a club's own feed: pins or unpins the post (club owners only).
  final Future<void> Function(Post post, bool pin)? onPinChanged;

  /// False on the post's own details screen, where the comments are shown.
  final bool openDetailsOnComment;

  const SocialPostCard({
    super.key,
    required this.post,
    this.isFollowingTab = false,
    this.isMyPost = false,
    this.onDelete,
    this.onEdited,
    this.onPinChanged,
    this.openDetailsOnComment = true,
  });

  @override
  State<SocialPostCard> createState() => _SocialPostCardState();
}

class _SocialPostCardState extends State<SocialPostCard> {
  late bool _isLiked;
  late int _likesCount;
  late bool _isFollowing;
  bool _liking = false;
  bool _following = false;

  @override
  void initState() {
    super.initState();
    _syncFromPost();
  }

  @override
  void didUpdateWidget(SocialPostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post != widget.post) _syncFromPost();
  }

  void _syncFromPost() {
    _isLiked = widget.post.isLiked ?? false;
    _likesCount = widget.post.likesCount ?? 0;
    _isFollowing = widget.post.postCreator?.isFollowing ?? false;
  }

  Future<void> _toggleLike() async {
    final slug = widget.post.slug;
    if (slug == null || _liking) return;
    final wasLiked = _isLiked;
    final oldCount = _likesCount;
    setState(() {
      _liking = true;
      _isLiked = !wasLiked;
      _likesCount = oldCount + (wasLiked ? -1 : 1);
    });
    try {
      final (liked, count) = await SocialApi.instance.toggleLike(slug);
      if (!mounted) return;
      setState(() {
        _isLiked = liked;
        _likesCount = count;
      });
      SocialFeeds.change(
        slug,
        (post) => post.copyWith(isLiked: liked, likesCount: count),
      );
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLiked = wasLiked;
          _likesCount = oldCount;
        });
      }
      ToastUtil.showShortToast('Could not update the like. Try again.');
    } finally {
      if (mounted) setState(() => _liking = false);
    }
  }

  Future<void> _toggleFollow() async {
    final username = widget.post.postCreator?.slug;
    if (username == null || _following) return;
    final was = _isFollowing;
    setState(() {
      _following = true;
      _isFollowing = !was;
    });
    try {
      final following = await SocialApi.instance.toggleFollow(username);
      if (mounted) setState(() => _isFollowing = following);
    } catch (error) {
      if (mounted) setState(() => _isFollowing = was);
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not update follow. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _following = false);
    }
  }

  Future<void> _delete() async {
    final slug = widget.post.slug;
    if (slug == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF101B20),
        title: const Text(
          'Delete this post?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'It is removed for everyone, with its likes and comments.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await SocialApi.instance.deletePost(slug);
      SocialFeeds.remove((post) => post.slug == slug);
      widget.onDelete?.call();
      ToastUtil.showShortToast('Post deleted.');
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not delete the post.'),
      );
    }
  }

  void _share() {
    final link = widget.post.shareLink;
    if (link == null || link.isEmpty) return;
    final caption = (widget.post.caption ?? '').trim();
    final teaser = caption.length > 120
        ? '${caption.substring(0, 120)}…'
        : caption;
    Share.share(teaser.isEmpty ? link : '$teaser\n$link');
  }

  void _openDetails() {
    if (widget.openDetailsOnComment) {
      Get.to(() => PostDetailsScreen(post: widget.post));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF131E30), // Dark card background
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header (Avatar, Name, Time, Menu) ───────────────────────
          Row(
            children: [
              ProfileAvatar(
                imageUrl: widget.post.postCreator?.avatar,
                radius: 20,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.post.postCreator?.name ?? "",
                          style: TextFontStyle.textStyle14InterW500.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          widget.post.createdAt ?? "",
                          style: TextFontStyle.textStyle14InterW500.copyWith(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                    if (widget.post.postCreator?.isClub != true && !_isMine) ...[
                      SizedBox(width: 8.w),
                      TextButton(
                        onPressed: _following ? null : _toggleFollow,
                        child: Text(
                          _isFollowing ? 'Following' : 'Follow',
                          style: TextFontStyle.textStyle14InterW400.copyWith(
                            color: AppColor.c2196F3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  final slug = widget.post.slug;
                  if (value == 'Report' && slug != null) {
                    await Moderation.reportPost(context, slug);
                  } else if (value == 'Hide' && slug != null) {
                    await Moderation.hidePost(slug);
                  } else if (value == 'Block' && _authorUsername != null) {
                    await Moderation.blockUser(
                      context,
                      username: _authorUsername!,
                      name: widget.post.authorName ??
                          widget.post.postCreator?.name ??
                          '',
                    );
                  } else if (value == 'Pin' || value == 'Unpin') {
                    await widget.onPinChanged?.call(widget.post, value == 'Pin');
                  } else if (value == 'Delete') {
                    await _delete();
                  } else if (value == 'Edit') {
                    final updated = await Get.to<Post>(
                      () => SocialMediaPostScreen(editing: widget.post),
                    );
                    if (updated != null) widget.onEdited?.call(updated);
                  }
                },
                color: const Color(0xFF1A2540),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                icon: Icon(
                  Icons.more_vert,
                  color: Colors.white.withValues(alpha: 0.5),
                  size: 20.sp,
                ),
                itemBuilder: (context) {
                  final pinItems = [
                    if (widget.onPinChanged != null && widget.post.canPin == true)
                      widget.post.isPinned == true
                          ? _menuItem('Unpin', Icons.push_pin_outlined, 'Unpin from club')
                          : _menuItem('Pin', Icons.push_pin, 'Pin to top of club'),
                  ];
                  if (_isMine) {
                    return [
                      ...pinItems,
                      PopupMenuItem(
                        value: 'Edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Edit',
                              style: TextFontStyle.textStyle14InterW400
                                  .copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'Delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                              size: 18.sp,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Delete',
                              style: TextFontStyle.textStyle14InterW400
                                  .copyWith(color: Colors.redAccent),
                            ),
                          ],
                        ),
                      ),
                    ];
                  }
                  return [
                    ...pinItems,
                    _menuItem('Report', Icons.flag_outlined, 'Report post'),
                    _menuItem('Hide', Icons.visibility_off_outlined, 'Hide post'),
                    if (_authorUsername != null)
                      _menuItem(
                        'Block',
                        Icons.block,
                        'Block ${widget.post.authorName ?? widget.post.postCreator?.name ?? 'author'}',
                        color: Colors.redAccent,
                      ),
                  ];
                },
              ),
            ],
          ),

          SizedBox(height: 12.h),

          if (widget.post.isPinned == true) ...[
            Row(
              children: [
                Icon(Icons.push_pin, size: 14.sp, color: AppColor.c2196F3),
                SizedBox(width: 4.w),
                Text(
                  'Pinned',
                  style: TextFontStyle.textStyle14InterW500.copyWith(
                    color: AppColor.c2196F3,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
          ],

          // ── Text Content ─────────────────────────────────────────────
          Text(
            widget.post.caption ?? "",
            style: TextFontStyle.textStyle14InterW400.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.5,
              fontSize: 13.sp,
            ),
          ),

          SizedBox(height: 12.h),

          // ── Images ───────────────────────────────────────────────────
          if (widget.post.images != null && widget.post.images!.isNotEmpty)
            _buildImages(widget.post.images!),

          if (widget.post.images != null && widget.post.images!.isNotEmpty)
            SizedBox(height: 16.h),

          // ── Videos ───────────────────────────────────────────────────
          if (widget.post.videos != null && widget.post.videos!.isNotEmpty)
            _buildVideos(widget.post.videos!),

          if (widget.post.videos != null && widget.post.videos!.isNotEmpty)
            SizedBox(height: 16.h),

          // ── Footer (Like, Comment, Share) ────────────────────────────
          Row(
            children: [
              GestureDetector(
                key: ValueKey('like-${widget.post.slug}'),
                behavior: HitTestBehavior.opaque,
                onTap: _toggleLike,
                child: SvgPicture.asset(
                  _isLiked
                      ? 'assets/icons/love_with_color.svg'
                      : 'assets/icons/love_without_color.svg',
                  height: 20.h,
                  width: 20.w,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                '$_likesCount',
                style: TextFontStyle.textStyle14InterW400.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              SizedBox(width: 24.w),
              GestureDetector(
                key: ValueKey('comments-${widget.post.slug}'),
                behavior: HitTestBehavior.opaque,
                onTap: _openDetails,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/comment.svg',
                      height: 20.h,
                      width: 20.w,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '${widget.post.commentsCount ?? 0}',
                      style: TextFontStyle.textStyle14InterW400.copyWith(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _share,
                child: SvgPicture.asset(
                  'assets/icons/share.svg',
                  height: 20.h,
                  width: 20.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageItem(String path, {double? height, double? width}) {
    if (path.isEmpty) {
      return Image.asset(
        'assets/images/placeholder.jpg',
        fit: BoxFit.cover,
        height: height,
        width: width,
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(path, fit: BoxFit.cover, height: height, width: width);
    }
    String fullUrl = path;
    if (!fullUrl.startsWith('http')) {
      final cleanPath = fullUrl.startsWith('/')
          ? fullUrl.substring(1)
          : fullUrl;
      fullUrl = "https://admin.racerealm.com/$cleanPath";
    }
    return CachedNetworkImage(
      imageUrl: fullUrl,
      fit: BoxFit.cover,
      height: height,
      width: width,
      placeholder: (context, url) => Container(
        color: const Color(0xFF1E2830),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColor.c2196F3,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Image.asset(
        'assets/images/placeholder.jpg',
        fit: BoxFit.cover,
        height: height,
        width: width,
      ),
    );
  }

  Widget _buildImages(List<String> images) {
    if (images.length == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          height: 220.h,
          width: double.infinity,
          child: _buildImageItem(
            images.first,
            height: 220.h,
            width: double.infinity,
          ),
        ),
      );
    } else if (images.length > 1) {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 0.75, // Makes images taller than wide
        ),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: _buildImageItem(images[index]),
          );
        },
      );
    }
    // Fallback if there's an unexpected number of images
    return const SizedBox.shrink();
  }

  Widget _buildVideos(List<dynamic> videos) {
    return Column(
      children: videos.map((video) {
        final videoUrl = video.toString();
        return GestureDetector(
          onTap: () {
            if (videoUrl.isNotEmpty) {
              urlLunch(videoUrl);
            }
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 8.h),
            height: 200.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.play_circle_fill,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 64.sp,
                ),
                Positioned(
                  bottom: 12.h,
                  child: Text(
                    "Play Video",
                    style: TextFontStyle.textStyle14InterW500.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  bool get _isMine => widget.isMyPost || widget.post.isOwnPost == true;

  /// Who wrote the post. Club posts name the club, so the author comes
  /// from the separate author field.
  String? get _authorUsername {
    final author = widget.post.authorUsername;
    if (author != null && author.isNotEmpty) return author;
    final creator = widget.post.postCreator;
    if (creator?.isClub != true && (creator?.slug?.isNotEmpty ?? false)) {
      return creator!.slug;
    }
    return null;
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label, {
    Color color = Colors.white,
  }) => PopupMenuItem(
    value: value,
    child: Row(
      children: [
        Icon(icon, color: color, size: 18.sp),
        SizedBox(width: 10.w),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextFontStyle.textStyle14InterW400.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
