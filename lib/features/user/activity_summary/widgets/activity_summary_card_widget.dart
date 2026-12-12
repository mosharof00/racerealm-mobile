// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivitySummaryCardWidget extends StatelessWidget {
  final String title;
  final String valueText;
  final double progress;
  final String percentageText;
  final VoidCallback? onViewDetails;

  const ActivitySummaryCardWidget({
    super.key,
    required this.title,
    required this.valueText,
    required this.progress,
    required this.percentageText,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: const Color(0xFF091115),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top info row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                valueText,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.55),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Progress Bar (Vibrant blue bar with clean light track)
          Stack(
            children: [
              Container(
                height: 10.h,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(
                  height: 10.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF266FEF),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),

          // Bottom row (Percentage complete + Details button)
          Row(
            // mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                percentageText,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              // GestureDetector(
              //   onTap: onViewDetails ??
              //       () {
              //         ScaffoldMessenger.of(context).showSnackBar(
              //           SnackBar(
              //             content: Text(
              //               'Showing details for $title',
              //               style: GoogleFonts.inter(color: Colors.white),
              //             ),
              //             backgroundColor: const Color(0xFF132F3F),
              //             duration: const Duration(seconds: 1),
              //           ),
              //         );
              //       },
              //   child: Text(
              //     'View Details',
              //     style: GoogleFonts.inter(
              //       color: const Color(0xFF266FEF),
              //       fontSize: 14.sp,
              //       fontWeight: FontWeight.w600,
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }
}
