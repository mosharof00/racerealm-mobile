// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/features/user/profile/model/my_events_model.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class MyEventCardWidget extends StatelessWidget {
  final Event event;

  const MyEventCardWidget({super.key, required this.event});

  String _formatDate(DateTime? startDate, DateTime? endDate) {
    if (startDate != null) {
      return DateFormat('MMMM d, yyyy').format(startDate);
    } else if (endDate != null) {
      return DateFormat('MMMM d, yyyy').format(endDate);
    }
    return 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = _formatDate(event.startDate, event.endDate);

    return GestureDetector(
      onTap: () {
        NavigationService.navigateTo(
          Routes.eventDetailScreen,
          arguments: {
            'slug': event.slug,
            'title': event.title ?? '',
            'date': formattedDate,
            'location': event.location ?? 'Virtual',
            'imageUrl': event.coverUrl ?? '',
            'ticketPrice': event.ticketPrice ?? '',
            'status': event.status ?? '',
            'totalParticipant': event.totalParticipant,
            'completeParcentage': event.completeParcentage,
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF091115),
          borderRadius: BorderRadius.circular(20.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Background image with loading/error builders
            Positioned.fill(
              child: event.coverUrl != null && event.coverUrl!.isNotEmpty
                  ? Image.network(
                      event.coverUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFF091115),
                          child: Center(
                            child: SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.w,
                                color: const Color(0xFF266FEF),
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'assets/images/cover_img.jpg',
                          fit: BoxFit.cover,
                        );
                      },
                    )
                  : Image.asset(
                      'assets/images/cover_img.jpg',
                      fit: BoxFit.cover,
                    ),
            ),

            // Gradient overlay for text legibility
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.85),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
            ),

            // Event Info Overlay text
            Positioned(
              bottom: 16.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          event.location ?? 'Virtual',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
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
      ),
    );
  }
}
