import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SocialLoginSection extends StatelessWidget {
  const SocialLoginSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Or Divider
        Row(
          children: [
            const Expanded(
              child: Divider(color: Colors.white24, thickness: 1),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'Or',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14.sp,
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: Colors.white24, thickness: 1),
            ),
          ],
        ),
        SizedBox(height: 32.h),

        // Social Logins
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
                color: Colors.transparent,
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/google.png',
                  width: 24.w,
                  height: 24.w,
                ),
              ),
            ),
            SizedBox(width: 24.w),
            // Apple
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
                color: Colors.transparent,
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/apple.png',
                  width: 28.w,
                  height: 28.w,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
