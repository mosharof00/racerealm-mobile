import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/home/presentation/slider_event_details_screen.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:intl/intl.dart';

class UpcomingEventsSection extends StatelessWidget {
  const UpcomingEventsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeSectionModel>(
      stream: homeSliderEventListRxObj.getHomeSliderEventListData,
      initialData: homeSliderEventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        return ValueListenableBuilder<bool>(
          valueListenable: homeSliderEventListRxObj.isLoading,
          builder: (context, loading, child) {
            final events = snapshot.data?.data?.upcomingEvents ?? [];

            if (events.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// TITLE
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "Upcoming Events",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// SUBTITLE
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/images/coin.svg',
                          height: 12,
                          width: 12,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          "Earn Points & Spend in Shop",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// CAROUSEL
                  CarouselSlider.builder(
                    itemCount: events.length,
                    itemBuilder: (context, index, realIndex) {
                      final event = events[index];
                      final startDate = event.startDate;
                      final dateStr = startDate != null
                          ? DateFormat('dd').format(startDate)
                          : "";
                      final monthStr = startDate != null
                          ? DateFormat('MMM').format(startDate)
                          : "";

                      return GestureDetector(
                        onTap: () {
                          if (event.slug != null && event.slug!.isNotEmpty) {
                            Get.to(
                              () => SliderEventDetailsScreen(
                                eventSlug: event.slug,
                              ),
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              /// IMAGE CARD
                              Stack(
                                children: [
                                  Container(
                                    height: 105,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      image: DecorationImage(
                                        image: (event.coverUrl != null &&
                                                event.coverUrl!.isNotEmpty)
                                            ? NetworkImage(event.coverUrl!)
                                            : const AssetImage(
                                                    'assets/images/placeholder.jpg')
                                                as ImageProvider,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),

                                  /// BLUR GRADIENT EFFECT AT BOTTOM
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.only(
                                        bottomLeft: Radius.circular(16),
                                        bottomRight: Radius.circular(16),
                                      ),
                                      child: Container(
                                        height: 45,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            colors: [
                                              Colors.black.withValues(alpha: 0.6),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  /// DATE TAG
                                  if (dateStr.isNotEmpty)
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xff1F2937),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              dateStr,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12,
                                              ),
                                            ),
                                            Text(
                                              monthStr,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 8,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              /// TITLE
                              Text(
                                event.title ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 8),

                              /// POINTS
                              if ((event.points ?? 0) > 0) Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  SvgPicture.asset(
                                    'assets/images/coin.svg',
                                    height: 12,
                                    width: 12,
                                    fit: BoxFit.cover,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${event.points ?? 0} pts",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    options: CarouselOptions(
                      height: 150,
                      viewportFraction: 0.32,
                      padEnds: false,
                      enableInfiniteScroll: false,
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

