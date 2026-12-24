import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/presentation/wallet_screen.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/balance_card.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/wallet_button.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/withdraw_request.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WithdrawAmountScreen extends StatefulWidget {
  const WithdrawAmountScreen({super.key});

  @override
  State<WithdrawAmountScreen> createState() => _WithdrawAmountScreenState();
}

class _WithdrawAmountScreenState extends State<WithdrawAmountScreen> {
  final TextEditingController _amountController = TextEditingController();
  WalletOverview? _wallet = WalletApi.instance.lastOverview;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  /// The balance may have changed since the wallet screen loaded it.
  Future<void> _refresh() async {
    try {
      final wallet = await WalletApi.instance.overview();
      if (mounted) setState(() => _wallet = wallet);
    } catch (error) {
      if (mounted && _wallet == null) {
        setState(
          () => _error = moderationErrorMessage(
            error,
            "Couldn't load your balance.",
          ),
        );
      }
    }
  }

  void _handleNextTap() {
    final wallet = _wallet;
    if (wallet == null) return;
    final problem = withdrawAmountProblem(_amountController.text, wallet);
    if (problem != null) {
      ToastUtil.showShortToast(problem);
      return;
    }
    FocusScope.of(context).unfocus();
    final request = WithdrawRequest(
      amount: parseAmount(_amountController.text),
      method: "Bank Transfer",
    );
    NavigationService.navigateTo(Routes.selectMethodScreen, arguments: request);
  }

  void _fillMax() {
    final wallet = _wallet;
    if (wallet == null) return;
    _amountController.text = wallet.available.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final wallet = _wallet;
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Withdraw Amount",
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
                    BalanceCard(wallet: wallet),
                    if (wallet == null && _error != null)
                      WalletMessage(
                        text: _error!,
                        action: "Try again",
                        onAction: () {
                          setState(() => _error = null);
                          _refresh();
                        },
                      ),
                    SizedBox(height: 24.h),
                    Text(
                      "Amount",
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      key: const Key('withdraw-amount'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white,
                      ),
                      decoration:
                          walletInputDecoration(
                            wallet == null
                                ? "Enter amount"
                                : "Up to ${wallet.money(wallet.available)}",
                          ).copyWith(
                            prefixText: (wallet?.currency ?? "USD") == "USD"
                                ? "\$ "
                                : "${wallet!.currency} ",
                            prefixStyle: TextFontStyle.textStyle14InterW500
                                .copyWith(color: Colors.white54),
                            suffixIcon: TextButton(
                              onPressed: wallet == null ? null : _fillMax,
                              child: Text(
                                "Max",
                                style: TextFontStyle.textStyle14InterW500
                                    .copyWith(color: AppColor.c2196F3),
                              ),
                            ),
                          ),
                    ),
                    SizedBox(height: 16.h),
                    if (wallet != null && wallet.guidelines.isNotEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 18.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141C22),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: const Color(0x0DFFFFFF),
                            width: 1.w,
                          ),
                        ),
                        child: Column(
                          children: [
                            for (final (i, line) in wallet.guidelines.indexed)
                              Padding(
                                padding: EdgeInsets.only(
                                  top: i == 0 ? 0 : 14.h,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      i == 0
                                          ? Icons.check_circle_outline
                                          : Icons.info_outline,
                                      color: AppColor.c2196F3,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        line,
                                        style: TextFontStyle
                                            .textStyle14InterW400
                                            .copyWith(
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
                  ],
                ),
              ),
            ),
            WalletButton(
              label: "Next",
              onPressed: wallet == null ? null : _handleNextTap,
            ),
          ],
        ),
      ),
    );
  }
}
