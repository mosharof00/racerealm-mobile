import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/wallet_button.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/withdraw_request.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewWithdrawalScreen extends StatefulWidget {
  final WithdrawRequest request;

  const ReviewWithdrawalScreen({super.key, required this.request});

  @override
  State<ReviewWithdrawalScreen> createState() => _ReviewWithdrawalScreenState();
}

class _ReviewWithdrawalScreenState extends State<ReviewWithdrawalScreen> {
  bool _submitting = false;

  WithdrawRequest get request => widget.request;

  Future<void> _handleConfirmTap() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await WalletApi.instance.withdraw(request);
      if (!mounted) return;
      NavigationService.navigateTo(Routes.withdrawSuccessScreen, arguments: request);
    } catch (error) {
      ToastUtil.showLongToast(
        moderationErrorMessage(error, "Couldn't send your withdrawal request. Please try again."),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Text(
        title,
        style: TextFontStyle.textStyle14InterW500.copyWith(
          color: Colors.white54,
          fontSize: 12.sp,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String val, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextFontStyle.textStyle14InterW400.copyWith(
            color: isHighlight ? Colors.white : Colors.white54,
            fontSize: 13.sp,
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          val,
          style: TextFontStyle.textStyle16InterW600.copyWith(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = WalletApi.instance.lastOverview?.currency ?? "USD";
    final String displayAmt = formatMoney(request.amount, currency);

    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Review Withdrawal",
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Withdrawal Details section
                    _buildSectionHeader("Withdrawal Details"),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B232A),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0x0DFFFFFF)),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow("Amount", displayAmt),
                          SizedBox(height: 12.h),
                          _buildDetailRow("Processing Fee", formatMoney(0, currency)),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Container(
                              height: 1.h,
                              color: const Color(0x0DFFFFFF),
                            ),
                          ),
                          _buildDetailRow("You Will Receive", displayAmt, isHighlight: true),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Payment Method section
                    _buildSectionHeader("Payment Method"),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B232A),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0x0DFFFFFF)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: const BoxDecoration(
                              color: Color(0xFF0E1E26),
                              shape: BoxShape.circle,
                            ),
                            child: request.method == "Bank Transfer"
                                ? Icon(
                                    Icons.account_balance_outlined,
                                    color: AppColor.c2196F3,
                                    size: 20.sp,
                                  )
                                : SizedBox(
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
                                  ),
                          ),
                          SizedBox(width: 16.w),
                          Text(
                            request.method,
                            style: TextFontStyle.textStyle16InterW600.copyWith(
                              color: Colors.white,
                              fontSize: 15.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),

                    // Bank/Stripe Details section
                    _buildSectionHeader(request.method == "Bank Transfer" ? "Bank Details" : "Stripe Details"),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B232A),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0x0DFFFFFF)),
                      ),
                      child: request.method == "Bank Transfer"
                          ? Column(
                              children: [
                                _buildDetailRow("Account Holder Name", request.holderName ?? ""),
                                SizedBox(height: 12.h),
                                _buildDetailRow("Bank Name", request.bankName ?? ""),
                                SizedBox(height: 12.h),
                                _buildDetailRow("Account Number", request.accountNumber ?? ""),
                                SizedBox(height: 12.h),
                                _buildDetailRow("Routing Number", request.routingNumber ?? ""),
                                if (request.swift != null && request.swift!.isNotEmpty) ...[
                                  SizedBox(height: 12.h),
                                  _buildDetailRow("SWIFT / IFSC", request.swift!),
                                ],
                              ],
                            )
                          : Column(
                              children: [
                                _buildDetailRow("Stripe Email", request.stripeEmail ?? ""),
                              ],
                            ),
                    ),
                    SizedBox(height: 20.h),

                    // Info box
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141C22),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: const Color(0x0DFFFFFF)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColor.c2196F3,
                            size: 20.sp,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "Please check these details. Once sent, the request can't be changed. Contact support if something is wrong.",
                              style: TextFontStyle.textStyle14InterW400.copyWith(
                                color: Colors.white70,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WalletButton(
              label: "Confirm Withdrawal",
              busy: _submitting,
              onPressed: _handleConfirmTap,
            ),
          ],
        ),
      ),
    );
  }
}
