import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/features/organizer/wallet/widgets/withdraw_request.dart';
import 'package:flutter_test/flutter_test.dart';

WalletOverview wallet({String available = '120.50', String min = '50.00'}) =>
    WalletOverview.fromJson({
      'available_balance': available,
      'total_earned': '200.00',
      'pending_withdrawals': '29.50',
      'withdrawn_total': '50.00',
      'currency': 'USD',
      'min_withdraw_amount': min,
      'withdraw_guidelines': ['Minimum withdraw amount is \$50.00.', ' '],
      'saved_payout_details': {
        'bank_transfer': {
          'account_holder_name': 'Race Team LLC',
          'bank_name': 'Chase Bank',
          'account_number': '123456789012',
          'routing_number': '110000123',
          'swift_code': null,
        },
        'stripe': null,
      },
    });

void main() {
  test('reads the overview the server sends', () {
    final w = wallet();
    expect(w.available, 120.5);
    expect(w.pending, 29.5);
    expect(w.minWithdraw, 50);
    expect(w.guidelines, ['Minimum withdraw amount is \$50.00.']);
    expect(w.savedBank?.bankName, 'Chase Bank');
    expect(w.savedBank?.swift, isNull);
    expect(w.savedStripeEmail, isNull);
    expect(w.money(w.available), '\$120.50');
    expect(w.canWithdraw, isTrue);
  });

  test('cannot withdraw below the minimum balance', () {
    expect(wallet(available: '49.99').canWithdraw, isFalse);
    expect(wallet(available: '50.00').canWithdraw, isTrue);
    expect(wallet(available: '0.00', min: '0.00').canWithdraw, isFalse);
  });

  test('explains what is wrong with an amount', () {
    final w = wallet();
    expect(withdrawAmountProblem('', w), contains('Enter the amount'));
    expect(withdrawAmountProblem('abc', w), contains('Enter the amount'));
    expect(withdrawAmountProblem('60.123', w), contains('two decimal'));
    expect(withdrawAmountProblem('49.99', w), contains('minimum'));
    expect(withdrawAmountProblem('120.51', w), contains('\$120.50 available'));
    expect(withdrawAmountProblem('50', w), isNull);
    expect(withdrawAmountProblem('120.50', w), isNull);
    expect(withdrawAmountProblem('1,20.5', w), isNull);
    expect(parseAmount('\$1,250.50'), 1250.5);
  });

  test('builds the withdraw body for each payout method', () {
    final bank = WithdrawRequest(
      amount: 75,
      method: 'Bank Transfer',
      holderName: ' Race Team LLC ',
      bankName: 'Chase Bank',
      accountNumber: '1234',
      routingNumber: '110000123',
      swift: '',
    ).toApiBody();
    expect(bank, {
      'amount': '75.00',
      'payout_method': 'bank_transfer',
      'account_holder_name': 'Race Team LLC',
      'bank_name': 'Chase Bank',
      'account_number': '1234',
      'routing_number': '110000123',
    });

    final stripe = WithdrawRequest(
      amount: 60.5,
      method: 'Stripe',
      stripeEmail: 'pay@team.test ',
      bankName: 'ignored',
    ).toApiBody();
    expect(stripe, {
      'amount': '60.50',
      'payout_method': 'stripe',
      'stripe_email': 'pay@team.test',
    });
  });

  test('reads a transaction with its destination and admin note', () {
    final t = WalletTransaction.fromJson({
      'id': 7,
      'amount': '1000.00',
      'currency': 'USD',
      'method_label': 'Bank Transfer',
      'status': 'rejected',
      'status_badge': 'Rejected',
      'formatted_date': 'Dec 24, 2026 at 10:00 AM',
      'destination': 'Chase Bank ••••9012',
      'note': 'Wrong routing number',
    });
    expect(t.amountLabel, '\$1,000.00');
    expect(t.destination, 'Chase Bank ••••9012');
    expect(t.note, 'Wrong routing number');
  });
}
