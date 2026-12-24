import 'dart:async';
import 'package:aarongonzales01/assets_helper/app_icons.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/data/shop_api.dart';
import 'package:aarongonzales01/features/user/shop/model/product_list_model.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_category_and_search_widget.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_sweat_equity_widget.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_widget.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

class ShopScreen extends StatefulWidget {
  final bool showBackButton;

  const ShopScreen({
    super.key,
    this.showBackButton = false,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  String? _selectedCategorySlug;
  String _searchQuery = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    wishListRxObj.fetchWishList();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _fetchProducts() {
    productListRxObj.fetchProductList(
      perPage: 15,
      page: 1,
      search: _searchQuery.isEmpty ? null : _searchQuery,
      categorySlug: _selectedCategorySlug,
    );
  }

  void _onCategorySelected(String category, String? slug) {
    setState(() {
      _selectedCategorySlug = slug;
    });
    _fetchProducts();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query;
      });
      _fetchProducts();
    });
  }

  Future<void> _openProduct(String? slug) async {
    if (slug == null) return;
    await NavigationService.navigateTo(
      Routes.productDetailsScreen,
      arguments: slug,
    );
  }

  /// Simple products go straight to the cart; others need a choice first.
  Future<bool> _addToCart(Datum product) async {
    final sku = product.firstVariantSku;
    if (product.type == 'variable' || sku == null || sku.isEmpty) {
      await _openProduct(product.slug);
      return false;
    }
    try {
      await ShopApi.instance.add(sku, 1);
      ToastUtil.showShortToast("Added to your cart.");
      return true;
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, "Couldn't add this to your cart."),
      );
      return false;
    }
  }

  Widget _buildShimmerGrid() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2830),
      highlightColor: const Color(0xFF2E3C4A),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 290.h,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 16.h,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E2830),
              borderRadius: BorderRadius.circular(16.r),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ProfileAppBar(
        title: "Shop",
        icons: AppIcons.shopNew,
        icons1: AppIcons.favorite,
        onBackTap: widget.showBackButton
            ? () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Get.back();
                }
              }
            : null,
        onTap: () {
          NavigationService.navigateTo(Routes.cartScreen);
        },
        onTap1: () async {
          await NavigationService.navigateTo(Routes.favoritesListScreen);
          _fetchProducts();
          wishListRxObj.fetchWishList();
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 16.h),
            ShopCategoryAndSearchWidget(
              onCategorySelected: _onCategorySelected,
              onSearchChanged: _onSearchChanged,
            ),
            StreamBuilder<ProducListModel>(
              stream: productListRxObj.getProductListData,
              initialData: productListRxObj.dataFetcher.valueOrNull,
              builder: (context, snapshot) {
                return ValueListenableBuilder<bool>(
                  valueListenable: productListRxObj.isLoading,
                  builder: (context, isLoading, child) {
                    if (isLoading || !snapshot.hasData) {
                      return _buildShimmerGrid();
                    }

                    final dataList = snapshot.data?.data?.data ?? [];
                    if (dataList.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: Text(
                          "No products found",
                          style: TextStyle(color: Colors.white, fontSize: 14.sp),
                        ),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 290.h,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemCount: dataList.length,
                      itemBuilder: (context, index) {
                        final product = dataList[index];
                        final price = product.salePrice ?? product.regularPrice ?? "0.00";
                        return ShopWidget(
                          slug: product.slug,
                          initialFavorite: wishListRxObj.isWishlisted(product.slug) ||
                              (product.isWishlisted ?? false),
                          onTap: () => _openProduct(product.slug),
                          initialInCart: product.isInCart ?? false,
                          onAddToCart: () => _addToCart(product),
                          imageUrl: product.featuredImageFullUrl ?? "",
                          title: product.name ?? "",
                          points: product.pointsPrice != null ? "${product.pointsPrice}" : "0",
                          price: price,
                        );
                      },
                    );
                  },
                );
              },
            ),
            const ShopSweatEquityWidget(),
            UIHelper.verticalSpace(100),
          ],
        ),
      ),
    );
  }
}
