import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TransactionCard extends StatelessWidget {
  final String amount;
  final String method;
  final String dateTime;
  final String status;

  /// Where the money goes, e.g. "Chase Bank ••••9012".
  final String? destination;

  /// The admin's note, e.g. the reason a request was rejected.
  final String? note;

  /// Shows a "Cancel request" link when given.
  final VoidCallback? onCancel;

  const TransactionCard({
    super.key,
    required this.amount,
    required this.method,
    required this.dateTime,
    required this.status,
    this.destination,
    this.note,
    this.onCancel,
  });

  factory TransactionCard.fromTransaction(
    WalletTransaction t, {
    void Function(WalletTransaction)? onCancel,
  }) => TransactionCard(
    key: ValueKey('transaction-${t.id}'),
    amount: t.amountLabel,
    method: t.method,
    dateTime: t.date,
    status: t.statusLabel,
    destination: t.destination,
    note: t.note,
    onCancel: onCancel != null && t.canCancel ? () => onCancel(t) : null,
  );

  @override
  Widget build(BuildContext context) {
    Color badgeBgColor;
    Color badgeTextColor;

    switch (status.toLowerCase()) {
      case 'completed':
        badgeBgColor = const Color(0xFF10281F);
        badgeTextColor = const Color(0xFF22C55E);
        break;
      case 'pending':
        badgeBgColor = const Color(0xFF2B2109);
        badgeTextColor = const Color(0xFFF1C40F);
        break;
      case 'cancelled':
        badgeBgColor = const Color(0x1AFFFFFF);
        badgeTextColor = Colors.white54;
        break;
      case 'rejected':
      default:
        badgeBgColor = const Color(0xFF2D1214);
        badgeTextColor = const Color(0xFFE74C3C);
        break;
    }

    final bool isStripe = method.toLowerCase() == 'stripe';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: const Color(0xFF1B232A),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0x0DFFFFFF), width: 1.w),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: const BoxDecoration(
              color: Color(0xFF0E1E26),
              shape: BoxShape.circle,
            ),
            child: isStripe
                ? SizedBox(
                    width: 20.sp,
                    height: 20.sp,
                    child: Center(
                      child: Text(
                        "S",
                        style: TextFontStyle.textStyle16InterW600.copyWith(
                          color: AppColor.c2196F3,
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                    ),
                  )
                : Icon(
                    Icons.account_balance_outlined,
                    color: AppColor.c2196F3,
                    size: 20.sp,
                  ),
          ),
          SizedBox(width: 16.w),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      amount,
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        color: Colors.white,
                        fontSize: 15.sp,
                      ),
                    ),
                    // Status Badge
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBgColor,
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        status,
                        style: TextFontStyle.textStyle12UrbanistW600.copyWith(
                          color: badgeTextColor,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Text(
                  [method, ?destination].join(" · "),
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white54,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  dateTime,
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white38,
                    fontSize: 11.sp,
                  ),
                ),
                if (onCancel != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: onCancel,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.only(top: 6.h),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "Cancel request",
                        style: TextFontStyle.textStyle14InterW500.copyWith(
                          color: const Color(0xFFE74C3C),
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ),
                if (note != null) ...[
                  SizedBox(height: 6.h),
                  Text(
                    note!,
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white70,
                      fontSize: 12.sp,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks before cancelling [t], then cancels it. True when it was cancelled.
Future<bool> confirmCancelWithdrawal(
  BuildContext context,
  WalletTransaction t,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF1B232A),
      title: Text(
        "Cancel this request?",
        style: TextFontStyle.textStyle16InterW600.copyWith(color: Colors.white),
      ),
      content: Text(
        "${t.amountLabel} goes back to your available balance. "
        "You can send a new request at any time.",
        style: TextFontStyle.textStyle14InterW400.copyWith(
          color: Colors.white70,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Keep it"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            "Cancel request",
            style: TextStyle(color: Color(0xFFE74C3C)),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  try {
    await WalletApi.instance.cancel(t.id);
    ToastUtil.showShortToast("Request cancelled.");
    return true;
  } catch (error) {
    ToastUtil.showShortToast(
      moderationErrorMessage(error, "Couldn't cancel the request."),
    );
    return false;
  }
}
