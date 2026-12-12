import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/home/presentation/next_adventure_screen.dart';
import 'package:aarongonzales01/features/user/home/widgets/adventure_card.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';

class NextAdventureCustomWidget extends StatelessWidget {
  const NextAdventureCustomWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeSectionModel>(
      stream: homeSliderEventListRxObj.getHomeSliderEventListData,
      initialData: homeSliderEventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        return ValueListenableBuilder<bool>(
          valueListenable: homeSliderEventListRxObj.isLoading,
          builder: (context, loading, child) {
            final adventures = snapshot.data?.data?.nextAdventures ?? [];

            if (adventures.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Find Your Next Adventure",
                        style: TextFontStyle.textStyle16InterW600.copyWith(
                          fontSize: 20.sp,
                          color: AppColor.cFFFFFF,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Get.to(() => const NextAdventureScreen());
                        },
                        child: Text(
                          "See all",
                          style: TextFontStyle.textStyle14InterW400.copyWith(
                            color: AppColor.cFFFFFF,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  /// GRID
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: adventures.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 24.h,
                      childAspectRatio: 0.72,
                    ),
                    itemBuilder: (context, index) {
                      final adventure = adventures[index];
                      return AdventureCard(adventure: adventure);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

