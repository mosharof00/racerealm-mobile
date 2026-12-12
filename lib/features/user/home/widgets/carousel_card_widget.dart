// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CarouselCardWidget extends StatelessWidget {
  final FeaturedEvent event;
  final bool isSelected;

  const CarouselCardWidget({
    super.key,
    required this.event,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (event.slug != null && event.slug!.isNotEmpty) {
          await NavigationService.navigateTo(
            Routes.sliderEventDetailsScreen,
            arguments: event.slug,
          );
          homeSliderEventListRxObj.fetchHomeSliderEventsList();
        }
      },
      child: AnimatedContainer(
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
              /// IMAGE
              event.coverUrl != null && event.coverUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: event.coverUrl!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => Shimmer.fromColors(
                        baseColor: const Color(0xFF13222E),
                        highlightColor: const Color(0xFF264157),
                        child: Container(
                          width: double.infinity,
                          height: double.infinity,
                          color: const Color(0xFF13222E),
                        ),
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        'assets/images/placeholder.jpg',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    )
                  : Image.asset(
                      'assets/images/placeholder.jpg',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),

              /// OVERLAY
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(.85)],
                  ),
                ),
              ),

              /// PRICE BADGE (Top Right)
              Positioned(
                top: 14,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _getPriceText(event.price),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              /// CONTENT
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      event.title ?? "",
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/location_icon.png',
                          height: 14,
                          width: 14,
                          fit: BoxFit.cover,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            event.locationName ?? "Location not specified",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    /// Join Now / Show Event Button
                    GestureDetector(
                      onTap: () async {
                        if (event.slug != null && event.slug!.isNotEmpty) {
                          await NavigationService.navigateTo(
                            Routes.sliderEventDetailsScreen,
                            arguments: event.slug,
                          );
                          homeSliderEventListRxObj.fetchHomeSliderEventsList();
                          myEventsRxObj.fetchMyEvents();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xff2490FF),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: Text(
                          event.isJoined == true ? "Show Event" : "Join Now",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getPriceText(String? price) {
    if (price == null || price.trim().isEmpty) {
      return "Free";
    }
    final trimmed = price.trim();
    final cleaned = trimmed.replaceAll('\$', '').trim();
    final numVal = double.tryParse(cleaned);

    if (numVal != null) {
      if (numVal == 0) {
        return "Free";
      }
      return '\$$cleaned';
    }

    if (trimmed == "00" || trimmed == "0" || trimmed.toLowerCase() == "free") {
      return "Free";
    }

    return trimmed.startsWith('\$') ? trimmed : '\$$trimmed';
  }
}
