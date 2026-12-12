// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/profile/model/my_event_details_model.dart';
import 'package:aarongonzales01/features/user/profile/widgets/event_detail_error_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/event_detail_header_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/event_detail_info_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/event_detail_stats_widget.dart';
// import 'package:aarongonzales01/features/user/profile/widgets/event_detail_submit_button.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class EventDetailScreen extends StatefulWidget {
  final Map<String, dynamic> event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() {
    final slug =
        widget.event['slug'] ??
        widget.event['eventSlug'] ??
        widget.event['id']?.toString() ??
        '';
    if (slug.isNotEmpty) {
      myEventDetailsRxObj.fetchMyEventDetails(slug);
    }
  }

  String _formatDistance(String? metersStr) {
    if (metersStr == null || metersStr.isEmpty) {
      return widget.event['distance'] ?? 'N/A';
    }
    final meters = double.tryParse(metersStr);
    if (meters != null) {
      if (meters >= 1000) {
        final km = meters / 1000;
        return '${km.toStringAsFixed(km == km.roundToDouble() ? 0 : 1)} km';
      }
      return '${meters.toInt()} m';
    }
    return metersStr;
  }

  String _formatStartDate(dynamic rawStartDate) {
    final dateValue =
        rawStartDate ??
        widget.event['startDate'] ??
        widget.event['start_date'] ??
        widget.event['date'];

    if (dateValue is DateTime) {
      return DateFormat('MMMM d, yyyy').format(dateValue);
    }
    if (dateValue is String && dateValue.isNotEmpty) {
      try {
        return DateFormat('MMMM d, yyyy').format(DateTime.parse(dateValue));
      } catch (_) {
        return dateValue;
      }
    }
    return 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      body: ValueListenableBuilder<bool>(
        valueListenable: myEventDetailsRxObj.isLoading,
        builder: (context, isLoading, _) {
          return StreamBuilder<MyEventDetailsModel>(
            stream: myEventDetailsRxObj.getMyEventDetailsData,
            builder: (context, snapshot) {
              if (isLoading && !snapshot.hasData) {
                return Stack(
                  children: [
                    const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF266FEF),
                      ),
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 10.h,
                      left: 20.w,
                      child: const CustomBackButton(),
                    ),
                  ],
                );
              }

              if (snapshot.hasError && !snapshot.hasData) {
                return EventDetailErrorWidget(onRetry: _fetchDetails);
              }

              final data = snapshot.data?.data;
              final String title =
                  data?.title ?? widget.event['title'] ?? '5K City Run';
              final String date = _formatStartDate(data?.startDate);
              final String location =
                  data?.locationName ?? widget.event['location'] ?? 'Virtual';
              final String imageUrl =
                  (data?.coverUrl != null &&
                      data!.coverUrl.toString().isNotEmpty)
                  ? data.coverUrl.toString()
                  : (widget.event['imageUrl'] ??
                        'https://images.unsplash.com/photo-1501555088652-021faa106b9b?q=80&w=600&auto=format&fit=crop');
              final String distance = _formatDistance(data?.distanceMeters);
              final String category =
                  data?.category?.name ??
                  data?.type ??
                  widget.event['timeLimit'] ??
                  'Running';
              final String participants =
                  (data?.totalParticipant ?? widget.event['totalParticipant'])
                      ?.toString() ??
                  widget.event['participants']?.toString() ??
                  '0';
              final String about =
                  data?.description ??
                  widget.event['about'] ??
                  'Complete a run at your own pace, anywhere in your city!';

              return RefreshIndicator(
                color: const Color(0xFF266FEF),
                backgroundColor: const Color(0xFF091115),
                onRefresh: () async => _fetchDetails(),
                child: SingleChildScrollView(
                  // physics: const AlwaysScrollableScrollPhysics(
                  //   parent: BouncingScrollPhysics(),
                  // ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EventDetailHeaderWidget(imageUrl: imageUrl),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 20.h,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            EventDetailInfoWidget(
                              title: title,
                              date: date,
                              location: location,
                              about: about,
                            ),
                            SizedBox(height: 28.h),
                            EventDetailStatsWidget(
                              distance: distance,
                              category: category,
                              participants: participants,
                            ),
                            SizedBox(height: 36.h),
                            // const EventDetailSubmitButton(),
                            SizedBox(height: 24.h),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
