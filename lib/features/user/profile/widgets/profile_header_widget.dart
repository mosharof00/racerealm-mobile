import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/profile_avatar.dart';
import 'package:aarongonzales01/features/user/profile/model/personal_information_info_model.dart';
import 'package:aarongonzales01/features/user/profile/presentation/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

class ProfileHeaderWidget extends StatelessWidget {
  final User? user;
  final bool isLoading;
  final String displayName;
  final String memberSince;

  const ProfileHeaderWidget({
    super.key,
    required this.user,
    required this.isLoading,
    required this.displayName,
    required this.memberSince,
  });

  Widget _shimmerCircle({required double radius}) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2830),
      highlightColor: const Color(0xFF2E3C4A),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFF1E2830),
      ),
    );
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    double radius = 8,
  }) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2830),
      highlightColor: const Color(0xFF2E3C4A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF1E2830),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 1. Top Bar (Back Button + Avatar + Settings)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const CustomBackButton(),

            // Avatar with shimmer
            if (isLoading)
              _shimmerCircle(radius: 46.r)
            else
              Container(
                padding: EdgeInsets.all(4.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                    width: 1.5.w,
                  ),
                ),
                child: ProfileAvatar(
                  imageUrl: user?.avatar,
                  radius: 46,
                ),
              ),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingScreen(),
                  ),
                );
              },
              child: Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF132F3F).withOpacity(0.3),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF266FEF).withOpacity(0.5),
                    width: 1.w,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.settings_outlined,
                    color: const Color(0xFF266FEF),
                    size: 22.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),

        // 2. Name & Join Date
        if (isLoading) ...[
          _shimmerBox(width: 140.w, height: 22.h, radius: 6),
          SizedBox(height: 8.h),
          _shimmerBox(width: 180.w, height: 14.h, radius: 6),
        ] else ...[
          Text(
            displayName.isNotEmpty ? displayName : 'User',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          if (memberSince.isNotEmpty)
            Text(
              memberSince,
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.5),
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ],
    );
  }
}
