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

class BankAccountDetailsScreen extends StatefulWidget {
  final WithdrawRequest request;

  const BankAccountDetailsScreen({super.key, required this.request});

  @override
  State<BankAccountDetailsScreen> createState() =>
      _BankAccountDetailsScreenState();
}

class _BankAccountDetailsScreenState extends State<BankAccountDetailsScreen> {
  late final TextEditingController _holderName;
  late final TextEditingController _bankName;
  late final TextEditingController _accountNumber;
  late final TextEditingController _routingNumber;
  late final TextEditingController _swift;

  @override
  void initState() {
    super.initState();
    // Use what the organizer typed on this request, else their last details.
    final saved = WalletApi.instance.lastOverview?.savedBank;
    final r = widget.request;
    _holderName = TextEditingController(
      text: r.holderName ?? saved?.holderName,
    );
    _bankName = TextEditingController(text: r.bankName ?? saved?.bankName);
    _accountNumber = TextEditingController(
      text: r.accountNumber ?? saved?.accountNumber,
    );
    _routingNumber = TextEditingController(
      text: r.routingNumber ?? saved?.routingNumber,
    );
    _swift = TextEditingController(text: r.swift ?? saved?.swift);
  }

  @override
  void dispose() {
    for (final c in [
      _holderName,
      _bankName,
      _accountNumber,
      _routingNumber,
      _swift,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleNextTap() {
    final missing = <String>[
      if (_holderName.text.trim().isEmpty) "account holder name",
      if (_bankName.text.trim().isEmpty) "bank name",
      if (_accountNumber.text.trim().isEmpty) "account number",
      if (_routingNumber.text.trim().isEmpty) "routing number",
    ];
    if (missing.isNotEmpty) {
      ToastUtil.showShortToast("Enter the ${missing.join(', ')}.");
      return;
    }
    FocusScope.of(context).unfocus();
    final updatedRequest = widget.request.copyWith(
      holderName: _holderName.text.trim(),
      bankName: _bankName.text.trim(),
      accountNumber: _accountNumber.text.trim(),
      routingNumber: _routingNumber.text.trim(),
      swift: _swift.text.trim(),
    );
    NavigationService.navigateTo(
      Routes.reviewWithdrawalScreen,
      arguments: updatedRequest,
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType? keyboard,
    TextCapitalization caps = TextCapitalization.none,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          walletFieldLabel(label),
          TextField(
            key: Key('bank-$label'),
            controller: controller,
            keyboardType: keyboard,
            textCapitalization: caps,
            style: TextFontStyle.textStyle14InterW500.copyWith(
              color: Colors.white,
            ),
            decoration: walletInputDecoration(hint),
          ),
        ],
      ),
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
        title: "Bank Account Details",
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
                    _field(
                      "Account Holder Name",
                      _holderName,
                      "Name on the bank account",
                      caps: TextCapitalization.words,
                    ),
                    _field(
                      "Bank Name",
                      _bankName,
                      "e.g. Chase Bank",
                      caps: TextCapitalization.words,
                    ),
                    _field(
                      "Account Number",
                      _accountNumber,
                      "Enter account number",
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      "Routing Number",
                      _routingNumber,
                      "Enter routing number",
                      keyboard: TextInputType.number,
                    ),
                    _field(
                      "SWIFT / IFSC (optional)",
                      _swift,
                      "For international transfers",
                      caps: TextCapitalization.characters,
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
