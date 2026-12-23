import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/club_details/data/club_api.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/user/social/widgets/social_post_card.dart';
import 'package:aarongonzales01/features/user/social_media_add_post/presentation/social_media_post_screen.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _card = Color(0xFF131E30);

/// Asks before leaving a club, since getting back in needs the owner's OK.
Future<bool> confirmLeaveClub(BuildContext context, String name) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF101B20),
      title: Text(
        'Leave $name?',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: const Text(
        'You can ask to join again later. The club owner has to approve it.',
        style: TextStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Stay'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Leave', style: TextStyle(color: Colors.redAccent)),
        ),
      ],
    ),
  );
  return leave == true;
}

/// A club as a participant sees it: details, joining, challenges and feed.
class ClubDetailsScreen extends StatefulWidget {
  const ClubDetailsScreen({super.key, required this.slug, this.onMembership});

  final String slug;

  /// Told when the user joins, asks to join, cancels or leaves.
  final ValueChanged<Membership>? onMembership;

  @override
  State<ClubDetailsScreen> createState() => _ClubDetailsScreenState();
}

class _ClubDetailsScreenState extends State<ClubDetailsScreen> {
  final _api = ClubApi.instance;
  final _scroll = ScrollController();

  ClubDetail? _club;
  bool _failed = false;
  bool _changingMembership = false;
  List<ClubChallenge>? _challenges;
  final Set<String> _busyChallenges = {};
  List<Post>? _posts;
  bool _postsFailed = false;
  bool _hasMorePosts = false;
  bool _loadingMorePosts = false;
  int _postsPage = 1;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _loadMorePosts();
      }
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final club = await _api.club(widget.slug);
      if (!mounted) return;
      setState(() => _club = club);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    await Future.wait([_loadChallenges(), _loadPosts()]);
  }

  Future<void> _loadChallenges() async {
    try {
      final challenges = await _api.challenges(widget.slug);
      if (mounted) setState(() => _challenges = challenges);
    } catch (_) {
      if (mounted) setState(() => _challenges = const []);
    }
  }

  Future<void> _loadPosts() async {
    setState(() => _postsFailed = false);
    try {
      final page = await _api.posts(widget.slug);
      if (!mounted) return;
      setState(() {
        _posts = page.posts;
        _hasMorePosts = page.hasMore;
        _postsPage = 1;
      });
    } catch (_) {
      if (mounted) setState(() => _postsFailed = true);
    }
  }

  Future<void> _loadMorePosts() async {
    if (!_hasMorePosts || _loadingMorePosts || _posts == null) return;
    setState(() => _loadingMorePosts = true);
    try {
      final page = await _api.posts(widget.slug, page: _postsPage + 1);
      if (!mounted) return;
      final known = {for (final post in _posts!) post.slug};
      setState(() {
        _posts = [
          ..._posts!,
          ...page.posts.where((post) => !known.contains(post.slug)),
        ];
        _hasMorePosts = page.hasMore;
        _postsPage++;
      });
    } catch (_) {
      // Scrolling again retries.
    } finally {
      if (mounted) setState(() => _loadingMorePosts = false);
    }
  }

  Future<void> _toggleMembership() async {
    final club = _club;
    if (club == null || _changingMembership) return;
    if (club.membership == Membership.member &&
        !await confirmLeaveClub(context, club.name)) {
      return;
    }

    setState(() => _changingMembership = true);
    try {
      final membership = await _api.toggleMembership(club.slug);
      if (!mounted) return;
      final members =
          club.members +
          (membership == Membership.member ? 1 : 0) -
          (club.membership == Membership.member ? 1 : 0);
      setState(() => _club = club.withMembership(membership, members: members));
      widget.onMembership?.call(membership);
      ToastUtil.showShortToast(switch (membership) {
        Membership.pending => 'Request sent. The club owner will review it.',
        Membership.member => 'You joined ${club.name}.',
        _ =>
          club.membership == Membership.pending
              ? 'Request cancelled.'
              : 'You left ${club.name}.',
      });
      if (club.membership == Membership.member) await _loadChallenges();
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not update your membership.'),
      );
    } finally {
      if (mounted) setState(() => _changingMembership = false);
    }
  }

  Future<void> _toggleChallenge(ClubChallenge challenge) async {
    if (_busyChallenges.contains(challenge.slug)) return;
    setState(() => _busyChallenges.add(challenge.slug));
    try {
      if (challenge.isJoined) {
        await _api.leaveChallenge(challenge.slug);
      } else {
        await _api.joinChallenge(challenge.slug);
      }
      if (!mounted) return;
      final joined = !challenge.isJoined;
      setState(() {
        _challenges = [
          for (final item in _challenges!)
            item.slug == challenge.slug
                ? item.copyWith(
                    isJoined: joined,
                    participants: item.participants + (joined ? 1 : -1),
                  )
                : item,
        ];
      });
      ToastUtil.showShortToast(
        joined
            ? 'You joined ${challenge.title}.'
            : 'You left ${challenge.title}.',
      );
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not update the challenge.'),
      );
    } finally {
      if (mounted) setState(() => _busyChallenges.remove(challenge.slug));
    }
  }

  Future<void> _setPinned(Post post, bool pin) async {
    final slug = post.slug;
    if (slug == null) return;
    try {
      await _api.setPinned(slug, pinned: pin);
      ToastUtil.showShortToast(pin ? 'Pinned to the top.' : 'Unpinned.');
      await _loadPosts();
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not change the pin.'),
      );
    }
  }

  Future<void> _newPost() async {
    final club = _club;
    if (club == null) return;
    final posted = await Get.to<Post>(
      () => SocialMediaPostScreen(clubSlug: club.slug, clubName: club.name),
    );
    if (posted != null) await _loadPosts();
  }

  ImageProvider _image(String? url, String fallback) =>
      url != null && url.startsWith('http')
      ? CachedNetworkImageProvider(url)
      : AssetImage(fallback) as ImageProvider;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF071020),
        floatingActionButton: _club?.membership.canTakePart == true
            ? FloatingActionButton.extended(
                onPressed: _newPost,
                backgroundColor: AppColor.c2196F3,
                icon: const Icon(Icons.edit, color: Colors.white),
                label: const Text(
                  'Post in club',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : null,
        body: _body(),
      ),
    );
  }

  Widget _body() {
    final club = _club;
    if (club == null) {
      return SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: const CustomBackButton(),
              ),
            ),
            Expanded(
              child: Center(
                child: _failed
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'Couldn\'t load this club.',
                            style: TextStyle(color: Colors.white70),
                          ),
                          TextButton(
                            onPressed: _load,
                            child: const Text('Try again'),
                          ),
                        ],
                      )
                    : const CircularProgressIndicator(color: AppColor.c2196F3),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColor.c2196F3,
      onRefresh: _load,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildCoverSection(club)),
          SliverToBoxAdapter(child: _buildClubInfo(club)),
          SliverToBoxAdapter(child: _buildMembershipButton(club)),
          SliverToBoxAdapter(child: _buildStatsRow(club)),
          if (club.description.trim().isNotEmpty)
            SliverToBoxAdapter(child: _buildDescription(club)),
          if (club.topic != null) SliverToBoxAdapter(child: _buildTopics(club)),
          SliverToBoxAdapter(child: _buildChallenges(club)),
          SliverToBoxAdapter(child: _sectionTitle('Social feed')),
          ..._buildFeed(club),
          SliverToBoxAdapter(child: SizedBox(height: 110.h)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 12.h),
    child: Text(
      text,
      style: TextFontStyle.textStyle16InterW600.copyWith(
        color: Colors.white,
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _buildCoverSection(ClubDetail club) {
    return SizedBox(
      height: 270.h,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            height: 240.h,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: _image(club.coverUrl, 'assets/images/cover_img.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            foregroundDecoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  const Color(0xFF071020).withValues(alpha: 0.85),
                ],
                stops: const [0.55, 1.0],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 12.h,
            left: 16.w,
            child: const CustomBackButton(),
          ),
          Positioned(
            bottom: 0,
            left: 16.w,
            child: Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF071020), width: 4.w),
                image: DecorationImage(
                  image: _image(
                    club.avatarUrl,
                    'assets/images/placeholder.jpg',
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClubInfo(ClubDetail club) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  club.name,
                  style: TextFontStyle.textStyle16InterW600.copyWith(
                    fontSize: 20.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (club.shareLink != null)
                IconButton(
                  tooltip: 'Share club',
                  onPressed: () =>
                      Share.share('${club.name}\n${club.shareLink}'),
                  icon: SvgPicture.asset(
                    'assets/icons/share.svg',
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                    height: 24.w,
                    width: 24.w,
                  ),
                ),
            ],
          ),
          if (club.location != null) ...[
            SizedBox(height: 6.h),
            Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/location.svg',
                  colorFilter: ColorFilter.mode(
                    Colors.white.withValues(alpha: 0.6),
                    BlendMode.srcIn,
                  ),
                  width: 16.w,
                  height: 16.h,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    club.location!,
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (club.links.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Row(
              children: [
                for (final link in club.links)
                  Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: GestureDetector(
                      onTap: () async {
                        final uri = Uri.tryParse(link.url);
                        if (uri != null && await canLaunchUrl(uri)) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      },
                      child: _SocialIconButton(imageUrl: link.icon),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMembershipButton(ClubDetail club) {
    if (club.membership == Membership.owner) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
        child: Text(
          'You run this club.',
          style: TextFontStyle.textStyle14InterW400.copyWith(
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    final (label, filled) = switch (club.membership) {
      Membership.none => ('Join club', true),
      Membership.pending => ('Requested · Cancel', false),
      _ => ('Joined · Leave club', false),
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
      child: SizedBox(
        width: double.infinity,
        height: 48.h,
        child: filled
            ? ElevatedButton(
                onPressed: _changingMembership ? null : _toggleMembership,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.c2196F3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                  elevation: 0,
                ),
                child: _membershipLabel(label, Colors.white),
              )
            : OutlinedButton(
                onPressed: _changingMembership ? null : _toggleMembership,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColor.c2196F3, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                child: _membershipLabel(label, AppColor.c2196F3),
              ),
      ),
    );
  }

  Widget _membershipLabel(String label, Color color) => _changingMembership
      ? SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: color),
        )
      : Text(
          label,
          style: TextFontStyle.textStyle16InterW600.copyWith(
            color: color,
            fontSize: 15.sp,
          ),
        );

  Widget _buildStatsRow(ClubDetail club) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          _StatCard(label: 'Members', value: '${club.members}'),
          SizedBox(width: 12.w),
          _StatCard(label: 'Posts', value: '${club.posts}'),
          SizedBox(width: 12.w),
          _StatCard(label: 'Challenges', value: '${club.challenges}'),
        ],
      ),
    );
  }

  Widget _buildDescription(ClubDetail club) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Club Description',
              style: TextFontStyle.textStyle14InterW500.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              club.description,
              style: TextFontStyle.textStyle14InterW400.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 13.sp,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopics(ClubDetail club) {
    return Padding(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 14.h),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Topics',
              style: TextFontStyle.textStyle14InterW500.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 12.h),
            _TopicChip(label: club.topic!),
          ],
        ),
      ),
    );
  }

  Widget _buildChallenges(ClubDetail club) {
    final challenges = _challenges;
    final muted = TextFontStyle.textStyle14InterW400.copyWith(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 13.sp,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Challenges'),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: challenges == null
              ? const Center(
                  child: CircularProgressIndicator(color: AppColor.c2196F3),
                )
              : challenges.isEmpty
              ? Text('This club has no challenges yet.', style: muted)
              : Column(
                  children: [
                    if (!club.membership.canTakePart)
                      Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: Text(
                          'Join the club to take part in its challenges.',
                          style: muted,
                        ),
                      ),
                    for (final challenge in challenges)
                      _challengeCard(
                        challenge,
                        canJoin: club.membership.canTakePart,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _challengeCard(ClubChallenge challenge, {required bool canJoin}) {
    final now = DateTime.now();
    final ended = challenge.hasEnded(now);
    final busy = _busyChallenges.contains(challenge.slug);
    final small = TextFontStyle.textStyle14InterW400.copyWith(
      color: Colors.white.withValues(alpha: 0.55),
      fontSize: 11.sp,
    );
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: challenge.thumbnailUrl != null
                ? CachedNetworkImage(
                    imageUrl: challenge.thumbnailUrl!,
                    width: 52.w,
                    height: 52.w,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => _challengeIcon(),
                  )
                : _challengeIcon(),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.title,
                  style: TextFontStyle.textStyle14InterW500.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text('Goal: ${challenge.goalLabel}', style: small),
                SizedBox(height: 2.h),
                Text(
                  '${challenge.timeLabel(now)} · ${challenge.participants} taking part',
                  style: small,
                ),
              ],
            ),
          ),
          if (canJoin && (!ended || challenge.isJoined))
            busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: () => _toggleChallenge(challenge),
                    child: Text(
                      challenge.isJoined ? 'Leave' : 'Join',
                      style: TextStyle(
                        color: challenge.isJoined
                            ? Colors.white70
                            : AppColor.c2196F3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
        ],
      ),
    );
  }

  Widget _challengeIcon() => Container(
    width: 52.w,
    height: 52.w,
    color: const Color(0xFF1A2540),
    child: const Icon(Icons.emoji_events_outlined, color: AppColor.c2196F3),
  );

  List<Widget> _buildFeed(ClubDetail club) {
    final posts = _posts;
    final muted = TextFontStyle.textStyle14InterW400.copyWith(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 13.sp,
    );
    if (posts == null) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _postsFailed
                ? Row(
                    children: [
                      Text('Couldn\'t load posts.', style: muted),
                      TextButton(
                        onPressed: _loadPosts,
                        child: const Text('Try again'),
                      ),
                    ],
                  )
                : const Center(
                    child: CircularProgressIndicator(color: AppColor.c2196F3),
                  ),
          ),
        ),
      ];
    }
    if (posts.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text('No posts in this club yet.', style: muted),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        sliver: SliverList.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final post = posts[index];
            return SocialPostCard(
              key: ValueKey(post.slug),
              post: post,
              isMyPost: post.isOwnPost == true,
              onPinChanged: _setPinned,
              onDelete: () => setState(
                () => _posts = [
                  for (final item in _posts!)
                    if (item.slug != post.slug) item,
                ],
              ),
              onEdited: (updated) => setState(
                () => _posts = [
                  for (final item in _posts!)
                    item.slug == updated.slug ? updated : item,
                ],
              ),
            );
          },
        ),
      ),
      if (_loadingMorePosts)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: AppColor.c2196F3),
            ),
          ),
        ),
    ];
  }
}

// ── Social icon round button ─────────────────────────────────────────────────
class _SocialIconButton extends StatelessWidget {
  final String? imageUrl;

  const _SocialIconButton({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36.w,
      height: 36.w,
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A44),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Center(
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(18.w),
                child: CachedNetworkImage(
                  imageUrl: imageUrl!,
                  width: 18.w,
                  height: 18.w,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    child: SizedBox(
                      width: 10,
                      height: 10,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: Color(0xFF2196F3),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => const Icon(
                    Icons.broken_image_outlined,
                    size: 14,
                    color: Color(0xFF2196F3),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}

// ── Stat card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2540),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextFontStyle.textStyle14InterW400.copyWith(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              value,
              style: TextFontStyle.textStyle16InterW600.copyWith(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Topic chip ───────────────────────────────────────────────────────────────
class _TopicChip extends StatelessWidget {
  final String label;

  const _TopicChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2540),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: TextFontStyle.textStyle14InterW400.copyWith(
          color: Colors.white.withValues(alpha: 0.75),
          fontSize: 12.sp,
        ),
      ),
    );
  }
}
