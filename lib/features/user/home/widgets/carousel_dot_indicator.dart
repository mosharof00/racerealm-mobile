import 'dart:math';
import 'package:flutter/material.dart';

class CarouselDotIndicator extends StatelessWidget {
  final int itemCount;
  final int currentIndex;
  final int maxDots;

  const CarouselDotIndicator({
    super.key,
    required this.itemCount,
    required this.currentIndex,
    this.maxDots = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SizedBox.shrink();

    final int displayCount = min(itemCount, maxDots);
    final int activeIndex = displayCount > 0 ? currentIndex % displayCount : 0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        displayCount,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: activeIndex == index ? 10 : 8,
          height: activeIndex == index ? 10 : 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activeIndex == index ? Colors.white : Colors.white38,
          ),
        ),
      ),
    );
  }
}
