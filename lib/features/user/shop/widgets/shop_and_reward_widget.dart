import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/shop/presentation/shop_screen.dart';
import 'package:aarongonzales01/features/user/shop/widgets/shop_widget.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ShopAndRewardWidget extends StatelessWidget {
  const ShopAndRewardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeSectionModel>(
      stream: homeSliderEventListRxObj.getHomeSliderEventListData,
      initialData: homeSliderEventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        return ValueListenableBuilder<bool>(
          valueListenable: homeSliderEventListRxObj.isLoading,
          builder: (context, loading, child) {
            final shopProducts = snapshot.data?.data?.shops ?? [];

            if (shopProducts.isEmpty) {
              return const SizedBox.shrink();
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Shop & Rewards",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => const ShopScreen(showBackButton: true));
                        },
                        child: const Text(
                          "See all",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                SizedBox(
                  height: 300.h,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    itemCount: shopProducts.length,
                    itemBuilder: (context, index) {
                      final product = shopProducts[index];
                      return Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: EdgeInsets.only(right: 12.w),
                          child: ShopWidget(
                            slug: product.slug,
                            imageUrl: product.featuredImageFullUrl ?? '',
                            title: product.name ?? '',
                            points: "${product.pointsPrice ?? 0}",
                            price:
                                product.finalPrice ??
                                product.regularPrice ??
                                '0',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
