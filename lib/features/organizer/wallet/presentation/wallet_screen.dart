import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/balance_card.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/transaction_card.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  WalletOverview? _wallet = WalletApi.instance.lastOverview;
  List<WalletTransaction> _recent = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        WalletApi.instance.overview(),
        WalletApi.instance.transactions(),
      ]);
      if (!mounted) return;
      setState(() {
        _wallet = results[0] as WalletOverview;
        _recent = (results[1] as TransactionPage).transactions.take(5).toList();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = moderationErrorMessage(error, "Couldn't load your wallet.");
      });
    }
  }

  Future<void> _startWithdraw() async {
    final wallet = _wallet;
    if (wallet == null) return;
    if (!wallet.canWithdraw) {
      ToastUtil.showShortToast(
        "You need at least ${wallet.money(wallet.minWithdraw)} available to withdraw.",
      );
      return;
    }
    await NavigationService.navigateTo(Routes.withdrawAmountScreen);
    if (mounted) _load();
  }

  Future<void> _cancel(WalletTransaction t) async {
    if (await confirmCancelWithdrawal(context, t) && mounted) _load();
  }

  Future<void> _openAll() async {
    await NavigationService.navigateTo(Routes.allTransactionsScreen);
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Wallet",
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          children: [
            BalanceCard(
              wallet: _wallet,
              onWithdraw: _wallet == null ? null : _startWithdraw,
            ),
            SizedBox(height: 24.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Transactions",
                  style: TextFontStyle.textStyle16InterW600.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                  ),
                ),
                if (_recent.isNotEmpty)
                  GestureDetector(
                    onTap: _openAll,
                    child: Text(
                      "See all",
                      style: TextFontStyle.textStyle14InterW400.copyWith(
                        color: Colors.white70,
                        fontSize: 13.sp,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
            ..._transactionsSection(),
          ],
        ),
      ),
    );
  }

  List<Widget> _transactionsSection() {
    if (_loading && _recent.isEmpty) {
      return [
        Padding(
          padding: EdgeInsets.only(top: 32.h),
          child: const Center(
            child: CircularProgressIndicator(color: AppColor.c2196F3),
          ),
        ),
      ];
    }
    final error = _error;
    if (error != null && _recent.isEmpty) {
      return [WalletMessage(text: error, action: "Try again", onAction: _load)];
    }
    if (_recent.isEmpty) {
      return [
        const WalletMessage(
          text:
              "No withdrawals yet. Money from paid race entries "
              "builds up here.",
        ),
      ];
    }
    return [
      for (final t in _recent)
        TransactionCard.fromTransaction(t, onCancel: _cancel),
    ];
  }
}

/// A centered note with an optional action, for empty and error states.
class WalletMessage extends StatelessWidget {
  const WalletMessage({
    super.key,
    required this.text,
    this.action,
    this.onAction,
  });

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.h, horizontal: 12.w),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextFontStyle.textStyle14InterW400.copyWith(
              color: Colors.white54,
              fontSize: 13.sp,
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
    );
  }
}
