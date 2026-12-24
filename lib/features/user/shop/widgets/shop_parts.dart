import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const shopBackground = Color(0xFF0D1B1E);
const shopCard = Color(0xFF13222E);

/// A product photo, or the placeholder when there is none.
class ShopImage extends StatelessWidget {
  const ShopImage(this.url, {super.key, this.fit = BoxFit.contain});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const fallback = 'assets/images/product1.png';
    final url = this.url;
    if (url == null || !url.startsWith('http')) {
      return Image.asset(fallback, fit: fit);
    }
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, _, _) => Image.asset(fallback, fit: fit),
    );
  }
}

/// The full-width shop button, outlined or filled, with a busy spinner.
class ShopButton extends StatelessWidget {
  const ShopButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return SizedBox(
      height: 50.h,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          backgroundColor: outlined
              ? Colors.transparent
              : AppColor.c2196F3.withValues(alpha: enabled ? 1 : 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(100.r),
            side: BorderSide(
              color: AppColor.c2196F3.withValues(alpha: enabled ? 1 : 0.45),
            ),
          ),
        ),
        child: busy
            ? SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: TextFontStyle.textStyle16InterW600.copyWith(
                  color: enabled ? Colors.white : Colors.white54,
                  fontSize: 15.sp,
                ),
              ),
      ),
    );
  }
}

/// "−  2  +" with limits.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max,
  });

  final int value;
  final int min;
  final int? max;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, int next, bool enabled, String key) => InkWell(
      key: Key(key),
      onTap: enabled && onChanged != null ? () => onChanged!(next) : null,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Icon(
          icon,
          size: 16.sp,
          color: enabled ? Colors.white : Colors.white24,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.remove, value - 1, value > min, 'qty-minus'),
        SizedBox(
          width: 36.w,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: TextFontStyle.textStyle16InterW600.copyWith(
              color: Colors.white,
            ),
          ),
        ),
        button(Icons.add, value + 1, max == null || value < max!, 'qty-plus'),
      ],
    );
  }
}

/// A label and amount row in a price summary.
class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style =
        (strong
                ? TextFontStyle.textStyle16InterW600
                : TextFontStyle.textStyle14InterW400)
            .copyWith(color: strong ? Colors.white : Colors.white70);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Centered text with an optional action, for empty and error states.
class ShopMessage extends StatelessWidget {
  const ShopMessage(this.text, {super.key, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextFontStyle.textStyle14InterW400.copyWith(
                color: Colors.white60,
              ),
            ),
            if (action != null)
              TextButton(
                onPressed: onAction,
                child: Text(
                  action!,
                  style: TextFontStyle.textStyle14InterW500.copyWith(
                    color: AppColor.c2196F3,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
