import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/home/presentation/slider_event_details_screen.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SuggestedForYouCustomWidget extends StatelessWidget {
  const SuggestedForYouCustomWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeSectionModel>(
      stream: homeSliderEventListRxObj.getHomeSliderEventListData,
      initialData: homeSliderEventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        return ValueListenableBuilder<bool>(
          valueListenable: homeSliderEventListRxObj.isLoading,
          builder: (context, loading, child) {
            final suggestions = snapshot.data?.data?.suggestedForYou ?? [];

            if (suggestions.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// TITLE
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Text(
                      "Suggested For You",
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        fontSize: 20.sp,
                        color: AppColor.cFFFFFF,
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// LIST
                  SizedBox(
                    height: 180.h,
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      scrollDirection: Axis.horizontal,
                      itemCount: suggestions.length,
                      separatorBuilder: (context, index) =>
                          SizedBox(width: 16.w),
                      itemBuilder: (context, index) {
                        final suggestion = suggestions[index];
                        return GestureDetector(
                          onTap: () {
                            if (suggestion.slug != null &&
                                suggestion.slug!.isNotEmpty) {
                              Get.to(
                                () => SliderEventDetailsScreen(
                                  eventSlug: suggestion.slug,
                                ),
                              );
                            }
                          },
                          child: _SuggestionCard(suggestion: suggestion),
                        );
                      },
                    ),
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

class _SuggestionCard extends StatelessWidget {
  final SuggestedForYou suggestion;

  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final double progress = ((suggestion.progressPercentage ?? 0) / 100.0)
        .clamp(0.0, 1.0);

    return Container(
      width: 180.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        image: DecorationImage(
          image: (suggestion.coverUrl != null &&
                  suggestion.coverUrl!.isNotEmpty)
              ? NetworkImage(suggestion.coverUrl!)
              : const AssetImage('assets/images/suggested_for_you_img.png')
                  as ImageProvider,
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          /// GRADIENT OVERLAY
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.8),
                  ],
                  stops: const [0.4, 1.0],
                ),
              ),
            ),
          ),

          /// CONTENT
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.title ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextFontStyle.textStyle16InterW600.copyWith(
                    fontSize: 18.sp,
                    color: AppColor.cFFFFFF,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "${suggestion.progressPercentage ?? 0}% of spots taken",
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    fontSize: 12.sp,
                    color: AppColor.cD5D6D6,
                  ),
                ),
                SizedBox(height: 12.h),

                /// PROGRESS BAR
                Stack(
                  children: [
                    Container(
                      height: 8.h,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        height: 8.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2196F3),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
