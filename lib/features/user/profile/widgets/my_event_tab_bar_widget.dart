// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class MyEventTabBarWidget extends StatelessWidget {
  final int selectedIndex;
  final int allCount;
  final int ongoingCount;
  final int completedCount;
  final ValueChanged<int> onTabSelected;

  const MyEventTabBarWidget({
    super.key,
    required this.selectedIndex,
    required this.allCount,
    required this.ongoingCount,
    required this.completedCount,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          _buildTab(index: 0, label: 'All ($allCount)'),
          SizedBox(width: 8.w),
          _buildTab(index: 1, label: 'Ongoing ($ongoingCount)'),
          SizedBox(width: 8.w),
          _buildTab(index: 2, label: 'Completed ($completedCount)'),
        ],
      ),
    );
  }

  Widget _buildTab({required int index, required String label}) {
    final isSelected = selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(index),
        child: Container(
          height: 44.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF266FEF)
                : const Color(0xFF131E25),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.55),
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
