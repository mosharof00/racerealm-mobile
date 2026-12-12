import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_save_button.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/features/organizer/race timer/model/race_status_model.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/helpers/ui_helpers.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllRecersScreen extends StatefulWidget {
  final String? eventSlug;
  const AllRecersScreen({super.key, this.eventSlug});

  @override
  State<AllRecersScreen> createState() => _AllRecersScreenState();
}

class _AllRecersScreenState extends State<AllRecersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool selectAll = false;
  final Map<int, bool> _selectedParticipants = {};

  @override
  void initState() {
    super.initState();
    final slug = widget.eventSlug;
    if (slug != null && slug.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) raceStatusRxObj.fetchRaceStatus(slug);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelectAll(bool? value, List<Participant> participants) {
    setState(() {
      selectAll = value ?? false;
      for (var participant in participants) {
        if (participant.id != null) {
          _selectedParticipants[participant.id!] = selectAll;
        }
      }
    });
  }

  void _toggleRacer(int id, bool? value, List<Participant> participants) {
    setState(() {
      _selectedParticipants[id] = value ?? false;
      if (participants.isNotEmpty) {
        selectAll = participants.every(
          (p) => p.id != null && (_selectedParticipants[p.id!] ?? false),
        );
      }
    });
  }

  Future<void> _startRace() async {
    final selectedIds = _selectedParticipants.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    if (selectedIds.isEmpty) {
      ToastUtil.showShortToast("Please select at least one racer");
      return;
    }

    if (widget.eventSlug == null || widget.eventSlug!.isEmpty) {
      ToastUtil.showShortToast("Event slug is missing");
      return;
    }

    final formData = FormData();
    for (final id in selectedIds) {
      formData.fields.add(MapEntry('attendee_ids[]', id.toString()));
    }

    final success = await startRaceRxObj.startRaceRx(
      widget.eventSlug!,
      formData,
    );
    if (success) {
      NavigationService.navigateTo(
        Routes.allRecersRecordScreen,
        arguments: widget.eventSlug,
      );
    }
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
        backgroundColor: AppColor.blackColor,
        appBar: ProfileAppBar(
          title: "All Racers",
          onBackTap: () {
            Navigator.pop(context);
          },
        ),
        body: StreamBuilder<RaceStatusModel>(
          stream: raceStatusRxObj.getRaceStatusData,
          builder: (context, snapshot) {
            final result = snapshot.data;
            final data = result?.eventSlug == widget.eventSlug ? result?.data : null;
            final participants = data?.participants ?? [];
            final summary = data?.summary;
            final totalCount = summary?.total ?? participants.length;

            final filteredParticipants = participants.where((p) {
              if (_searchQuery.isEmpty) return true;
              final name = (p.name ?? "").toLowerCase();
              final bib = (p.bibNumber ?? "").toLowerCase();
              return name.contains(_searchQuery) || bib.contains(_searchQuery);
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: Colors.white),
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val.toLowerCase().trim();
                        });
                      },
                      decoration: InputDecoration(
                        hintText: "Search bib number or name",
                        hintStyle: TextFontStyle.textStyle14InterW400.copyWith(
                          color: AppColor.c707171,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColor.c707171,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$totalCount racers",
                        style: TextFontStyle.textStyle14InterW500,
                      ),
                      Row(
                        children: [
                          SizedBox(
                            height: 24.h,
                            width: 24.w,
                            child: Checkbox(
                              value: selectAll,
                              onChanged: filteredParticipants.isEmpty
                                  ? null
                                  : (val) => _toggleSelectAll(val, filteredParticipants),
                              checkColor: Colors.white,
                              activeColor: AppColor.c2196F3,
                              side: const BorderSide(color: AppColor.c707171),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "Select All",
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: AppColor.c2196F3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                UIHelper.verticalSpace(12),
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: raceStatusRxObj.isLoading,
                    builder: (context, isLoading, child) {
                      if (isLoading) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColor.c2196F3,
                          ),
                        );
                      }

                      if (filteredParticipants.isEmpty) {
                        return Center(
                          child: Text(
                            "No racers found",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 16.sp,
                            ),
                          ),
                        );
                      }

                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8.r),
                          child: Column(
                            children: [
                              Container(
                                color: const Color(
                                  0xFF1E3A5F,
                                ), // Header background
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 12.h,
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(width: 48.w),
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
                                  ],
                                ),
                              ),
                              Expanded(
                                child: ListView.separated(
                                  itemCount: filteredParticipants.length,
                                  separatorBuilder: (context, index) =>
                                      const Divider(
                                        color: Color(0xFF1E293B),
                                        height: 1,
                                        thickness: 1,
                                      ),
                                  itemBuilder: (context, index) {
                                    final racer = filteredParticipants[index];
                                    final isSelected =
                                        racer.id != null &&
                                        (_selectedParticipants[racer.id!] ??
                                            false);

                                    return Container(
                                      color: const Color(0xFF111827).withValues(
                                        alpha: 0.5,
                                      ), // Row background
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16.w,
                                        vertical: 12.h,
                                      ),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            height: 20.h,
                                            width: 20.w,
                                            child: Checkbox(
                                              value: isSelected,
                                              onChanged: (val) {
                                                if (racer.id != null) {
                                                  _toggleRacer(
                                                    racer.id!,
                                                    val,
                                                    filteredParticipants,
                                                  );
                                                }
                                              },
                                              checkColor: Colors.white,
                                              activeColor: AppColor.c2196F3,
                                              side: const BorderSide(
                                                color: AppColor.c707171,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4.r),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 28.w),
                                          Expanded(
                                            flex: 1,
                                            child: Text(
                                              racer.bibNumber ?? "",
                                              style: TextFontStyle
                                                  .textStyle14InterW500,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              racer.name ?? "",
                                              style: TextFontStyle
                                                  .textStyle14InterW500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: startRaceRxObj.isLoading,
                      builder: (context, isLoading, child) {
                        return CustomSaveButton(
                          isLoading: isLoading,
                          onCall: _startRace,
                          btnText: "Start race",
                          btnColor: AppColor.c2196F3,
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
