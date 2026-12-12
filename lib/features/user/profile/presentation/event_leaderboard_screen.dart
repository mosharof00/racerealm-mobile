// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/assets_helper/app_icons.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/profile/model/user_event_leader_board_model.dart';
import 'package:aarongonzales01/features/user/profile/presentation/rank_wise_event_leaderboard_participant_screen.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

class EventLeaderboardScreen extends StatefulWidget {
  const EventLeaderboardScreen({super.key});

  @override
  State<EventLeaderboardScreen> createState() => _EventLeaderboardScreenState();
}

class _EventLeaderboardScreenState extends State<EventLeaderboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = "";
  int _selectedEventIndex = 0; // Default highlight on the first item

  @override
  void initState() {
    super.initState();
    userEventLeaderboardRxObj.fetchUserEventLeaderboard(perPage: 15);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (_searchQuery.isEmpty) {
        userEventLeaderboardRxObj.fetchUserEventLeaderboard(
          perPage: 15,
          isLoadMoreAction: true,
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildShimmerItem() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFF091115),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.04), width: 1.w),
      ),
      child: Row(
        children: [
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2830),
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Shimmer.fromColors(
              baseColor: const Color(0xFF1E2830),
              highlightColor: const Color(0xFF2E3C4A),
              child: Container(
                height: 16.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2830),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              width: 20.w,
              height: 20.w,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2830),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      separatorBuilder: (context, index) => SizedBox(height: 14.h),
      itemBuilder: (context, index) => _buildShimmerItem(),
    );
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
                    'Event Leader board',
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
            SizedBox(height: 16.h),

            // ── Search Field Container ──────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Container(
                height: 48.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF131E25), // Dark gray/teal search bg
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: Colors.white.withOpacity(0.4),
                      size: 20.sp,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search event',
                          hintStyle: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 14.sp,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = "";
                          });
                        },
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withOpacity(0.5),
                          size: 18.sp,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // ── Event Leaderboards List with StreamBuilder, Pagination & Loader ───
            Expanded(
              child: StreamBuilder<UserEventLeaderboardModel>(
                stream: userEventLeaderboardRxObj.dataFetcher.stream,
                initialData: userEventLeaderboardRxObj.dataFetcher.valueOrNull,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return _buildShimmerList();
                  }

                  final allEvents = snapshot.data?.data?.events ?? [];
                  final filteredEvents = allEvents.where((event) {
                    final title = event.title?.toLowerCase() ?? '';
                    return title.contains(_searchQuery.toLowerCase());
                  }).toList();

                  if (filteredEvents.isEmpty) {
                    return Center(
                      child: Text(
                        'No events found',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 14.sp,
                        ),
                      ),
                    );
                  }

                  final bool showBottomLoader = _searchQuery.isEmpty;
                  final int itemCount = filteredEvents.length +
                      (showBottomLoader ? 1 : 0);

                  return ListView.separated(
                    controller: _scrollController,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 15.h,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: itemCount,
                    separatorBuilder: (context, index) {
                      if (index == filteredEvents.length - 1 &&
                          !userEventLeaderboardRxObj.isLoadMore.value) {
                        return const SizedBox.shrink();
                      }
                      return SizedBox(height: 14.h);
                    },
                    itemBuilder: (context, index) {
                      // Bottom Loader widget when paginating
                      if (index == filteredEvents.length) {
                        return ValueListenableBuilder<bool>(
                          valueListenable:
                              userEventLeaderboardRxObj.isLoadMore,
                          builder: (context, isLoadMore, _) {
                            if (isLoadMore) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF266FEF),
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        );
                      }

                      final event = filteredEvents[index];
                      final eventName = event.title ?? '';
                      final isSelected = index == _selectedEventIndex;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedEventIndex = index;
                          });
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              opaque: false,
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      RankWiseEventLeaderboardParticipantScreen(
                                        title: eventName,
                                        eventSlug: event.slug ?? '',
                                      ),
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 16.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF091115),
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF266FEF)
                                  : Colors.white.withOpacity(0.04),
                              width: isSelected ? 1.5.w : 1.w,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Curved Return / Leaderboard Blue Icon wrapper
                              Container(
                                width: 38.w,
                                height: 38.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: const Color(0xFF266FEF),
                                    width: 1.5.w,
                                  ),
                                ),
                                child: SvgPicture.asset(
                                  AppIcons.arrowRight,
                                  color: const Color(0xFF266FEF),
                                  height: 20,
                                  width: 20,
                                ),
                              ),
                              SizedBox(width: 16.w),

                              // Event Title Text
                              Expanded(
                                child: Text(
                                  eventName,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              // Chevron Right Arrow
                              Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white.withOpacity(0.4),
                                size: 24.sp,
                              ),
                            ],
                          ),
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
