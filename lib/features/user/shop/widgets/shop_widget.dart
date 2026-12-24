import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class ShopWidget extends StatefulWidget {
  final String? slug;
  final String imageUrl;
  final String title;
  final String points;
  final String price;
  final VoidCallback? onTap;
  /// Adds the product to the cart; true when it was added.
  final Future<bool> Function()? onAddToCart;
  final bool initialInCart;
  final VoidCallback? onFavoriteTap;
  final bool initialFavorite;

  const ShopWidget({
    super.key,
    this.slug,
    required this.imageUrl,
    required this.title,
    required this.points,
    required this.price,
    this.onAddToCart,
    this.onFavoriteTap,
    this.onTap,
    this.initialFavorite = false,
    this.initialInCart = false,
  });

  @override
  State<ShopWidget> createState() => _ShopWidgetState();
}

class _ShopWidgetState extends State<ShopWidget> {
  late bool isAddedToCart = widget.initialInCart;
  bool _adding = false;
  late bool isFavorite;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.slug != null && widget.slug!.isNotEmpty
        ? wishListRxObj.isWishlisted(widget.slug)
        : widget.initialFavorite;
    wishListRxObj.wishlistedSlugs.addListener(_onWishlistSlugsChanged);
  }

  @override
  void didUpdateWidget(covariant ShopWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.slug != null && widget.slug!.isNotEmpty) {
      isFavorite = wishListRxObj.isWishlisted(widget.slug);
    } else if (oldWidget.initialFavorite != widget.initialFavorite) {
      isFavorite = widget.initialFavorite;
    }
  }

  @override
  void dispose() {
    wishListRxObj.wishlistedSlugs.removeListener(_onWishlistSlugsChanged);
    super.dispose();
  }

  void _onWishlistSlugsChanged() {
    if (widget.slug != null && widget.slug!.isNotEmpty && mounted) {
      final shouldBeFav = wishListRxObj.isWishlisted(widget.slug);
      if (isFavorite != shouldBeFav) {
        setState(() {
          isFavorite = shouldBeFav;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 185.w,
        padding: EdgeInsets.only(
          left: 12.w,
          right: 12.w,
          top: 12.w,
          bottom: 12.w,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1B1E),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Product Image & Favorite Icon
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: widget.imageUrl.startsWith("http")
                          ? Image.network(
                              widget.imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                    'assets/images/product1.png',
                                    fit: BoxFit.contain,
                                  ),
                            )
                          : Image.asset(
                              widget.imageUrl.isNotEmpty
                                  ? widget.imageUrl
                                  : 'assets/images/product1.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Image.asset(
                                    'assets/images/product1.png',
                                    fit: BoxFit.contain,
                                  ),
                            ),
                    ),
                  ),

                  Positioned(
                    top: 2.w,
                    right: 2.w,
                    child: GestureDetector(
                      onTap: () async {
                        final nextFav = !isFavorite;
                        setState(() {
                          isFavorite = nextFav;
                        });

                        if (widget.slug != null && widget.slug!.isNotEmpty) {
                          wishListRxObj.updateWishlistStatus(widget.slug!, nextFav);
                          final res = await makeWishListRxObj.makeWishList(widget.slug!);
                          if (res != null && res.data?.isWishlisted != null && mounted) {
                            setState(() {
                              isFavorite = res.data!.isWishlisted!;
                            });
                            wishListRxObj.updateWishlistStatus(widget.slug!, res.data!.isWishlisted!);
                          }
                        }

                        widget.onFavoriteTap?.call();
                      },
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : AppColor.c2196F3,
                          size: 16.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextFontStyle.textStyle16InterW600.copyWith(
                fontSize: 14.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    "\$${widget.price}",
                    style: TextFontStyle.textStyle16InterW600.copyWith(
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 4.w),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/images/coin.svg',
                      height: 12,
                      width: 12,
                      fit: BoxFit.cover,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        "${widget.points} pts",
                        style: TextFontStyle.textStyle14InterW500.copyWith(
                          fontSize: 12.sp,
                          color: const Color(0xFF2196F3),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: () async {
                final add = widget.onAddToCart;
                if (add == null || _adding) return;
                setState(() => _adding = true);
                final added = await add();
                if (!mounted) return;
                setState(() {
                  _adding = false;
                  if (added) isAddedToCart = true;
                });
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12.w),
                decoration: BoxDecoration(
                  color: isAddedToCart ? AppColor.c2196F3 : Colors.transparent,
                  border: Border.all(color: AppColor.c2196F3),
                  borderRadius: BorderRadius.circular(50.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 16.sp,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        isAddedToCart ? "Added" : "Add To Cart",
                        style: TextFontStyle.textStyle14InterW500.copyWith(
                          fontSize: 13.sp,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
