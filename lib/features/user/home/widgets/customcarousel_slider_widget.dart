import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/home/widgets/carousel_card_widget.dart';
import 'package:aarongonzales01/features/user/home/widgets/carousel_dot_indicator.dart';
import 'package:aarongonzales01/features/user/home/widgets/carousel_slider_shimmer.dart';
import 'package:aarongonzales01/features/user/profile/model/my_events_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

class CustomCarouselSlider extends StatefulWidget {
  const CustomCarouselSlider({super.key});

  @override
  State<CustomCarouselSlider> createState() => _CustomCarouselSliderState();
}

class _CustomCarouselSliderState extends State<CustomCarouselSlider> {
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    homeSliderEventListRxObj.fetchHomeSliderEventsList();
    myEventsRxObj.fetchMyEvents();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HomeSectionModel>(
      stream: homeSliderEventListRxObj.getHomeSliderEventListData,
      initialData: homeSliderEventListRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        return StreamBuilder<MyEventModel>(
          stream: myEventsRxObj.getMyEventsData,
          initialData: myEventsRxObj.dataFetcher.valueOrNull,
          builder: (context, myEventsSnapshot) {
            return ValueListenableBuilder<bool>(
              valueListenable: homeSliderEventListRxObj.isLoading,
              builder: (context, loading, child) {
                final rawEvents = snapshot.data?.data?.featuredEvents ?? [];

                final joinedSlugs = myEventsSnapshot.data?.data?.events
                        ?.map((e) => e.slug)
                        .where((s) => s != null && s.isNotEmpty)
                        .toSet() ??
                    <String>{};

                final events = rawEvents.map((e) {
                  final bool isJoined =
                      e.isJoined == true ||
                      (e.slug != null && joinedSlugs.contains(e.slug));
                  return e.copyWith(isJoined: isJoined);
                }).toList();

                if (loading && events.isEmpty) {
                  return const CarouselSliderShimmer();
                }

                if (events.isEmpty) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CarouselSliderShimmer();
                  }
                  return const SizedBox.shrink();
                }

                // Ensure currentIndex stays within bounds if list length changes
                final safeIndex = currentIndex >= events.length
                    ? (events.isEmpty ? 0 : events.length - 1)
                    : currentIndex;

                return Column(
                  children: [
                    CarouselSlider.builder(
                      itemCount: events.length,
                      itemBuilder: (context, index, realIndex) {
                        return CarouselCardWidget(
                          event: events[index],
                          isSelected: safeIndex == index,
                        );
                      },
                      options: CarouselOptions(
                        height: 280,
                        enlargeCenterPage: true,
                        viewportFraction: 0.60,
                        enableInfiniteScroll: events.length > 1,
                        autoPlay: events.length > 1,
                        autoPlayInterval: const Duration(seconds: 3),
                        autoPlayAnimationDuration:
                            const Duration(milliseconds: 800),
                        onPageChanged: (index, reason) {
                          setState(() {
                            currentIndex = index;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 15),
                    CarouselDotIndicator(
                      itemCount: events.length,
                      currentIndex: safeIndex,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
