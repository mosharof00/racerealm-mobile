import 'dart:async';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/user/shop/model/wish_list_model.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_widget.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class FavoritesListScreen extends StatefulWidget {
  const FavoritesListScreen({super.key});

  @override
  State<FavoritesListScreen> createState() => _FavoritesListScreenState();
}

class _FavoritesListScreenState extends State<FavoritesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _fetchWishlist();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _fetchWishlist() {
    wishListRxObj.fetchWishList(
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query.trim();
      });
      _fetchWishlist();
    });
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
        title: "My Wishlist",
        onBackTap: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            NavigationService.goBack();
          }
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1B1E),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                  decoration: InputDecoration(
                    hintText: "Search here",
                    hintStyle: TextStyle(
                      color: Colors.white54,
                      fontSize: 14.sp,
                    ),
                    icon: Icon(
                      Icons.search,
                      color: Colors.white54,
                      size: 20.sp,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              _onSearchChanged("");
                            },
                            child: Icon(
                              Icons.clear,
                              color: Colors.white54,
                              size: 18.sp,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                ),
              ),
            ),
            StreamBuilder<WishListModel>(
              stream: wishListRxObj.getWishListData,
              initialData: wishListRxObj.dataFetcher.valueOrNull,
              builder: (context, snapshot) {
                return ValueListenableBuilder<bool>(
                  valueListenable: wishListRxObj.isLoading,
                  builder: (context, isLoading, child) {
                    if (isLoading || !snapshot.hasData) {
                      return _buildShimmerGrid();
                    }

                    final dataList = snapshot.data?.data?.data ?? [];
                    if (dataList.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 60.h),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.favorite_border,
                                color: Colors.white38,
                                size: 48.sp,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? "No products found for '$_searchQuery'"
                                    : "Your wishlist is empty",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisExtent: 290.h,
                        crossAxisSpacing: 12.w,
                        mainAxisSpacing: 16.h,
                      ),
                      itemCount: dataList.length,
                      itemBuilder: (context, index) {
                        final product = dataList[index];
                        final price =
                            product.salePrice ?? product.regularPrice ?? "0.00";
                        return ShopWidget(
                          slug: product.slug,
                          onTap: () {
                            NavigationService.navigateTo(
                              Routes.productDetailsScreen,
                              arguments: product.slug,
                            );
                          },
                          imageUrl: product.featuredImageFullUrl ?? "",
                          title: product.name ?? "",
                          points: product.pointsPrice != null
                              ? "${product.pointsPrice}"
                              : "0",
                          price: price,
                          initialFavorite: true,
                          onFavoriteTap: () {
                            _fetchWishlist();
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
