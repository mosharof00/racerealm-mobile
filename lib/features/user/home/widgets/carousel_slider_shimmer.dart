// ignore_for_file: deprecated_member_use

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CarouselSliderShimmer extends StatefulWidget {
  const CarouselSliderShimmer({super.key});

  @override
  State<CarouselSliderShimmer> createState() => _CarouselSliderShimmerState();
}

class _CarouselSliderShimmerState extends State<CarouselSliderShimmer> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: 3,
          itemBuilder: (context, index, realIndex) {
            final bool isSelected = currentIndex == index;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              margin: EdgeInsets.symmetric(vertical: isSelected ? 0 : 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isSelected ? Colors.blueAccent : Colors.transparent,
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    /// Base Background Shimmer
                    Shimmer.fromColors(
                      baseColor: const Color(0xFF13222E),
                      highlightColor: const Color(0xFF264157),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: const Color(0xFF13222E),
                      ),
                    ),

                    /// Overlay Gradient
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(.85),
                          ],
                        ),
                      ),
                    ),

                    /// Top Right Price Badge Placeholder
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Shimmer.fromColors(
                        baseColor: const Color(0xFF1F3547),
                        highlightColor: const Color(0xFF335570),
                        child: Container(
                          height: 22,
                          width: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),

                    /// Content Placeholders (Title, Location, Button)
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Shimmer.fromColors(
                        baseColor: const Color(0xFF1F3547),
                        highlightColor: const Color(0xFF335570),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 20,
                              width: 140,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  height: 14,
                                  width: 14,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  height: 12,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              height: 32,
                              width: 80,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(40),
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
          },
          options: CarouselOptions(
            height: 280,
            initialPage: 0,
            enlargeCenterPage: true,
            viewportFraction: 0.60,
            enableInfiniteScroll: true,
            autoPlay: false,
            onPageChanged: (index, reason) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: currentIndex == index ? 10 : 8,
              height: currentIndex == index ? 10 : 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: currentIndex == index ? Colors.white : Colors.white38,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
