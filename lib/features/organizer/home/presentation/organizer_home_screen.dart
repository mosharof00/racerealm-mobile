import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_save_button.dart';
import 'package:aarongonzales01/features/organizer/home/widgets/home_stat_card_widget.dart';
import 'package:aarongonzales01/features/organizer/home/widgets/organiser_home_header_widget.dart';
import 'package:aarongonzales01/features/organizer/home/widgets/recent_event_card_widget.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:aarongonzales01/features/organizer/home/model/event_list_model.dart';
import 'package:aarongonzales01/helpers/dateuitl.dart';
import 'package:aarongonzales01/features/organizer/home/model/statistics_model.dart';

import '../../race timer/offline/timing_journal.dart';
import '../../race timer/offline/timing_session.dart';
import '../../race timer/offline/timing_plan.dart';
import '../../race timer/presentation/prepared_timing_screen.dart';

class OrganizerHomeScreen extends StatefulWidget {
  const OrganizerHomeScreen({super.key});

  @override
  State<OrganizerHomeScreen> createState() => _OrganizerHomeScreenState();
}

class _OrganizerHomeScreenState extends State<OrganizerHomeScreen> {
  @override
  void initState() {
    super.initState();
    eventListRxObj.fetchEventList();
    getUserInfoRxObj.fetchUserInfo();
    statisticsRxObj.fetchStatistics();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF061115),
        appBar: OrganiserHomeHeaderWidget(
          onTap: () {
            NavigationService.navigateTo(Routes.organiserProfileScreen);
          },
          onTapNotification: () {
            NavigationService.navigateTo(Routes.notificationOrganizerScreen);
          },
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Grid for stats
                    StreamBuilder<StatisticsModel>(
                      stream: statisticsRxObj.getStatisticsData,
                      builder: (context, snapshot) {
                        final statsData = snapshot.data?.data;
                        final totalEvents =
                            statsData?.totalEvents?.toString() ?? "0";
                        final totalParticipants =
                            statsData?.totalParticipants?.toString() ?? "0";
                        final totalRevenue = statsData?.totalRevenue ?? "0";
                        final totalSell = statsData?.totalSell ?? "0";

                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: HomeStatCardWidget(
                                    title: "Total Events",
                                    value: totalEvents,
                                    icon: Icons.calendar_today_outlined,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: HomeStatCardWidget(
                                    title: "Participants",
                                    value: totalParticipants,
                                    icon: Icons.people_outline,
                                  ),
                                ),
                              ],
                            ),
                            UIHelper.verticalSpace(12),
                            Row(
                              children: [
                                Expanded(
                                  child: HomeStatCardWidget(
                                    title: "Total Revenue",
                                    value: totalRevenue,
                                    icon: Icons.attach_money,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: HomeStatCardWidget(
                                    title: "Total Sell",
                                    value: totalSell,
                                    icon: Icons.trending_up,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    UIHelper.verticalSpace(32),

                    // Recent Events Section Header
                    StreamBuilder<EventListModel>(
                      stream: eventListRxObj.getEventListData,
                      builder: (context, snapshot) {
                        final events = snapshot.data?.data?.events ?? [];
                        final showSeeAll = events.length > 3;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Recent Events",
                                  style: TextFontStyle.textStyle14InterW500
                                      .copyWith(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                if (showSeeAll)
                                  GestureDetector(
                                    onTap: () {
                                      NavigationService.navigateTo(
                                        Routes.allRecentEventsScreen,
                                      );
                                    },
                                    child: Text(
                                      "See all",
                                      style: TextFontStyle.textStyle14InterW400
                                          .copyWith(
                                            color: AppColor.cFFFFFF,
                                            fontSize: 12.sp,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: AppColor.cFFFFFF,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            ValueListenableBuilder<bool>(
                              valueListenable: eventListRxObj.isLoading,
                              builder: (context, isLoading, child) {
                                if (isLoading) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 40.h,
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppColor.c2196F3,
                                      ),
                                    ),
                                  );
                                }

                                if (events.isEmpty) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 40.h,
                                    ),
                                    child: Center(
                                      child: Text(
                                        "No events found",
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.6,
                                          ),
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: events.length > 4
                                      ? 4
                                      : events.length,
                                  padding: EdgeInsets.zero,
                                  itemBuilder: (context, index) {
                                    final event = events[index];

                                    String getStatus(Event ev) {
                                      final s = ev.status ?? "";
                                      if (s.isEmpty) return "";
                                      return s[0].toUpperCase() +
                                          s.substring(1).toLowerCase();
                                    }

                                    String getRevenue(Event ev) {
                                      final priceVal = ev.ticketPrice;
                                      if (priceVal == null) return "\$0";
                                      final double? price = double.tryParse(
                                        priceVal.toString(),
                                      );
                                      if (price == null) return "\$0";
                                      final int participants =
                                          ev.totalParticipant ?? 0;
                                      final revenue = price * participants;
                                      if (revenue == revenue.roundToDouble()) {
                                        return "\$${revenue.toInt()}";
                                      } else {
                                        return "\$${revenue.toStringAsFixed(2)}";
                                      }
                                    }

                                    String getFormattedDate(Event ev) {
                                      if (ev.startDate == null) return "";
                                      return DateFormatedUtils.getFormatedDate(
                                        ev.startDate!,
                                        "d MMM",
                                      );
                                    }

                                    return RecentEventCardWidget(
                                      onTap: () {
                                        NavigationService.navigateTo(
                                          Routes.detailsAndPublishScreen,
                                          arguments: event.slug,
                                        );
                                      },
                                      title: event.title ?? "Untitled Event",
                                      status: getStatus(event),
                                      date: getFormattedDate(event),
                                      participants:
                                          (event.totalParticipant ?? 0)
                                              .toString(),
                                      revenue: getRevenue(event),
                                      onDeleteTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor: Color(0xFF0F1B2A),
                                            title: Text(
                                              "Delete Event",
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            content: Text(
                                              "Are you sure you want to delete this event?",
                                              style: TextStyle(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx),
                                                child: Text("Cancel"),
                                              ),
                                              TextButton(
                                                onPressed: () async {
                                                  Navigator.pop(ctx);
                                                  final success =
                                                      await eventDeleteRxObj
                                                          .deleteEventRx(
                                                            event.slug!,
                                                          );
                                                  if (success) {
                                                    eventListRxObj
                                                        .fetchEventList();
                                                  }
                                                },
                                                child: Text(
                                                  "Delete",
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: CustomSaveButton(
                onCall: _openRaceTimer,
                btnText: "Race Timer",
                btnColor: AppColor.c2196F3,
              ),
            ),
            UIHelper.verticalSpace(120.h),
          ],
        ),
      ),
    );
  }

  Future<void> _openRaceTimer() async {
    final owner = currentTimingOwner();
    if (owner == null) return;

    List<TimingSession> sessions;
    List<TimingPlan> plans;
    try {
      final journal = TimingJournal.instance;
      sessions = await journal.recoverableSessions(owner);
      plans = (await journal.timingPlans(owner))
          .where(
            (plan) => !sessions.any((session) => session.runKey == plan.runKey),
          )
          .toList();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open saved races. Try again.'),
          ),
        );
      }
      return;
    }
    if (!mounted || currentTimingOwner() != owner) return;
    if (sessions.isEmpty && plans.isEmpty) {
      _showRaceTimerDialog(context);
      return;
    }

    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Race Timer'),
        children: [
          for (final session in sessions)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, session.runKey),
              child: Text(
                '${session.endedAtMs == null ? 'Resume' : 'Review'} ${session.eventTitle}',
              ),
            ),
          for (final plan in plans)
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.pop(dialogContext, 'plan:${plan.runKey}'),
              child: Text('Prepared: ${plan.eventTitle}'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialogContext, ''),
            child: const Text('Choose another event'),
          ),
        ],
      ),
    );
    if (!mounted || choice == null || currentTimingOwner() != owner) return;
    if (choice.isEmpty) {
      _showRaceTimerDialog(context);
    } else if (choice.startsWith('plan:')) {
      final plan = plans.firstWhere((plan) => 'plan:${plan.runKey}' == choice);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PreparedTimingScreen(plan: plan),
        ),
      );
    } else {
      NavigationService.navigateTo(
        Routes.allRecersRecordScreen,
        arguments: sessions.firstWhere((session) => session.runKey == choice),
      );
    }
  }

  void _showRaceTimerDialog(BuildContext context) {
    Event? selectedEvent;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 24.w), // Balance the row
                        Text(
                          "Race Timer",
                          style: TextFontStyle.textStyle16InterW600,
                        ),
                        GestureDetector(
                          onTap: () => NavigationService.goBack(),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Text(
                      "Select Event",
                      style: TextFontStyle.textStyle14InterW500,
                    ),
                    SizedBox(height: 8.h),
                    StreamBuilder<EventListModel>(
                      stream: eventListRxObj.getEventListData,
                      builder: (context, snapshot) {
                        final events = snapshot.data?.data?.events ?? [];

                        if (events.isNotEmpty &&
                            (selectedEvent == null ||
                                !events.any(
                                  (e) => e.slug == selectedEvent?.slug,
                                ))) {
                          selectedEvent = events.first;
                        }

                        return Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppColor.c4B5563),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<Event>(
                              isExpanded: true,
                              dropdownColor: const Color(0xFF111827),
                              value:
                                  events.any(
                                    (e) => e.slug == selectedEvent?.slug,
                                  )
                                  ? selectedEvent
                                  : null,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.white,
                              ),
                              items: events.map((Event event) {
                                return DropdownMenuItem<Event>(
                                  value: event,
                                  child: Text(
                                    event.title ?? "",
                                    style: TextFontStyle.textStyle14InterW400
                                        .copyWith(color: Colors.white),
                                  ),
                                );
                              }).toList(),
                              onChanged: (Event? newValue) {
                                if (newValue != null) {
                                  setDialogState(() {
                                    selectedEvent = newValue;
                                  });
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 32.h),
                    CustomSaveButton(
                      onCall: () {
                        final slug = selectedEvent?.slug;
                        if (slug == null) return;

                        Navigator.of(context).pop();
                        NavigationService.navigateTo(
                          Routes.allRecersScreen,
                          arguments: slug,
                        );
                      },
                      btnText: "Next",
                      btnColor: AppColor.c2196F3,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
