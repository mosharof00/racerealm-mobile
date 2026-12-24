import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/presentation/product_details_screen.dart';
import 'package:aarongonzales01/features/user/shop/presentation/shop_checkout_screen.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_parts.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Cart? _cart;
  String? _error;

  /// The SKU being changed, to show its spinner and block double taps.
  String? _busySku;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final cart = await ShopApi.instance.cart();
      if (mounted) setState(() => _cart = cart);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = moderationErrorMessage(
            error,
            "Couldn't load your cart.",
          ),
        );
      }
    }
  }

  Future<void> _change(CartLine line, Future<Cart> Function() call) async {
    if (_busySku != null) return;
    setState(() => _busySku = line.sku);
    try {
      final cart = await call();
      if (mounted) setState(() => _cart = cart);
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, "Couldn't update your cart."),
      );
    } finally {
      if (mounted) setState(() => _busySku = null);
    }
  }

  Future<void> _checkout() async {
    final cart = _cart;
    if (cart == null || cart.isEmpty) return;
    if (cart.hasUnavailable) {
      ToastUtil.showShortToast(
        "Remove the items that are no longer available first.",
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ShopCheckoutScreen(cart: cart)),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final cart = _cart;
    return Scaffold(
      backgroundColor: shopBackground,
      appBar: ProfileAppBar(
        title: "Cart",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: cart == null
          ? (_error == null
                ? const Center(
                    child: CircularProgressIndicator(color: AppColor.c2196F3),
                  )
                : ShopMessage(_error!, action: "Try again", onAction: _load))
          : cart.isEmpty
          ? const ShopMessage(
              "Your cart is empty. Add something from the shop.",
            )
          : Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      itemCount: cart.lines.length,
                      separatorBuilder: (_, _) => Divider(
                        color: Colors.white.withValues(alpha: 0.05),
                        height: 28.h,
                      ),
                      itemBuilder: (_, i) => _line(cart.lines[i]),
                    ),
                  ),
                ),
                _summary(cart),
              ],
            ),
    );
  }

  Widget _line(CartLine line) {
    final busy = _busySku == line.sku;
    return Row(
      key: Key('cart-line-${line.sku}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProductDetailsScreen(slug: line.slug),
            ),
          ),
          child: Container(
            width: 76.w,
            height: 76.w,
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: ShopImage(line.imageUrl),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.name,
                style: TextFontStyle.textStyle16InterW600.copyWith(
                  color: Colors.white,
                  fontSize: 15.sp,
                ),
              ),
              if (line.optionsLabel.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: Text(
                    line.optionsLabel,
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white54,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              SizedBox(height: 6.h),
              Text(
                line.isAvailable
                    ? shopMoney(line.price * line.quantity)
                    : "No longer available",
                style: TextFontStyle.textStyle14InterW500.copyWith(
                  color: line.isAvailable
                      ? Colors.white
                      : const Color(0xFFE74C3C),
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  QuantityStepper(
                    value: line.quantity,
                    max: line.available,
                    onChanged: busy || !line.isAvailable
                        ? null
                        : (q) => _change(
                            line,
                            () => ShopApi.instance.setQuantity(line.sku, q),
                          ),
                  ),
                  const Spacer(),
                  if (busy)
                    SizedBox(
                      width: 18.w,
                      height: 18.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColor.c2196F3,
                      ),
                    )
                  else
                    IconButton(
                      key: Key('cart-remove-${line.sku}'),
                      tooltip: "Remove",
                      onPressed: () => _change(
                        line,
                        () => ShopApi.instance.remove(line.sku),
                      ),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white54,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summary(Cart cart) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: shopCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SummaryRow("Subtotal (${cart.count})", shopMoney(cart.subtotal)),
            if (cart.discount > 0)
              SummaryRow("Discount", "−${shopMoney(cart.discount)}"),
            if (cart.tax > 0) SummaryRow("Tax", shopMoney(cart.tax)),
            SummaryRow(
              "Delivery",
              cart.shipping > 0 ? shopMoney(cart.shipping) : "Free",
            ),
            Divider(color: Colors.white.withValues(alpha: 0.08)),
            SummaryRow("Total", shopMoney(cart.total), strong: true),
            if (cart.pointsBalance > 0)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  "You have ${shopPoints(cart.pointsBalance)}. You can use them at checkout.",
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white54,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ShopButton(label: "Checkout", onPressed: _checkout),
            ),
          ],
        ),
      ),
    );
  }
}
