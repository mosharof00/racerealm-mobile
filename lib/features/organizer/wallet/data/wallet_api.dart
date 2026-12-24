import 'package:aarongonzales01/features/organizer/wallet/widgets/withdraw_request.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:intl/intl.dart';

double _money(Object? value) => double.tryParse('${value ?? ''}') ?? 0;

String? _text(Object? value) {
  final s = value?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// "$1,250.00" for USD, or the currency's own symbol otherwise.
String formatMoney(double amount, [String currency = 'USD']) {
  final format = currency.toUpperCase() == 'USD'
      ? NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 2)
      : NumberFormat.simpleCurrency(locale: 'en_US', name: currency);
  return format.format(amount);
}

/// Bank details the organizer used last time, to fill the form again.
final class SavedBankDetails {
  const SavedBankDetails({
    required this.holderName,
    required this.bankName,
    required this.accountNumber,
    required this.routingNumber,
    this.swift,
  });

  final String holderName;
  final String bankName;
  final String accountNumber;
  final String routingNumber;
  final String? swift;

  static SavedBankDetails? fromJson(Object? json) {
    if (json is! Map) return null;
    return SavedBankDetails(
      holderName: json['account_holder_name']?.toString() ?? '',
      bankName: json['bank_name']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      routingNumber: json['routing_number']?.toString() ?? '',
      swift: _text(json['swift_code']),
    );
  }
}

final class WalletOverview {
  const WalletOverview({
    required this.available,
    required this.totalEarned,
    required this.pending,
    required this.withdrawn,
    required this.currency,
    required this.minWithdraw,
    required this.guidelines,
    this.savedBank,
    this.savedStripeEmail,
  });

  final double available;
  final double totalEarned;
  final double pending;
  final double withdrawn;
  final String currency;
  final double minWithdraw;
  final List<String> guidelines;
  final SavedBankDetails? savedBank;
  final String? savedStripeEmail;

  bool get canWithdraw => available > 0 && available + 0.0001 >= minWithdraw;

  factory WalletOverview.fromJson(Map<String, dynamic> json) {
    final saved = json['saved_payout_details'];
    final stripe = saved is Map ? saved['stripe'] : null;
    return WalletOverview(
      available: _money(json['available_balance']),
      totalEarned: _money(json['total_earned']),
      pending: _money(json['pending_withdrawals']),
      withdrawn: _money(json['withdrawn_total']),
      currency: _text(json['currency']) ?? 'USD',
      minWithdraw: _money(json['min_withdraw_amount']),
      guidelines: [
        for (final line in (json['withdraw_guidelines'] as List? ?? const []))
          if (_text(line) != null) _text(line)!,
      ],
      savedBank: saved is Map
          ? SavedBankDetails.fromJson(saved['bank_transfer'])
          : null,
      savedStripeEmail: stripe is Map ? _text(stripe['stripe_email']) : null,
    );
  }

  String money(double amount) => formatMoney(amount, currency);
}

final class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.amount,
    required this.currency,
    required this.method,
    required this.status,
    required this.statusLabel,
    required this.date,
    this.destination,
    this.note,
  });

  final int id;
  final double amount;
  final String currency;

  /// "Bank Transfer" or "Stripe".
  final String method;

  /// pending, completed or rejected.
  final String status;
  final String statusLabel;
  final String date;
  final String? destination;
  final String? note;

  bool get canCancel => status == 'pending';

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: int.tryParse('${json['id'] ?? ''}') ?? 0,
      amount: _money(json['amount']),
      currency: _text(json['currency']) ?? 'USD',
      method: _text(json['method_label']) ?? 'Bank Transfer',
      status: json['status']?.toString() ?? 'pending',
      statusLabel: _text(json['status_badge']) ?? 'Pending',
      date: json['formatted_date']?.toString() ?? '',
      destination: _text(json['destination']),
      note: _text(json['note']),
    );
  }

  String get amountLabel => formatMoney(amount, currency);
}

final class TransactionCounts {
  const TransactionCounts({
    this.all = 0,
    this.pending = 0,
    this.completed = 0,
    this.rejected = 0,
  });

  final int all;
  final int pending;
  final int completed;
  final int rejected;

  int of(String status) => switch (status) {
    'pending' => pending,
    'completed' => completed,
    'rejected' => rejected,
    _ => all,
  };
}

final class TransactionPage {
  const TransactionPage(
    this.transactions,
    this.counts, {
    required this.hasMore,
  });

  final List<WalletTransaction> transactions;
  final TransactionCounts counts;
  final bool hasMore;
}

final class WalletApi {
  WalletApi._();
  static final WalletApi instance = WalletApi._();

  /// The latest overview, so the withdraw screens can show it straight away.
  WalletOverview? lastOverview;

  Future<WalletOverview> overview() async {
    final response = await getHttp(Endpoints.walletOverview());
    final data = (response.data as Map)['data'] as Map;
    return lastOverview = WalletOverview.fromJson(
      Map<String, dynamic>.from(data),
    );
  }

  Future<TransactionPage> transactions({
    String status = 'all',
    int page = 1,
  }) async {
    final response = await getHttp(
      Endpoints.walletTransactions(status: status, page: page),
    );
    final data = (response.data as Map)['data'] as Map;
    final counts = data['counts'] as Map? ?? const {};
    int count(String key) => int.tryParse('${counts[key] ?? 0}') ?? 0;
    final pagination = data['pagination'] as Map? ?? const {};
    final current = int.tryParse('${pagination['current_page'] ?? 1}') ?? 1;
    final last = int.tryParse('${pagination['last_page'] ?? 1}') ?? 1;
    return TransactionPage(
      [
        for (final row
            in (data['transactions'] as List? ?? const []).whereType<Map>())
          WalletTransaction.fromJson(Map<String, dynamic>.from(row)),
      ],
      TransactionCounts(
        all: count('all'),
        pending: count('pending'),
        completed: count('completed'),
        rejected: count('rejected'),
      ),
      hasMore: current < last,
    );
  }

  /// Takes back a request the admin hasn't handled yet.
  Future<void> cancel(int withdrawalId) =>
      postHttp(Endpoints.walletCancel(withdrawalId));

  /// Sends the request; the server checks the balance and the minimum.
  Future<WalletTransaction> withdraw(WithdrawRequest request) async {
    final response = await postHttp(
      Endpoints.walletWithdraw(),
      request.toApiBody(),
    );
    final data = (response.data as Map)['data'] as Map;
    return WalletTransaction.fromJson(Map<String, dynamic>.from(data));
  }
}

/// Why [text] can't be withdrawn, or null when it can.
String? withdrawAmountProblem(String text, WalletOverview wallet) {
  final clean = text.replaceAll(',', '').replaceAll('\$', '').trim();
  final amount = double.tryParse(clean);
  if (clean.isEmpty || amount == null || amount <= 0) {
    return "Enter the amount you want to withdraw.";
  }
  if (clean.contains('.') && clean.split('.').last.length > 2) {
    return "Use at most two decimal places.";
  }
  if (amount + 0.0001 < wallet.minWithdraw) {
    return "The minimum withdrawal is ${wallet.money(wallet.minWithdraw)}.";
  }
  if (amount > wallet.available + 0.0001) {
    return "You only have ${wallet.money(wallet.available)} available.";
  }
  return null;
}

/// Parses an amount the organizer typed, e.g. "1,250.50".
double parseAmount(String text) =>
    double.tryParse(text.replaceAll(',', '').replaceAll('\$', '').trim()) ?? 0;
