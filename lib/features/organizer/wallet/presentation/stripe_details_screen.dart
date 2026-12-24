import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/wallet_button.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/withdraw_request.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class StripeDetailsScreen extends StatefulWidget {
  final WithdrawRequest request;

  const StripeDetailsScreen({super.key, required this.request});

  @override
  State<StripeDetailsScreen> createState() => _StripeDetailsScreenState();
}

class _StripeDetailsScreenState extends State<StripeDetailsScreen> {
  late final TextEditingController _stripeEmailController =
      TextEditingController(
        text:
            widget.request.stripeEmail ??
            WalletApi.instance.lastOverview?.savedStripeEmail,
      );

  @override
  void dispose() {
    _stripeEmailController.dispose();
    super.dispose();
  }

  void _handleNextTap() {
    final email = _stripeEmailController.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      ToastUtil.showShortToast("Enter the email of your Stripe account.");
      return;
    }
    FocusScope.of(context).unfocus();
    NavigationService.navigateTo(
      Routes.reviewWithdrawalScreen,
      arguments: widget.request.copyWith(stripeEmail: email),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Stripe Details",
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
                    walletFieldLabel("Stripe Email"),
                    TextField(
                      key: const Key('stripe-email'),
                      controller: _stripeEmailController,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white,
                      ),
                      decoration: walletInputDecoration(
                        "Email of your Stripe account",
                      ),
                    ),
                  ],
                ),
              ),
            ),
            WalletButton(label: "Review & Submit", onPressed: _handleNextTap),
          ],
        ),
      ),
    );
  }
}
