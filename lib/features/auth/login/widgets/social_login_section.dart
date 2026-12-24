import 'package:aarongonzales01/helpers/toast.dart';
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
            const Expanded(child: Divider(color: Colors.white24, thickness: 1)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'Or',
                style: TextStyle(color: Colors.white54, fontSize: 14.sp),
              ),
            ),
            const Expanded(child: Divider(color: Colors.white24, thickness: 1)),
          ],
        ),
        SizedBox(height: 32.h),

        // Social Logins
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Google
            _ComingSoonButton(
              provider: 'Google',
              child: Container(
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
            ),
            SizedBox(width: 24.w),
            // Apple
            _ComingSoonButton(
              provider: 'Apple',
              child: Container(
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
            ),
          ],
        ),
      ],
    );
  }
}

/// Google and Apple sign-in are not connected yet, so a tap says so.
class _ComingSoonButton extends StatelessWidget {
  final String provider;
  final Widget child;

  const _ComingSoonButton({required this.provider, required this.child});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sign in with $provider',
      child: GestureDetector(
        onTap: () => ToastUtil.showLongToast(
          '$provider sign-in is still being built. Please use your email.',
        ),
        child: child,
      ),
    );
  }
}
