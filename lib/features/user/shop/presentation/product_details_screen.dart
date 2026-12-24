import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/presentation/cart_screen.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_parts.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.slug});

  final String slug;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  ProductDetail? _product;
  String? _error;
  Map<String, String> _choice = {};
  int _quantity = 1;
  bool _wishlisted = false;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final product = await ShopApi.instance.product(widget.slug);
      if (!mounted) return;
      setState(() {
        _product = product;
        _choice = product.firstChoice();
        _wishlisted = product.isWishlisted;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _error = moderationErrorMessage(
          error,
          "Couldn't load this product.",
        ),
      );
    }
  }

  ProductVariant? get _variant => _product?.variantFor(_choice);

  void _choose(ProductOption option, String value) {
    final product = _product!;
    final next = {..._choice, option.name: value};
    // If the new value makes the rest impossible, keep only this choice.
    final fits = product.variants.any(
      (v) => v.inStock && next.entries.every((c) => v.values[c.key] == c.value),
    );
    setState(() {
      _choice = fits ? next : {option.name: value};
      _quantity = 1;
    });
  }

  Future<bool> _addToCart() async {
    final variant = _variant;
    if (variant == null) {
      ToastUtil.showShortToast("Choose ${_missingChoice()} first.");
      return false;
    }
    setState(() => _adding = true);
    try {
      await ShopApi.instance.add(variant.sku, _quantity);
      return true;
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, "Couldn't add this to your cart."),
      );
      return false;
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  String _missingChoice() {
    final missing = _product!.options
        .where((o) => !_choice.containsKey(o.name))
        .map((o) => o.name.toLowerCase());
    return missing.isEmpty ? "an option" : "a ${missing.join(' and ')}";
  }

  Future<void> _onAddToCart() async {
    if (await _addToCart()) {
      ToastUtil.showShortToast("Added to your cart.");
    }
  }

  Future<void> _onBuyNow() async {
    if (!await _addToCart() || !mounted) return;
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const CartScreen()));
  }

  Future<void> _toggleWishlist() async {
    final before = _wishlisted;
    setState(() => _wishlisted = !before);
    try {
      final now = await ShopApi.instance.toggleWishlist(widget.slug);
      wishListRxObj.updateWishlistStatus(widget.slug, now);
      if (mounted) setState(() => _wishlisted = now);
    } catch (error) {
      if (mounted) setState(() => _wishlisted = before);
      ToastUtil.showShortToast(
        moderationErrorMessage(error, "Couldn't update your wishlist."),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return Scaffold(
      backgroundColor: shopBackground,
      appBar: ProfileAppBar(
        title: "Shop",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: product == null
          ? (_error == null
                ? const Center(
                    child: CircularProgressIndicator(color: AppColor.c2196F3),
                  )
                : ShopMessage(_error!, action: "Try again", onAction: _load))
          : _body(product),
    );
  }

  Widget _body(ProductDetail product) {
    final variant = _variant;
    final title = TextFontStyle.textStyle16InterW600.copyWith(
      color: Colors.white,
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            children: [
              Stack(
                children: [
                  Container(
                    height: 280.h,
                    width: double.infinity,
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: ShopImage(variant?.imageUrl ?? product.imageUrl),
                  ),
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: IconButton(
                      key: const Key('product-wishlist'),
                      onPressed: _toggleWishlist,
                      icon: Icon(
                        _wishlisted ? Icons.favorite : Icons.favorite_border,
                        color: _wishlisted ? Colors.redAccent : Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              if (product.category != null)
                Text(
                  product.category!,
                  style: TextFontStyle.textStyle12UrbanistW600.copyWith(
                    color: AppColor.c2196F3,
                  ),
                ),
              SizedBox(height: 4.h),
              Text(
                product.name,
                style: TextFontStyle.textStyle24RobotoW600.copyWith(
                  color: Colors.white,
                  fontSize: 22.sp,
                ),
              ),
              SizedBox(height: 8.h),
              _priceRow(product, variant),
              if (product.description.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Text(
                  product.description,
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
              for (final option in product.options) ...[
                SizedBox(height: 20.h),
                Text(
                  _choice[option.name] == null
                      ? option.name
                      : "${option.name}: ${_choice[option.name]}",
                  style: title,
                ),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: [
                    for (final value in option.values)
                      _optionChip(product, option, value),
                  ],
                ),
              ],
              SizedBox(height: 20.h),
              Row(
                children: [
                  Text("Quantity", style: title),
                  const Spacer(),
                  QuantityStepper(
                    value: _quantity,
                    max: variant?.available ?? 99,
                    onChanged: variant == null || !variant.inStock
                        ? null
                        : (q) => setState(() => _quantity = q),
                  ),
                ],
              ),
              if (variant != null &&
                  variant.inStock &&
                  variant.available != null &&
                  variant.available! <= 5)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    "Only ${variant.available} left",
                    style: TextFontStyle.textStyle14InterW500.copyWith(
                      color: const Color(0xFFF1C40F),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: !product.inStock || (variant != null && !variant.inStock)
                ? ShopButton(label: "Sold out", onPressed: null)
                : Row(
                    children: [
                      Expanded(
                        child: ShopButton(
                          label: "Buy Now",
                          outlined: true,
                          onPressed: _adding ? null : _onBuyNow,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ShopButton(
                          label: "Add to cart",
                          busy: _adding,
                          onPressed: _onAddToCart,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _priceRow(ProductDetail product, ProductVariant? variant) {
    final shown = variant ?? product.variants.firstOrNull;
    if (shown == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          shopMoney(shown.price),
          key: const Key('product-price'),
          style: TextFontStyle.textStyle24RobotoW600.copyWith(
            color: Colors.white,
            fontSize: 20.sp,
          ),
        ),
        if (shown.onSale) ...[
          SizedBox(width: 8.w),
          Text(
            shopMoney(shown.regularPrice),
            style: TextFontStyle.textStyle14InterW400.copyWith(
              color: Colors.white38,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
        if (shown.points > 0) ...[
          SizedBox(width: 12.w),
          Text(
            "or ${shopPoints(shown.points)}",
            style: TextFontStyle.textStyle14InterW500.copyWith(
              color: AppColor.c2196F3,
            ),
          ),
        ],
      ],
    );
  }

  Widget _optionChip(
    ProductDetail product,
    ProductOption option,
    String value,
  ) {
    final selected = _choice[option.name] == value;
    final possible = product.canChoose(option, value, _choice);
    final color = option.colors[value];
    final border = selected
        ? AppColor.c2196F3
        : Colors.white.withValues(alpha: 0.15);

    return Opacity(
      opacity: possible ? 1 : 0.35,
      child: InkWell(
        key: Key('option-${option.name}-$value'),
        onTap: () => possible
            ? _choose(option, value)
            : ToastUtil.showShortToast("$value is sold out."),
        borderRadius: BorderRadius.circular(100.r),
        child: color != null
            ? Container(
                width: 36.w,
                height: 36.w,
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: border, width: 2),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hex(color),
                  ),
                ),
              )
            : Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColor.c2196F3.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(color: border),
                ),
                child: Text(
                  value,
                  style: TextFontStyle.textStyle14InterW500.copyWith(
                    color: Colors.white,
                    decoration: possible ? null : TextDecoration.lineThrough,
                  ),
                ),
              ),
      ),
    );
  }

  static Color _hex(String hex) {
    var h = hex.replaceAll('#', '');
    if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
    return Color(int.tryParse('FF$h', radix: 16) ?? 0xFFE5E7EB);
  }
}
