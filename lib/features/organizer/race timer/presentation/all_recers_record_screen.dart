import 'dart:async';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/container_widgets.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/live_result_list_item.dart';
import 'package:aarongonzales01/features/organizer/race%20timer/widgets/racer_grid_card.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:aarongonzales01/features/organizer/race timer/model/race_status_model.dart';

class AllRecersRecordScreen extends StatefulWidget {
  final String? eventSlug;
  const AllRecersRecordScreen({super.key, this.eventSlug});

  @override
  State<AllRecersRecordScreen> createState() => _AllRecersRecordScreenState();
}

class _AllRecersRecordScreenState extends State<AllRecersRecordScreen> {
  int _selectedTabIndex = 0;
  int _timerState = 0; // 0: running, 1: show button, 2: ended

  Timer? _timer;
  int _secondsElapsed = 0;
  bool liveShow = false;
  bool seeAllLiveResults = false;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool _isInit = true;
  String? _eventSlug;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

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

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsElapsed++;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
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
    return "${hrs.toString().padLeft(2, '0')}: ${mins.toString().padLeft(2, '0')}: ${secs.toString().padLeft(2, '0')}";
  }

  String _getFormattedTime() {
    int hours = _secondsElapsed ~/ 3600;
    int minutes = (_secondsElapsed % 3600) ~/ 60;
    int seconds = _secondsElapsed % 60;
    return "${hours.toString().padLeft(2, '0')}: ${minutes.toString().padLeft(2, '0')}: ${seconds.toString().padLeft(2, '0')}";
  }



  void _showRacerEditDialog(Map<String, dynamic> racer) {
    RacerStatus selectedStatus = racer["status"];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Widget buildStatusOption(
              RacerStatus status,
              String label,
              Color color,
            ) {
              bool isSelected = selectedStatus == status;
              return GestureDetector(
                onTap: () {
                  setDialogState(() {
                    selectedStatus = status;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF202938),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: isSelected ? AppColor.c2196F3 : Colors.transparent,
                      width: 1.5.w,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14.w,
                        height: 14.w,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        label,
                        style: TextFontStyle.textStyle16InterW600.copyWith(
                          color: Colors.white,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Dialog(
              backgroundColor: const Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Container(
                padding: EdgeInsets.all(20.w),
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(width: 24),
                        Text(
                          "Bib: ${racer["bib"] ?? 'N/A'}",
                          style: TextFontStyle.textStyle16InterW600.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(20),

                    // Status Choices
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 4.w),
                            child: buildStatusOption(
                              RacerStatus.finished,
                              "Finished",
                              const Color(0xFF4CAF50),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: buildStatusOption(
                              RacerStatus.dnf,
                              "DNF",
                              const Color(0xFF9C6A14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: 4.w),
                            child: buildStatusOption(
                              RacerStatus.dns,
                              "DNS",
                              const Color(0xFF5E35B1),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: 4.w),
                            child: buildStatusOption(
                              RacerStatus.notRecorded,
                              "Not Recorded",
                              const Color(0xFF2A2E3D),
                            ),
                          ),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(20),

                    UIHelper.verticalSpace(16),

                    // Display Time when selected
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF202938),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Click Time:",
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            racer["time"] ?? "--:--:--",
                            style: TextFontStyle.textStyle16InterW600.copyWith(
                              color: AppColor.c2196F3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    UIHelper.verticalSpace(24),

                    // Finished Button
                    ValueListenableBuilder<bool>(
                      valueListenable: recordRaceRxObj.isLoading,
                      builder: (context, isLoading, child) {
                        return GestureDetector(
                          onTap: isLoading
                              ? null
                              : () async {
                                  final slug =
                                      widget.eventSlug ??
                                      (ModalRoute.of(context)
                                              ?.settings
                                              .arguments as String?);
                                  if (slug == null || slug.isEmpty) {
                                    ToastUtil.showShortToast(
                                      "Event slug missing",
                                    );
                                    return;
                                  }

                                  String statusStr = 'finished';
                                  if (selectedStatus == RacerStatus.dnf) {
                                    statusStr = 'dnf';
                                  } else if (selectedStatus ==
                                      RacerStatus.dns) {
                                    statusStr = 'dns';
                                  } else if (selectedStatus ==
                                      RacerStatus.finished) {
                                    statusStr = 'finished';
                                  }

                                  bool success =
                                      await recordRaceRxObj.recordRaceRx(
                                    eventSlug: slug,
                                    attendeeId: racer["id"],
                                    bibNumber: racer["bib"],
                                    raceStatus: statusStr,
                                    recordedTime:
                                        racer["recordedTime"] ?? _secondsElapsed,
                                    racerName: racer["name"] ?? "",
                                  );

                                  if (success) {
                                    if (context.mounted) {
                                      Navigator.of(context).pop();
                                    }
                                    raceStatusRxObj.fetchRaceStatus(slug);
                                  }
                                },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            decoration: BoxDecoration(
                              color: AppColor.c2196F3,
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                            child: Center(
                              child: isLoading
                                  ? SizedBox(
                                      height: 20.h,
                                      width: 20.h,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      "Finished",
                                      style: TextFontStyle.textStyle16InterW600
                                          .copyWith(color: Colors.white),
                                    ),
                            ),
                          ),
                        );
                      },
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
                  .where(
                    (p) =>
                        p.raceStatus?.toLowerCase() == 'in_progress' ||
                        p.raceStatus?.toLowerCase() == 'in progress',
                  )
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
                        child: ValueListenableBuilder<bool>(
                          valueListenable: stopRaceRxObj.isLoading,
                          builder: (context, isLoading, child) {
                            return GestureDetector(
                              onTap: isLoading
                                  ? null
                                  : () async {
                                      if (_timerState == 0) {
                                        setState(() {
                                          _timerState = 1;
                                        });
                                      } else if (_timerState == 1) {
                                        final slug =
                                            widget.eventSlug ??
                                            (ModalRoute.of(
                                                  context,
                                                )?.settings.arguments
                                                as String?);
                                        if (slug != null && slug.isNotEmpty) {
                                          final success = await stopRaceRxObj
                                              .stopRaceRx(slug);
                                          if (success) {
                                            setState(() {
                                              _timerState = 2;
                                              _timer?.cancel();
                                            });
                                          }
                                        } else {
                                          ToastUtil.showShortToast(
                                            "Event slug is missing",
                                          );
                                        }
                                      }
                                    },
                              child: Container(
                                width: 200.w,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                decoration: BoxDecoration(
                                  color: _timerState == 1
                                      ? AppColor.cD64545
                                      : AppColor.c2196F3,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        height: 24.h,
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    : (_timerState == 1
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Container(
                                                  width: 16.w,
                                                  height: 16.w,
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2.r,
                                                        ),
                                                  ),
                                                ),
                                                SizedBox(width: 8.w),
                                                Text(
                                                  "End Race",
                                                  style: TextFontStyle
                                                      .textStyle24RobotoW600
                                                      .copyWith(
                                                        color: Colors.white,
                                                        fontSize: 20.sp,
                                                      ),
                                                ),
                                              ],
                                            )
                                          : Column(
                                              children: [
                                                Text(
                                                  _getFormattedTime(),
                                                  style: TextFontStyle
                                                      .textStyle24RobotoW600
                                                      .copyWith(
                                                        color: Colors.white,
                                                      ),
                                                ),
                                                SizedBox(height: 4.h),
                                                Text(
                                                  _timerState == 2
                                                      ? "Race Ended"
                                                      : "Race in Progress",
                                                  style: TextFontStyle
                                                      .textStyle14InterW400
                                                      .copyWith(
                                                        color: Colors.white,
                                                        fontSize: 12.sp,
                                                      ),
                                                ),
                                              ],
                                            )),
                              ),
                            );
                          },
                        ),
                      ),
                      UIHelper.verticalSpace(16),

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
                      UIHelper.verticalSpace(16),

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
                                onTap: () {
                                  final clickTimeSeconds = _secondsElapsed;
                                  final racerMap = {
                                    "id": racer.id,
                                    "bib": racer.bibNumber ?? "",
                                    "name": racer.name ?? "",
                                    "status": racerStatus,
                                    "recordedTime": clickTimeSeconds,
                                    "time": _formatTime(clickTimeSeconds),
                                  };
                                  _showRacerEditDialog(racerMap);
                                },
                                bib: racer.bibNumber ?? "",
                                name: racer.name ?? "",
                                status: racerStatus,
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

                      if (liveShow == true) ...[
                        // Live Results Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Live result",
                              style: TextFontStyle.textStyle16InterW600,
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  seeAllLiveResults = !seeAllLiveResults;
                                });
                              },
                              child: Text(
                                seeAllLiveResults ? "See less" : "See all",
                                style: TextFontStyle.textStyle14InterW400
                                    .copyWith(
                                      color: Colors.white,
                                      decoration: TextDecoration.underline,
                                      decorationColor: Colors.white,
                                    ),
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
                                        style:
                                            TextFontStyle.textStyle14InterW500,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        "Name",
                                        style:
                                            TextFontStyle.textStyle14InterW500,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Center(
                                        child: Text(
                                          "Time",
                                          style: TextFontStyle
                                              .textStyle14InterW500,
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
                              // List Items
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
                                        style: TextFontStyle
                                            .textStyle14InterW400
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
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemCount: seeAllLiveResults
                                        ? liveParticipants.length
                                        : (liveParticipants.length > 5
                                              ? 5
                                              : liveParticipants.length),
                                    separatorBuilder: (context, index) =>
                                        const Divider(
                                          color: Color(0xFF1E293B),
                                          height: 1,
                                          thickness: 1,
                                        ),
                                    itemBuilder: (context, index) {
                                      final racer = liveParticipants[index];
                                      final racerStatus = _parseRacerStatus(
                                        racer.raceStatus,
                                      );
                                      return LiveResultListItem(
                                        bib: racer.bibNumber ?? "",
                                        name: racer.name ?? "",
                                        clock: _formatTime(racer.recordedTime),
                                        onEdit: () {
                                          final clickTimeSeconds = _secondsElapsed;
                                          final racerMap = {
                                            "id": racer.id,
                                            "bib": racer.bibNumber ?? "",
                                            "name": racer.name ?? "",
                                            "status": racerStatus,
                                            "recordedTime": clickTimeSeconds,
                                            "time":
                                                _formatTime(clickTimeSeconds),
                                          };
                                          _showRacerEditDialog(racerMap);
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        UIHelper.verticalSpace(20),
                      ],

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ContainerWidgets(
                              title: "Live results \nView Update",
                              onCall: () {
                                setState(() {
                                  liveShow = !liveShow;
                                });
                              },
                            ),
                            ContainerWidgets(
                              title: "Timing mode \nView Update",
                            ),
                            ContainerWidgets(
                              title: "Restart race \nFalse start",
                            ),
                            ContainerWidgets(title: "Finish race\n completed"),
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
