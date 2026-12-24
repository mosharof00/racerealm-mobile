// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/assets_helper/app_icons.dart';
import 'package:aarongonzales01/features/user/achivement/presentation/achivement_screen.dart';
import 'package:aarongonzales01/features/user/activity_summary/presentation/activity_summary_screen.dart';
import 'package:aarongonzales01/features/user/profile/presentation/event_leaderboard_screen.dart';
import 'package:aarongonzales01/features/user/profile/presentation/my_event_screen.dart';
import 'package:aarongonzales01/features/user/profile/presentation/my_post_screen.dart';
import 'package:aarongonzales01/features/user/shop/presentation/order_details_screen.dart';
// import 'package:aarongonzales01/features/user/profile/presentation/nationwide_leaderboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileMenuListWidget extends StatelessWidget {
  final VoidCallback? onMyPostsTap;

  const ProfileMenuListWidget({super.key, this.onMyPostsTap});

  Widget _buildListItem({required String title, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF091115),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.w),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: const Color(0xFF132F3F).withOpacity(0.3),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: const Color(0xFF266FEF), width: 1.w),
              ),
              child: SvgPicture.asset(
                AppIcons.arrowRight,
                color: const Color(0xFF266FEF),
                height: 20,
                width: 20,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Colors.white.withOpacity(0.4),
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildListItem(
          title: "My posts",
          onTap: onMyPostsTap ??
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyPostScreen()),
                );
              },
        ),
        _buildListItem(
          title: "My orders",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MyOrdersScreen()),
            );
          },
        ),
        _buildListItem(
          title: "Achievements",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AchivementScreen()),
            );
          },
        ),
        _buildListItem(
          title: "Activity Summary",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ActivitySummaryScreen(),
              ),
            );
          },
        ),
        _buildListItem(
          title: "My Events",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MyEventScreen()),
            );
          },
        ),
        _buildListItem(
          title: "Event Leaderboards",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EventLeaderboardScreen(),
              ),
            );
          },
        ),
        // _buildListItem(
        //   title: "Nationwide Leaderboard",
        //   onTap: () {
        //     Navigator.push(
        //       context,
        //       PageRouteBuilder(
        //         opaque: false,
        //         pageBuilder: (context, animation, secondaryAnimation) =>
        //             const NationwideLeaderboardScreen(),
        //       ),
        //     );
        //   },
        // ),
      ],
    );
  }
}
