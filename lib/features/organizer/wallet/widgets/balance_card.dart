import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The blue "Available Balance" card. Shows a dash until [wallet] loads.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.wallet, this.onWithdraw});

  final WalletOverview? wallet;

  /// Shows the Withdraw button when given.
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final wallet = this.wallet;
    final small = TextFontStyle.textStyle14InterW500.copyWith(
      color: const Color(0xCCFFFFFF),
      fontSize: 12.sp,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2196F3), Color(0xFF0A74DA)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: 50),
              Expanded(
                child: Center(child: Text("Available Balance", style: small)),
              ),
              Container(
                width: 50,
                padding: EdgeInsets.symmetric(vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Center(
                  child: Text(
                    wallet?.currency ?? "USD",
                    style: TextFontStyle.textStyle12UrbanistW600.copyWith(
                      color: Colors.white,
                      fontSize: 11.sp,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                wallet == null ? "—" : wallet.money(wallet.available),
                key: const Key('wallet-balance'),
                style: TextFontStyle.textStyle24RobotoW600.copyWith(
                  color: Colors.white,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          if (wallet != null &&
              (wallet.pending > 0 || wallet.withdrawn > 0)) ...[
            SizedBox(height: 8.h),
            Center(
              child: Text(
                [
                  if (wallet.pending > 0)
                    "${wallet.money(wallet.pending)} pending",
                  if (wallet.withdrawn > 0)
                    "${wallet.money(wallet.withdrawn)} paid out",
                ].join("  ·  "),
                style: small,
              ),
            ),
          ],
          if (onWithdraw != null) ...[
            SizedBox(height: 20.h),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(100.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(100.r),
                onTap: onWithdraw,
                child: SizedBox(
                  height: 48.h,
                  child: Center(
                    child: Text(
                      "Withdraw",
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        color: const Color(0xFF2196F3),
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
