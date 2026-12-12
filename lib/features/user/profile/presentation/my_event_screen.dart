// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/profile/model/my_events_model.dart';
import 'package:aarongonzales01/features/user/profile/widgets/my_event_card_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/my_event_tab_bar_widget.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class MyEventScreen extends StatefulWidget {
  const MyEventScreen({super.key});

  @override
  State<MyEventScreen> createState() => _MyEventScreenState();
}

class _MyEventScreenState extends State<MyEventScreen> {
  int _selectedTabIndex = 0; // 0 for All, 1 for Ongoing, 2 for Completed

  @override
  void initState() {
    super.initState();
    myEventsRxObj.fetchMyEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header (Back Button + Centered Title) ──────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  Text(
                    'My Events',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 44.w),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // ── Main Content Stream & Loading Builder ──────────────────
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: myEventsRxObj.isLoading,
                builder: (context, isLoading, _) {
                  return StreamBuilder<MyEventModel>(
                    stream: myEventsRxObj.getMyEventsData,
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
                                'Failed to load events',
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
                                onPressed: () => myEventsRxObj.fetchMyEvents(),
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

                      final allEvents = snapshot.data?.data?.events ?? [];
                      final ongoingEvents = allEvents.where((e) {
                        final s = (e.status ?? '')
                            .toLowerCase()
                            .replaceAll(' ', '_')
                            .replaceAll('-', '_');
                        return s == 'in_progress' || s == 'ongoing';
                      }).toList();

                      final completedEvents = allEvents.where((e) {
                        final s = (e.status ?? '').toLowerCase();
                        return s == 'completed';
                      }).toList();

                      List<Event> filteredEvents;
                      if (_selectedTabIndex == 1) {
                        filteredEvents = ongoingEvents;
                      } else if (_selectedTabIndex == 2) {
                        filteredEvents = completedEvents;
                      } else {
                        filteredEvents = allEvents;
                      }

                      return RefreshIndicator(
                        color: const Color(0xFF266FEF),
                        backgroundColor: const Color(0xFF091115),
                        onRefresh: () async => myEventsRxObj.fetchMyEvents(),
                        child: Column(
                          children: [
                            MyEventTabBarWidget(
                              selectedIndex: _selectedTabIndex,
                              allCount: allEvents.length,
                              ongoingCount: ongoingEvents.length,
                              completedCount: completedEvents.length,
                              onTabSelected: (index) {
                                setState(() => _selectedTabIndex = index);
                              },
                            ),
                            SizedBox(height: 24.h),
                            Expanded(
                              child: filteredEvents.isEmpty
                                  ? Center(
                                      child: SingleChildScrollView(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        child: Text(
                                          'No events found',
                                          style: GoogleFonts.inter(
                                            color:
                                                Colors.white.withOpacity(0.5),
                                            fontSize: 15.sp,
                                          ),
                                        ),
                                      ),
                                    )
                                  : GridView.builder(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20.w,
                                        vertical: 4.h,
                                      ),
                                      physics:
                                          const AlwaysScrollableScrollPhysics(
                                        parent: BouncingScrollPhysics(),
                                      ),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 14.w,
                                        mainAxisSpacing: 14.h,
                                        childAspectRatio: 0.82,
                                      ),
                                      itemCount: filteredEvents.length,
                                      itemBuilder: (context, index) {
                                        return MyEventCardWidget(
                                          event: filteredEvents[index],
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
