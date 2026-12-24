import 'package:aarongonzales01/common_widgets/still_building.dart';
import 'package:aarongonzales01/features/user/profile/presentation/submit_results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class EventDetailSubmitButton extends StatelessWidget {
  const EventDetailSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const StillBuilding(child: SubmitResultsScreen()),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 48.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF266FEF),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Text(
          'Submit Results',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
