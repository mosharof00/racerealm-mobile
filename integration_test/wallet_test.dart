// Organizer wallet against a local API seeded with LocalRaceDemoSeeder (see
// README). The seeded "Local Fall 10K" gives the organizer $120 earned.
// The test withdraws by bank transfer and by Stripe, cancels a request, and
// cancels whatever it left pending, so it can run again.
import 'package:aarongonzales01/features/organizer/wallet/data/wallet_api.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'race_results_test.dart' show login;
import 'race_timer_test.dart' show tapText, waitFor;

/// Cancels every pending request, so the balance is what the races earned.
Future<void> cancelPending() async {
  final page = await WalletApi.instance.transactions(status: 'pending');
  for (final t in page.transactions) {
    await WalletApi.instance.cancel(t.id);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('An organizer withdraws by bank and Stripe, then cancels', (
    tester,
  ) async {
    application.main();
    await login(tester);
    await cancelPending();
    final start = (await WalletApi.instance.overview()).available;
    expect(
      start,
      greaterThanOrEqualTo(100),
      reason: 'Reseed the demo data: the organizer needs \$100 to withdraw.',
    );
    String money(double amount) => formatMoney(amount);

    Future<void> settle([int ticks = 5]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> type(Key key, String text) async {
      final field = await waitFor(tester, find.byKey(key));
      await tester.ensureVisible(field);
      // Focus by tapping first: after the keyboard closed, entering text
      // into an unfocused field is ignored.
      await tester.tap(field);
      await settle(2);
      await tester.enterText(field, text);
      await tester.pump();
    }

    Future<void> next(String label) async {
      // Let the keyboard finish closing, so the button has stopped moving.
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(8);
      await tapText(tester, label);
    }

    NavigationService.navigateTo(Routes.walletScreen);
    await waitFor(tester, find.text('Recent Transactions'));
    await waitFor(tester, find.text(money(start)));

    // 1. Bank transfer of $50. Too little is refused first.
    await tapText(tester, 'Withdraw');
    await waitFor(tester, find.text('Withdraw Amount'));
    await type(const Key('withdraw-amount'), '10');
    await next('Next');
    await settle();
    expect(find.text('Select Method'), findsNothing);
    await type(const Key('withdraw-amount'), '50');
    await next('Next');
    await waitFor(tester, find.text('Select Method'));
    await tapText(tester, 'Bank Transfer');
    await next('Next');
    await waitFor(tester, find.text('Bank Account Details'));
    await type(const Key('bank-Account Holder Name'), 'Local Race Team LLC');
    await type(const Key('bank-Bank Name'), 'Chase Bank');
    await type(const Key('bank-Account Number'), '123456789012');
    await type(const Key('bank-Routing Number'), '110000123');
    await type(const Key('bank-SWIFT / IFSC (optional)'), '');
    await next('Review & Submit');
    await waitFor(tester, find.text('Review Withdrawal'));
    expect(find.text('Chase Bank'), findsOneWidget);
    expect(find.text(money(50)), findsWidgets);
    await tapText(tester, 'Confirm Withdrawal');
    await waitFor(tester, find.text('Requested!'));
    await tapText(tester, 'Back to Wallet');
    await waitFor(tester, find.text(money(start - 50)));
    await waitFor(tester, find.text('Bank Transfer · Chase Bank ••••9012'));

    // 2. Stripe for the rest, using Max.
    await tapText(tester, 'Withdraw');
    await waitFor(tester, find.text('Withdraw Amount'));
    await settle();
    await tapText(tester, 'Max');
    await next('Next');
    await tapText(tester, 'Stripe');
    await next('Next');
    await waitFor(tester, find.text('Stripe Details'));
    await type(const Key('stripe-email'), 'payouts@racerealm.test');
    await next('Review & Submit');
    await waitFor(tester, find.text('payouts@racerealm.test'));
    expect(find.text(money(start - 50)), findsWidgets);
    await tapText(tester, 'Confirm Withdrawal');
    await waitFor(tester, find.text('Requested!'));
    await tapText(tester, 'Back to Wallet');
    await waitFor(tester, find.text(money(0)));

    // Nothing left: Withdraw stays on the wallet.
    await tapText(tester, 'Withdraw');
    await settle();
    expect(find.text('Withdraw Amount'), findsNothing);

    // 3. Cancel the Stripe request: its money comes back.
    final stripeCard = find.ancestor(
      of: find.text('Stripe · payouts@racerealm.test'),
      matching: find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('transaction-'),
      ),
    );
    await tester.tap(
      find.descendant(
        of: stripeCard.first,
        matching: find.text('Cancel request'),
      ),
    );
    await settle(2);
    await tester.tap(find.text('Cancel request').last);
    await waitFor(tester, find.text(money(start - 50)));
    await waitFor(tester, find.text('Cancelled'));

    // 4. All transactions: the pending tab holds only the bank request.
    await tapText(tester, 'See all');
    await waitFor(tester, find.text('All Transactions'));
    await tester.tap(find.byKey(const Key('transactions-tab-pending')));
    await settle();
    await waitFor(tester, find.text('Bank Transfer · Chase Bank ••••9012'));
    expect(find.text('Stripe · payouts@racerealm.test'), findsNothing);

    await cancelPending();
    expect((await WalletApi.instance.overview()).available, start);
  });
}
