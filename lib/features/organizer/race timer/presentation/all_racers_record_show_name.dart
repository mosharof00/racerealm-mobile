import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/container_widgets.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/live_result_list_item.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/racer_grid_card.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/model/race_status_model.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllRacersRecordShowName extends StatefulWidget {
  final String? eventSlug;
  const AllRacersRecordShowName({super.key, this.eventSlug});

  @override
  State<AllRacersRecordShowName> createState() =>
      _AllRacersRecordShowNameState();
}

class _AllRacersRecordShowNameState extends State<AllRacersRecordShowName> {
  int _selectedTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool _isInit = true;
  String? _eventSlug;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final slug =
          widget.eventSlug ??
          (ModalRoute.of(context)?.settings.arguments as String?);
      _eventSlug = slug;
      _isInit = false;
      if (slug != null && slug.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) raceStatusRxObj.fetchRaceStatus(slug);
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  RacerStatus _parseRacerStatus(String? status) {
    if (status == null) return RacerStatus.notRecorded;
    switch (status.toLowerCase()) {
      case 'finished':
        return RacerStatus.finished;
      case 'dnf':
        return RacerStatus.dnf;
      case 'dns':
        return RacerStatus.dns;
      default:
        return RacerStatus.notRecorded;
    }
  }

  String _formatTime(int? seconds) {
    if (seconds == null) return "--:--:--";
    int hrs = seconds ~/ 3600;
    int mins = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    return "${hrs.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  Widget _buildTab(int index, String title) {
    bool isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? AppColor.c2196F3 : Colors.transparent,
              width: 2.h,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextFontStyle.textStyle14InterW500.copyWith(
            color: isSelected ? Colors.white : AppColor.cD5D6D6,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextFontStyle.textStyle14InterW400.copyWith(
            color: AppColor.cD5D6D6,
            fontSize: 12.sp,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.blackColor,
      appBar: ProfileAppBar(
        title: "All Racers",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: StreamBuilder<RaceStatusModel>(
        stream: raceStatusRxObj.getRaceStatusData,
        builder: (context, snapshot) {
          final result = snapshot.data;
          final data = result?.eventSlug == _eventSlug ? result?.data : null;
          final summary = data?.summary;
          final apiParticipants = data?.participants ?? [];

          final int inProgressCount =
              summary?.inProgress ??
              apiParticipants
                  .where((p) =>
                      p.raceStatus?.toLowerCase() == 'in_progress' ||
                      p.raceStatus?.toLowerCase() == 'in progress')
                  .length;
          final int finishedCount =
              summary?.finished ??
              apiParticipants
                  .where((p) => p.raceStatus?.toLowerCase() == 'finished')
                  .length;
          final int dnfCount =
              summary?.dnf ??
              apiParticipants
                  .where((p) => p.raceStatus?.toLowerCase() == 'dnf')
                  .length;
          final int dnsCount =
              summary?.dns ??
              apiParticipants
                  .where((p) => p.raceStatus?.toLowerCase() == 'dns')
                  .length;

          final displayedParticipants = apiParticipants.where((p) {
            if (_selectedTabIndex == 0 &&
                p.raceStatus?.toLowerCase() != 'in_progress' &&
                p.raceStatus?.toLowerCase() != 'in progress') {
              return false;
            }
            if (_selectedTabIndex == 1 &&
                p.raceStatus?.toLowerCase() != 'finished') {
              return false;
            }
            if (_selectedTabIndex == 2 &&
                p.raceStatus?.toLowerCase() != 'dnf') {
              return false;
            }
            if (_selectedTabIndex == 3 &&
                p.raceStatus?.toLowerCase() != 'dns') {
              return false;
            }
            if (_searchQuery.isNotEmpty) {
              final name = (p.name ?? "").toLowerCase();
              final bib = (p.bibNumber ?? "").toLowerCase();
              if (!name.contains(_searchQuery) && !bib.contains(_searchQuery)) {
                return false;
              }
            }
            return true;
          }).toList();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    top: 10.h,
                    bottom: 100.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timer
                      Center(
                        child: Container(
                          width: 200.w,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          decoration: BoxDecoration(
                            color: AppColor.c2196F3,
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "00: 12: 45",
                                style: TextFontStyle.textStyle24RobotoW600
                                    .copyWith(color: Colors.white),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                "Race in Progress",
                                style: TextFontStyle.textStyle14InterW400
                                    .copyWith(
                                      color: Colors.white,
                                      fontSize: 12.sp,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      UIHelper.verticalSpace(20),

                      // Search Field
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val.toLowerCase().trim();
                            });
                          },
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Search racer",
                            hintStyle: TextFontStyle.textStyle14InterW400
                                .copyWith(color: AppColor.c707171),
                            prefixIcon: const Icon(
                              Icons.search,
                              color: AppColor.c707171,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 14.h,
                            ),
                          ),
                        ),
                      ),
                      UIHelper.verticalSpace(20),

                      // Tabs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildTab(0, "In Progress ($inProgressCount)"),
                          _buildTab(1, "Finished ($finishedCount)"),
                          _buildTab(2, "DNF($dnfCount)"),
                          _buildTab(3, "DNS($dnsCount)"),
                        ],
                      ),
                      UIHelper.verticalSpace(16),

                      // Racers Grid
                      ValueListenableBuilder<bool>(
                        valueListenable: raceStatusRxObj.isLoading,
                        builder: (context, isLoading, child) {
                          if (isLoading) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.c2196F3,
                                ),
                              ),
                            );
                          }

                          if (displayedParticipants.isEmpty) {
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 40.h),
                              child: Center(
                                child: Text(
                                  "No racers found",
                                  style: TextFontStyle.textStyle14InterW400
                                      .copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                ),
                              ),
                            );
                          }

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemCount: displayedParticipants.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  crossAxisSpacing: 8.w,
                                  mainAxisSpacing: 8.h,
                                  childAspectRatio: 0.90,
                                ),
                            itemBuilder: (context, index) {
                              final racer = displayedParticipants[index];
                              final racerStatus = _parseRacerStatus(
                                racer.raceStatus,
                              );
                              return RacerGridCard(
                                bib: racer.bibNumber ?? "",
                                name: racer.name ?? "",
                                status: racerStatus,
                                showBib: false,
                              );
                            },
                          );
                        },
                      ),

                      // Legend
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildLegendItem(
                              const Color(0xFF4CAF50),
                              "Finished",
                            ),
                            _buildLegendItem(const Color(0xFF9C6A14), "DNF"),
                            _buildLegendItem(const Color(0xFF5E35B1), "DNS"),
                            _buildLegendItem(
                              const Color(0xFF2A2E3D),
                              "Not Recorded",
                            ),
                          ],
                        ),
                      ),
                      UIHelper.verticalSpace(24),

                      // Live Results Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Live result",
                            style: TextFontStyle.textStyle16InterW600,
                          ),
                          Text(
                            "See all",
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: Colors.white,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(12),

                      // Live Results List
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(color: const Color(0xFF1E293B)),
                        ),
                        child: Column(
                          children: [
                            // List Header
                            Container(
                              color: const Color(0xFF1E3A5F),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      "Bib",
                                      style: TextFontStyle.textStyle14InterW500,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      "Name",
                                      style: TextFontStyle.textStyle14InterW500,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: Center(
                                      child: Text(
                                        "Time",
                                        style:
                                            TextFontStyle.textStyle14InterW500,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16.w),
                                  Text(
                                    "Action",
                                    style: TextFontStyle.textStyle14InterW500,
                                  ),
                                ],
                              ),
                            ),
                            Builder(
                              builder: (context) {
                                final liveParticipants = apiParticipants
                                    .where(
                                      (p) =>
                                          p.recordedTime != null ||
                                          p.raceStatus?.toLowerCase() ==
                                              'finished',
                                    )
                                    .toList();

                                if (liveParticipants.isEmpty) {
                                  return Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 16.h,
                                    ),
                                    child: Text(
                                      "No live results available",
                                      style: TextFontStyle.textStyle14InterW400
                                          .copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.6,
                                            ),
                                          ),
                                    ),
                                  );
                                }

                                return ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  itemCount: liveParticipants.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(
                                        color: Color(0xFF1E293B),
                                        height: 1,
                                        thickness: 1,
                                      ),
                                  itemBuilder: (context, index) {
                                    final racer = liveParticipants[index];
                                    return LiveResultListItem(
                                      bib: racer.bibNumber ?? "",
                                      name: racer.name ?? "",
                                      clock: _formatTime(racer.recordedTime),
                                      onEdit: () {},
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      UIHelper.verticalSpace(20),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ContainerWidgets(
                              title: "Live results \nView Update",
                            ),
                            ContainerWidgets(
                              title: "Live results \nView Update",
                            ),
                            ContainerWidgets(
                              title: "Live results \nView Update",
                            ),
                            ContainerWidgets(
                              title: "Live results \nView Update",
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
