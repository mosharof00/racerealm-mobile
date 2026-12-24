class WithdrawRequest {
  final double amount;
  final String method; // "Bank Transfer" or "Stripe"
  final String? holderName;
  final String? bankName;
  final String? accountNumber;
  final String? routingNumber;
  final String? swift;
  final String? stripeEmail;

  WithdrawRequest({
    required this.amount,
    required this.method,
    this.holderName,
    this.bankName,
    this.accountNumber,
    this.routingNumber,
    this.swift,
    this.stripeEmail,
  });

  WithdrawRequest copyWith({
    double? amount,
    String? method,
    String? holderName,
    String? bankName,
    String? accountNumber,
    String? routingNumber,
    String? swift,
    String? stripeEmail,
  }) {
    return WithdrawRequest(
      amount: amount ?? this.amount,
      method: method ?? this.method,
      holderName: holderName ?? this.holderName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      routingNumber: routingNumber ?? this.routingNumber,
      swift: swift ?? this.swift,
      stripeEmail: stripeEmail ?? this.stripeEmail,
    );
  }

  bool get isStripe => method == "Stripe";

  /// The body for POST /v1/organizer/wallet/withdraw.
  Map<String, dynamic> toApiBody() => {
    'amount': amount.toStringAsFixed(2),
    'payout_method': isStripe ? 'stripe' : 'bank_transfer',
    if (isStripe)
      'stripe_email': stripeEmail?.trim()
    else ...{
      'account_holder_name': holderName?.trim(),
      'bank_name': bankName?.trim(),
      'account_number': accountNumber?.trim(),
      'routing_number': routingNumber?.trim(),
      if ((swift ?? '').trim().isNotEmpty) 'swift_code': swift!.trim(),
    },
  };
}
