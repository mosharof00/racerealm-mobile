// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/activity_summary/model/activity_summary_model.dart';
import 'package:aarongonzales01/features/user/activity_summary/widgets/activity_summary_card_widget.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ActivitySummaryScreen extends StatefulWidget {
  const ActivitySummaryScreen({super.key});

  @override
  State<ActivitySummaryScreen> createState() => _ActivitySummaryScreenState();
}

class _ActivitySummaryScreenState extends State<ActivitySummaryScreen> {
  @override
  void initState() {
    super.initState();
    activitySummaryRxObj.fetchActivitySummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115), // Deep premium background color
      body: SafeArea(
        child: Column(
          children: [
            // ── Header (Back Button + Centered Title) ──────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const CustomBackButton(),
                  Text(
                    'Activity Summary',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 44.w), // Spacer to balance back button
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // ── Main Content Stream & Loading Builder ──────────────────
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: activitySummaryRxObj.isLoading,
                builder: (context, isLoading, _) {
                  return StreamBuilder<ActivitySummaryModel>(
                    stream: activitySummaryRxObj.getActivitySummaryData,
                    builder: (context, snapshot) {
                      if (isLoading && !snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF266FEF),
                          ),
                        );
                      }

                      if (snapshot.hasError && !snapshot.hasData) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Failed to load activity summary',
                                style: GoogleFonts.inter(
                                  color: Colors.white70,
                                  fontSize: 16.sp,
                                ),
                              ),
                              SizedBox(height: 12.h),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF266FEF),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                                onPressed: () =>
                                    activitySummaryRxObj.fetchActivitySummary(),
                                child: Text(
                                  'Retry',
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final data = snapshot.data?.data;
                      final daily = data?.daily;
                      final weekly = data?.weekly;
                      final monthly = data?.monthly;

                      final summaries = [
                        {
                          'title': daily?.title ?? 'Daily Miles',
                          'valueText':
                              '${daily?.currentDistanceKm ?? '0'} / ${daily?.targetDistanceKm ?? '0'} km',
                          'progress': ((daily?.percentage ?? 0) / 100.0)
                              .clamp(0.0, 1.0),
                          'percentageText':
                              '${daily?.percentage ?? 0}% Complete',
                        },
                        {
                          'title': weekly?.title ?? 'Weekly Miles',
                          'valueText':
                              '${weekly?.currentDistanceKm ?? '0'} / ${weekly?.targetDistanceKm ?? '0'} km',
                          'progress': ((weekly?.percentage ?? 0) / 100.0)
                              .clamp(0.0, 1.0),
                          'percentageText':
                              '${weekly?.percentage ?? 0}% Complete',
                        },
                        {
                          'title': monthly?.title ?? 'Monthly Miles',
                          'valueText':
                              '${monthly?.currentDistanceKm ?? '0'} / ${monthly?.targetDistanceKm ?? '0'} km',
                          'progress': ((monthly?.percentage ?? 0) / 100.0)
                              .clamp(0.0, 1.0),
                          'percentageText':
                              '${monthly?.percentage ?? 0}% Complete',
                        },
                      ];

                      return RefreshIndicator(
                        color: const Color(0xFF266FEF),
                        backgroundColor: const Color(0xFF091115),
                        onRefresh: () async =>
                            activitySummaryRxObj.fetchActivitySummary(),
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          itemCount: summaries.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 16.h),
                          itemBuilder: (context, index) {
                            final summary = summaries[index];
                            return ActivitySummaryCardWidget(
                              title: summary['title'] as String,
                              valueText: summary['valueText'] as String,
                              progress: summary['progress'] as double,
                              percentageText:
                                  summary['percentageText'] as String,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}