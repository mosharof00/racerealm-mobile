// Participant shop against a local API seeded with LocalRaceDemoSeeder (see
// README). The seeder stocks "Finisher Tee" (sizes and colours, large blue
// sold out) and gives the participant 1000 points; re-seed before re-running.
// The local API has no Stripe keys, so this pays with points.
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/presentation/cart_screen.dart';
import 'package:aarongonzales01/features/user/shop/presentation/order_details_screen.dart';
import 'package:aarongonzales01/features/user/shop/presentation/shop_screen.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/main.dart' as application;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'push_notifications_test.dart' show loginAsParticipant;
import 'race_timer_test.dart' show tapText, waitFor;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('A participant picks a size and colour and pays with points', (
    tester,
  ) async {
    application.main();
    await loginAsParticipant(tester);

    // Start from an empty cart.
    for (final line in (await ShopApi.instance.cart()).lines) {
      await ShopApi.instance.remove(line.sku);
    }

    Future<void> settle([int ticks = 6]) async {
      for (var i = 0; i < ticks; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> tapKey(String key) async {
      final target = await waitFor(tester, find.byKey(Key(key)));
      await tester.ensureVisible(target);
      await settle(2);
      await tester.tap(find.byKey(Key(key)));
      await settle(3);
    }

    final navigator = NavigationService.navigatorKey.currentState!;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const ShopScreen(showBackButton: true),
      ),
    );

    // Product page: large blue is sold out, medium blue can be bought.
    await tapText(tester, 'Finisher Tee');
    await waitFor(tester, find.text('Size: S'));
    await tapKey('option-Size-L');
    await waitFor(tester, find.text('\$32.00'));
    await tapKey('option-Color-Blue');
    expect(
      find.text('Color: Blue'),
      findsNothing,
      reason: 'L Blue is sold out',
    );
    await tapKey('option-Size-M');
    await tapKey('option-Color-Blue');
    await waitFor(tester, find.text('Color: Blue'));
    await waitFor(tester, find.text('\$30.00'));
    await tapKey('qty-plus');
    await tapText(tester, 'Add to cart');
    await settle();

    // Cart.
    navigator.push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));
    await waitFor(tester, find.byKey(const Key('cart-line-LOCAL-TEE-M-BLUE')));
    expect(find.text('M · Blue'), findsOneWidget);
    expect(find.text('\$60.00'), findsWidgets);
    await tapText(tester, 'Checkout');

    // Checkout with points.
    await waitFor(tester, find.text('Delivery address'));
    const address = {
      'name': 'Pat Runner',
      'phone': '5595550100',
      'address_line': '1 Main St',
      'city': 'Visalia',
      'state': 'CA',
      'postal_code': '93291',
      'country': 'US',
    };
    for (final entry in address.entries) {
      final field = find.byKey(Key('address-${entry.key}'));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await settle(2);
      await tester.enterText(field, entry.value);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(8);
    await tapKey('pay-points');
    await waitFor(tester, find.text('600 pts'));
    await tapText(tester, 'Pay with points');

    await waitFor(tester, find.text('Thanks for your order!'));
    expect(find.text('2 × Finisher Tee (M, Blue)'), findsOneWidget);
    final balance = (await ShopApi.instance.cart()).pointsBalance;
    expect(balance, 400);

    // It shows in My orders.
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const MyOrdersScreen()),
    );
    await waitFor(tester, find.text('Finisher Tee (M, Blue)'));
    await waitFor(tester, find.text('2 items · 600 pts'));
  });
}
