// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/features/user/profile/model/user_statistics_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

class ProfileStatsGridWidget extends StatelessWidget {
  const ProfileStatsGridWidget({super.key});

  Widget _buildStatIcon({Widget? child, IconData? icon}) {
    return Container(
      padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: const Color(0xFF132F3F).withOpacity(0.3),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF266FEF).withOpacity(0.2),
          width: 1.w,
        ),
      ),
      child: child ?? Icon(icon, color: const Color(0xFF266FEF), size: 20.sp),
    );
  }

  Widget _buildStatCard({
    required Widget iconWidget,
    required String value,
    required String label,
  }) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF091115),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.w),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          iconWidget,
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerStatCard() {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF091115),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.w),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              width: 36.r,
              height: 36.r,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2830),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Shimmer.fromColors(
                  baseColor: const Color(0xFF1E2830),
                  highlightColor: const Color(0xFF2E3C4A),
                  child: Container(
                    width: 50.w,
                    height: 18.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2830),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Shimmer.fromColors(
                  baseColor: const Color(0xFF1E2830),
                  highlightColor: const Color(0xFF2E3C4A),
                  child: Container(
                    width: 70.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2830),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildShimmerStatCard()),
            SizedBox(width: 16.w),
            Expanded(child: _buildShimmerStatCard()),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(child: _buildShimmerStatCard()),
            SizedBox(width: 16.w),
            Expanded(child: _buildShimmerStatCard()),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserStatisticsModel>(
      stream: userStatisticsRxObj.dataFetcher.stream,
      initialData: userStatisticsRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return _buildShimmerGrid();
        }

        final stats = snapshot.data?.data;
        final totalMiles = stats?.totalMiles?.isNotEmpty == true
            ? stats!.totalMiles!
            : "0";
        final events = "${stats?.totalEvents ?? 0}";
        final totalPoints = "${stats?.pointsBalance ?? 0}";
        final certificates = "${stats?.totalPosts ?? 0}";

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    iconWidget: _buildStatIcon(icon: Icons.trending_up),
                    value: totalMiles,
                    label: "Total Miles",
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: _buildStatCard(
                    iconWidget: _buildStatIcon(
                      icon: Icons.calendar_month_outlined,
                    ),
                    value: events,
                    label: "Events",
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    iconWidget: _buildStatIcon(
                      child: Image.asset(
                        'assets/images/coin.png',
                        width: 20.w,
                        height: 20.w,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.monetization_on,
                          color: Colors.amber,
                          size: 20.sp,
                        ),
                      ),
                    ),
                    value: totalPoints,
                    label: "Total Point",
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: _buildStatCard(
                    iconWidget: _buildStatIcon(
                      icon: Icons.description_outlined,
                    ),
                    value: certificates,
                    label: "Total Posts",
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
