import 'package:aarongonzales01/features/user/shop/model/shop_categories_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class ShopCategoryAndSearchWidget extends StatefulWidget {
  final Function(String, String?) onCategorySelected;
  final Function(String) onSearchChanged;

  const ShopCategoryAndSearchWidget({
    super.key,
    required this.onCategorySelected,
    required this.onSearchChanged,
  });

  @override
  State<ShopCategoryAndSearchWidget> createState() =>
      _ShopCategoryAndSearchWidgetState();
}

class _ShopCategoryAndSearchWidgetState
    extends State<ShopCategoryAndSearchWidget> {
  String _selectedCategory = "All";
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    shopCategoriesRxObj.fetchShopCategories();
  }

  Widget _shimmerBox({
    required double width,
    required double height,
    double radius = 8,
  }) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1E2830),
      highlightColor: const Color(0xFF2E3C4A),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFF1E2830),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: StreamBuilder<ShopCategoriesModel>(
            stream: shopCategoriesRxObj.getShopCategoriesData,
            builder: (context, snapshot) {
              return ValueListenableBuilder<bool>(
                valueListenable: shopCategoriesRxObj.isLoading,
                builder: (context, isLoading, child) {
                  if (isLoading || !snapshot.hasData) {
                    final List<double> shimmerWidths = [
                      60.w,
                      90.w,
                      110.w,
                      85.w,
                    ];
                    return Row(
                      children: List.generate(4, (index) {
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: _shimmerBox(
                            width: shimmerWidths[index],
                            height: 38
                                .h, // matches text size + vertical padding exactly
                            radius: 24.r,
                          ),
                        );
                      }),
                    );
                  }

                  final dataList = snapshot.data?.data ?? [];
                  final List<Map<String, String?>> categories = [
                    {"name": "All", "slug": null}
                  ];
                  for (var item in dataList) {
                    if (item.name != null && item.name!.isNotEmpty) {
                      categories.add({"name": item.name!, "slug": item.slug});
                    }
                  }

                  return Row(
                    children: [
                      ...categories.map((category) {
                        final name = category["name"]!;
                        final slug = category["slug"];
                        return Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: _buildCategoryChip(
                            name,
                            slug,
                            _selectedCategory == name,
                          ),
                        );
                      }),
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1C2526),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.tune,
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: 16.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1B1E),
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: widget.onSearchChanged,
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: "Search here",
                hintStyle: TextStyle(color: Colors.white54, fontSize: 14.sp),
                icon: Icon(Icons.search, color: Colors.white54, size: 20.sp),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryChip(String title, String? slug, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = title;
        });
        widget.onCategorySelected(title, slug);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2196F3) : const Color(0xFF1C2526),
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
