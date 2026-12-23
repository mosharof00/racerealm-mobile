import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/club_details/data/club_api.dart';
import 'package:aarongonzales01/features/user/club_details/presentation/club_details_screen.dart';
import 'package:aarongonzales01/features/user/social/model/get_club_list_model.dart';
import 'package:aarongonzales01/helpers/toast.dart';

class ClubCard extends StatefulWidget {
  final Club club;

  const ClubCard({super.key, required this.club});

  @override
  State<ClubCard> createState() => _ClubCardState();
}

class _ClubCardState extends State<ClubCard> {
  late Membership _membership;
  late int _members;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant ClubCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.club != widget.club) _sync();
  }

  void _sync() {
    _membership = Membership.from(
      joined: widget.club.isJoined ?? false,
      pending: widget.club.isPending ?? false,
    );
    _members = widget.club.totalMembers ?? 0;
  }

  void _applyMembership(Membership membership) {
    if (!mounted) return;
    setState(() {
      _members +=
          (membership == Membership.member ? 1 : 0) -
          (_membership == Membership.member ? 1 : 0);
      _membership = membership;
    });
  }

  Future<void> _toggleMembership() async {
    final slug = widget.club.slug;
    if (slug == null || _busy) return;
    if (_membership == Membership.member &&
        !await confirmLeaveClub(context, widget.club.name ?? 'this club')) {
      return;
    }
    setState(() => _busy = true);
    try {
      final before = _membership;
      final membership = await ClubApi.instance.toggleMembership(slug);
      _applyMembership(membership);
      ToastUtil.showShortToast(switch (membership) {
        Membership.pending => 'Request sent. The club owner will review it.',
        Membership.member => 'You joined ${widget.club.name ?? 'the club'}.',
        _ => before == Membership.pending
            ? 'Request cancelled.'
            : 'You left ${widget.club.name ?? 'the club'}.',
      });
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not update your membership.'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  ImageProvider _getImageProvider(String? path) {
    if (path == null || path.isEmpty) {
      return const AssetImage('assets/images/placeholder.jpg');
    }
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    }
    if (path.startsWith('http')) {
      return NetworkImage(path);
    }
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return NetworkImage("https://admin.racerealm.com/$cleanPath");
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final slug = widget.club.slug;
        if (slug == null) return;
        Get.to(
          () => ClubDetailsScreen(slug: slug, onMembership: _applyMembership),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF131E30), // Dark card background
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: _getImageProvider(widget.club.avatarUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.club.name ?? "",
                    style: TextFontStyle.textStyle16InterW600.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    widget.club.description ?? widget.club.topic?.name ?? "",
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 13.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        color: Colors.white,
                        size: 16.sp,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '$_members',
                        style: TextFontStyle.textStyle14InterW500.copyWith(
                          color: Colors.white,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.white.withValues(alpha: 0.6),
                        size: 16.sp,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          widget.club.location ?? "",
                          style: TextFontStyle.textStyle14InterW400.copyWith(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 13.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  if (widget.club.topic?.name != null)
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2540),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            widget.club.topic!.name!,
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    height: 40.h,
                    child: OutlinedButton(
                      key: ValueKey('join-club-${widget.club.slug}'),
                      onPressed: _busy ? null : _toggleMembership,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColor.c2196F3, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.r),
                        ),
                      ),
                      child: Text(
                        switch (_membership) {
                          Membership.none => 'Join Club',
                          Membership.pending => 'Requested',
                          _ => 'Joined Club',
                        },
                        style: TextFontStyle.textStyle12UrbanistW600.copyWith(
                          color: AppColor.c2196F3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
