import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The full-width blue button pinned to the bottom of the withdraw screens.
class WalletButton extends StatelessWidget {
  const WalletButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: enabled
                ? AppColor.c2196F3
                : AppColor.c2196F3.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100.r),
            ),
          ),
          onPressed: enabled ? onPressed : null,
          child: busy
              ? SizedBox(
                  width: 22.w,
                  height: 22.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: TextFontStyle.textStyle16InterW600.copyWith(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}

/// The dark rounded text field style used across the withdraw screens.
InputDecoration walletInputDecoration(String hint) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextFontStyle.textStyle14InterW400.copyWith(
      color: Colors.white30,
    ),
    filled: true,
    fillColor: const Color(0xFF141C22),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
    border: border(const Color(0x0DFFFFFF)),
    enabledBorder: border(const Color(0x0DFFFFFF)),
    focusedBorder: border(AppColor.c2196F3, 1.5),
  );
}

/// The grey label above a withdraw form field.
Widget walletFieldLabel(String label) => Padding(
  padding: EdgeInsets.only(bottom: 8.h),
  child: Text(
    label,
    style: TextFontStyle.textStyle14InterW500.copyWith(
      color: Colors.white70,
      fontSize: 13.sp,
    ),
  ),
);
