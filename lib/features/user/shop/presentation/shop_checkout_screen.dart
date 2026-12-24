import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/presentation/order_details_screen.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_parts.dart';
import 'package:aarongonzales01/helpers/di.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/stripe_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Where the last delivery address is kept, so it is filled in next time.
const kKeyShopAddress = 'shop_shipping_address';

class ShopCheckoutScreen extends StatefulWidget {
  const ShopCheckoutScreen({super.key, required this.cart});

  final Cart cart;

  @override
  State<ShopCheckoutScreen> createState() => _ShopCheckoutScreenState();
}

class _ShopCheckoutScreenState extends State<ShopCheckoutScreen> {
  late final Map<String, TextEditingController> _fields;
  final _note = TextEditingController();
  late String _method;
  bool _usePoints = false;
  bool _placing = false;

  Cart get cart => widget.cart;

  static const _labels = {
    'name': 'Full name',
    'phone': 'Phone',
    'address_line': 'Street address',
    'city': 'City',
    'state': 'State (optional)',
    'postal_code': 'Postal code',
    'country': 'Country',
  };

  @override
  void initState() {
    super.initState();
    final saved = ShippingAddress.fromJson(appData.read(kKeyShopAddress));
    final values = saved?.toJson() ?? const <String, String>{};
    _fields = {
      for (final key in _labels.keys)
        key: TextEditingController(text: values[key] ?? ''),
    };
    _method = cart.cardEnabled
        ? 'stripe'
        : (cart.pointsEnabled ? 'points' : 'stripe');
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  ShippingAddress get _address => ShippingAddress(
    name: _fields['name']!.text,
    phone: _fields['phone']!.text,
    addressLine: _fields['address_line']!.text,
    city: _fields['city']!.text,
    state: _fields['state']!.text,
    postalCode: _fields['postal_code']!.text,
    country: _fields['country']!.text,
  );

  String get _totalLabel => _method == 'points'
      ? shopPoints(cart.totalPoints)
      : shopMoney(_usePoints ? cart.totalWithPoints : cart.total);

  Future<void> _placeOrder() async {
    if (_placing) return;
    final address = _address;
    if (cart.needsAddress && address.missing.isNotEmpty) {
      ToastUtil.showShortToast("Enter your ${address.missing.join(', ')}.");
      return;
    }
    if (_method == 'points' && !cart.pointsAffordable) {
      ToastUtil.showShortToast(
        "You need ${shopPoints(cart.totalPoints)} and have ${shopPoints(cart.pointsBalance)}.",
      );
      return;
    }
    if (_method == 'stripe' && !cart.cardEnabled) {
      ToastUtil.showShortToast("Card payments aren't available right now.");
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _placing = true);
    appData.write(kKeyShopAddress, address.toJson());
    try {
      final start = await ShopApi.instance.checkout(
        method: _method,
        usePoints: _method == 'stripe' && _usePoints,
        address: cart.needsAddress ? address : null,
        note: _note.text,
      );
      var order = start.order;

      if (start.requiresPayment) {
        final secret = start.clientSecret;
        final paid =
            secret != null &&
            await StripeService.instance.presentStripePaymentSheet(
              clientSecret: secret,
              publishableKey: start.publishableKey,
            );
        if (!paid) {
          ToastUtil.showShortToast(
            "Payment cancelled. Your order wasn't placed.",
          );
          return;
        }
        order = await _confirm(order.uid);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(order: order, justPlaced: true),
        ),
      );
    } catch (error) {
      ToastUtil.showLongToast(
        moderationErrorMessage(
          error,
          "Couldn't place your order. Please try again.",
        ),
      );
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  /// Stripe can take a moment to settle, so ask a few times.
  Future<ShopOrder> _confirm(String uid) async {
    var order = await ShopApi.instance.confirmPayment(uid);
    for (var i = 0; i < 4 && !order.isPaid; i++) {
      await Future<void>.delayed(const Duration(seconds: 2));
      order = await ShopApi.instance.confirmPayment(uid);
    }
    return order;
  }

  @override
  Widget build(BuildContext context) {
    final heading = TextFontStyle.textStyle16InterW600.copyWith(
      color: Colors.white,
    );
    return Scaffold(
      backgroundColor: shopBackground,
      appBar: ProfileAppBar(
        title: "Checkout",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              children: [
                if (cart.needsAddress) ...[
                  Text("Delivery address", style: heading),
                  SizedBox(height: 10.h),
                  for (final key in _labels.keys) _field(key),
                ],
                SizedBox(height: 8.h),
                Text("Payment", style: heading),
                SizedBox(height: 10.h),
                if (cart.cardEnabled)
                  _methodTile(
                    'stripe',
                    Icons.credit_card,
                    "Card",
                    "Pay securely with Stripe",
                  ),
                if (cart.pointsEnabled)
                  _methodTile(
                    'points',
                    Icons.stars_rounded,
                    "Points",
                    cart.pointsAffordable
                        ? "${shopPoints(cart.totalPoints)} of your ${shopPoints(cart.pointsBalance)}"
                        : "Needs ${shopPoints(cart.totalPoints)}; you have ${shopPoints(cart.pointsBalance)}",
                    enabled: cart.pointsAffordable,
                  ),
                if (_method == 'stripe' && cart.pointDiscount > 0)
                  SwitchListTile.adaptive(
                    key: const Key('use-points'),
                    contentPadding: EdgeInsets.zero,
                    value: _usePoints,
                    activeThumbColor: AppColor.c2196F3,
                    onChanged: (v) => setState(() => _usePoints = v),
                    title: Text(
                      "Use ${shopPoints(cart.pointsForDiscount)}",
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    subtitle: Text(
                      "Save ${shopMoney(cart.pointDiscount)} on this order",
                      style: TextFontStyle.textStyle14InterW400.copyWith(
                        color: Colors.white54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _note,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: _decoration("Note for the shop (optional)"),
                ),
                SizedBox(height: 20.h),
                Text("Summary", style: heading),
                SizedBox(height: 6.h),
                for (final line in cart.lines)
                  SummaryRow(
                    "${line.quantity} × ${line.name}${line.optionsLabel.isEmpty ? '' : ' (${line.optionsLabel})'}",
                    _method == 'points'
                        ? shopPoints(line.points * line.quantity)
                        : shopMoney(line.price * line.quantity),
                  ),
                if (_method == 'stripe') ...[
                  if (cart.tax > 0) SummaryRow("Tax", shopMoney(cart.tax)),
                  SummaryRow(
                    "Delivery",
                    cart.shipping > 0 ? shopMoney(cart.shipping) : "Free",
                  ),
                  if (_usePoints)
                    SummaryRow("Points", "−${shopMoney(cart.pointDiscount)}"),
                ],
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
            decoration: BoxDecoration(
              color: shopCard,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SummaryRow("Total", _totalLabel, strong: true),
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    child: ShopButton(
                      label: _method == 'points'
                          ? "Pay with points"
                          : "Place order",
                      busy: _placing,
                      onPressed: _placeOrder,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white54),
    filled: true,
    fillColor: const Color(0xFF141C22),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12.r),
      borderSide: BorderSide.none,
    ),
  );

  Widget _field(String key) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: TextField(
        key: Key('address-$key'),
        controller: _fields[key],
        style: const TextStyle(color: Colors.white),
        keyboardType: switch (key) {
          'phone' => TextInputType.phone,
          'postal_code' => TextInputType.streetAddress,
          _ => TextInputType.text,
        },
        textCapitalization: key == 'phone'
            ? TextCapitalization.none
            : TextCapitalization.words,
        decoration: _decoration(_labels[key]!),
      ),
    );
  }

  Widget _methodTile(
    String method,
    IconData icon,
    String title,
    String subtitle, {
    bool enabled = true,
  }) {
    final selected = _method == method;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        key: Key('pay-$method'),
        onTap: enabled ? () => setState(() => _method = method) : null,
        child: Container(
          margin: EdgeInsets.only(bottom: 10.h),
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: shopCard,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: selected
                  ? AppColor.c2196F3
                  : Colors.white.withValues(alpha: 0.06),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColor.c2196F3),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        color: Colors.white,
                        fontSize: 15.sp,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextFontStyle.textStyle14InterW400.copyWith(
                        color: Colors.white54,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColor.c2196F3 : Colors.white24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
