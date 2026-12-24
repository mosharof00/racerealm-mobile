// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/features/user/profile/model/get_event_leader_board_by_rank_model.dart';
import 'dart:async';

import 'package:aarongonzales01/features/organizer/race timer/offline/timing_session.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_get_event_leader_board_by_rank/api.dart';
import 'package:aarongonzales01/networks/endpoints.dart' as endpoints;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';

class RankWiseEventLeaderboardParticipantScreen extends StatefulWidget {
  final String title;
  final String eventSlug;

  const RankWiseEventLeaderboardParticipantScreen({
    super.key,
    this.title = "Summer 5K Challenge",
    this.eventSlug = "",
  });

  @override
  State<RankWiseEventLeaderboardParticipantScreen> createState() =>
      _RankWiseEventLeaderboardParticipantScreenState();
}

class _RankWiseEventLeaderboardParticipantScreenState
    extends State<RankWiseEventLeaderboardParticipantScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  bool _showAll = false;
  Data? _results;
  bool _loading = false;
  bool _hasError = false;
  int _request = 0;
  Timer? _searchDelay;

  bool get _hasMore =>
      (_results?.pagination?.currentPage ?? 1) <
      (_results?.pagination?.lastPage ?? 1);

  // Filter States
  String _selectedGender = "All"; // "All", "Male", "Female"
  String _selectedAgeGroupKey =
      "all"; // "all", "under_18", "18-29", "30-39", "40-49", "50_plus"

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  @override
  void dispose() {
    _searchDelay?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLeaderboard({bool more = false}) async {
    _searchDelay?.cancel();
    if (more && (_loading || !_hasMore)) return;
    final request = ++_request;
    final existing = _results;
    setState(() {
      _loading = true;
      _hasError = false;
      if (!more) _results = null;
    });

    try {
      final response = await GetEventLeaderBoardByRangApi.instance
          .getEventLeaderBoardByRank(
            eventSlug: widget.eventSlug,
            search: _searchQuery,
            gender: _selectedGender.toLowerCase(),
            ageGroup: _selectedAgeGroupKey,
            page: more ? (existing?.pagination?.currentPage ?? 1) + 1 : 1,
          );
      if (!mounted || request != _request) return;
      final data = response.data;
      if (data == null || data.event?.slug != widget.eventSlug) {
        throw StateError('Unexpected leaderboard response.');
      }
      setState(() {
        _results = more
            ? data.copyWith(
                leaderboard: [...?existing?.leaderboard, ...?data.leaderboard],
              )
            : data;
      });
    } catch (_) {
      if (mounted && request == _request) setState(() => _hasError = true);
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  String _formatRecordedTime(dynamic timeSeconds) {
    if (timeSeconds == null) return '';
    int? seconds;
    if (timeSeconds is int) {
      seconds = timeSeconds;
    } else {
      seconds = int.tryParse(timeSeconds.toString());
    }
    if (seconds == null || seconds <= 0) return '';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0 && remainingSeconds > 0) {
      return '$minutes Min $remainingSeconds Sec';
    } else if (minutes > 0) {
      return '$minutes Min';
    } else {
      return '$remainingSeconds Sec';
    }
  }

  Widget _buildShimmerItem() {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: const Color(0xFF131E25),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              width: 32.w,
              height: 32.w,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2830),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              width: 42.w,
              height: 42.w,
              decoration: const BoxDecoration(
                color: Color(0xFF1E2830),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: const Color(0xFF1E2830),
                  highlightColor: const Color(0xFF2E3C4A),
                  child: Container(
                    height: 14.h,
                    width: 100.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2830),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Shimmer.fromColors(
                  baseColor: const Color(0xFF1E2830),
                  highlightColor: const Color(0xFF2E3C4A),
                  child: Container(
                    height: 12.h,
                    width: 60.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2830),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Shimmer.fromColors(
            baseColor: const Color(0xFF1E2830),
            highlightColor: const Color(0xFF2E3C4A),
            child: Container(
              height: 12.h,
              width: 50.w,
              decoration: BoxDecoration(
                color: const Color(0xFF1E2830),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.separated(
      padding: EdgeInsets.only(top: 12.h),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      separatorBuilder: (context, index) => SizedBox(height: 12.h),
      itemBuilder: (context, index) => _buildShimmerItem(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(
        0.65,
      ), // Semi-transparent overlay background
      body: Center(
        child: Container(
          width: 335.w,
          constraints: BoxConstraints(maxHeight: 520.h),
          decoration: BoxDecoration(
            color: const Color(0xFF101B20), // Premium dark teal/gray dialog bg
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: Colors.white.withOpacity(0.04),
              width: 1.w,
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header (Title + Close Button) ──────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withOpacity(0.7),
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),

              // ── Search & Filter Row ────────────────────────────
              Row(
                children: [
                  // Search Box
                  Expanded(
                    child: Container(
                      height: 44.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF131E25),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: Colors.white.withOpacity(0.4),
                            size: 18.sp,
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) {
                                _searchQuery = val.trim();
                                _searchDelay?.cancel();
                                _searchDelay = Timer(
                                  const Duration(milliseconds: 300),
                                  _fetchLeaderboard,
                                );
                              },
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 13.sp,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search by participant name...',
                                hintStyle: GoogleFonts.inter(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 13.sp,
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
                                _fetchLeaderboard();
                              },
                              child: Icon(
                                Icons.close_rounded,
                                color: Colors.white.withOpacity(0.5),
                                size: 16.sp,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // Filter Tuning Icon (Triggers Filter Options overlay)
                  GestureDetector(
                    onTap: () async {
                      final result = await showDialog<Map<String, dynamic>>(
                        context: context,
                        barrierDismissible: true,
                        builder: (context) => FilterOptionsDialog(
                          initialGender: _selectedGender,
                          initialAgeGroupKey: _selectedAgeGroupKey,
                        ),
                      );
                      if (result != null) {
                        setState(() {
                          _selectedGender = result['gender'] ?? "All";
                          _selectedAgeGroupKey = result['ageGroup'] ?? "all";
                        });
                        _fetchLeaderboard();
                      }
                    },
                    child: Container(
                      width: 44.h,
                      height: 44.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF131E25),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/filter.png',
                          width: 18.sp,
                          height: 18.sp,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),

              // ── Participant List with StreamBuilder ─────────────
              Flexible(
                child: Builder(
                  builder: (context) {
                    if (_results == null && _hasError) {
                      return Center(
                        child: TextButton(
                          onPressed: _fetchLeaderboard,
                          child: const Text('Could not load results. Retry'),
                        ),
                      );
                    }
                    if (_results == null) return _buildShimmerList();
                    if (_results!.resultsStatus == 'unpublished') {
                      return const Center(
                        child: Text('Results have not been published yet.'),
                      );
                    }
                    final participants = _results!.leaderboard ?? [];
                    if (participants.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 24.h),
                        child: Text(
                          'No participants match filters',
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 13.sp,
                          ),
                        ),
                      );
                    }

                    final displayedCount = _showAll
                        ? participants.length
                        : (participants.length > 3 ? 3 : participants.length);

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: ListView.separated(
                            padding: EdgeInsets.only(top: 12.h),
                            shrinkWrap: true,
                            physics: const BouncingScrollPhysics(),
                            itemCount: displayedCount,
                            separatorBuilder: (context, index) =>
                                SizedBox(height: 12.h),
                            itemBuilder: (context, index) {
                              final participant = participants[index];
                              final rank = participant.rank;
                              final name =
                                  (participant.name?.isNotEmpty == true
                                      ? participant.name!
                                      : participant.username) ??
                                  '';
                              final distance =
                                  raceDistanceLabel(participant.eventDistanceMeters);
                              final time = switch (participant.recordedTimeMs) {
                                final ms? => formatRaceTime(ms, exact: true),
                                null when participant.raceStatus == 'dnf' =>
                                  'DNF',
                                null when participant.raceStatus == 'dns' =>
                                  'DNS',
                                null => _formatRecordedTime(
                                  participant.recordedTimeSeconds,
                                ),
                              };

                              return Container(
                                padding: EdgeInsets.all(12.r),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF131E25,
                                  ), // Row container bg
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Row(
                                  children: [
                                    // Rank Badge (Gold, Silver, Orange, etc.)
                                    if (rank != null)
                                      _buildRankBadge(rank)
                                    else
                                      const Text('—'),
                                    SizedBox(width: 12.w),

                                    // Avatar Profile Image
                                    _buildAvatar(participant.avatarUrl),
                                    SizedBox(width: 12.w),

                                    // Participant Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            name,
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            distance,
                                            style: GoogleFonts.inter(
                                              color: Colors.white.withOpacity(
                                                0.55,
                                              ),
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Time Indicator (Only show if time exists from API)
                                    if (time.isNotEmpty)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            time,
                                            style: GoogleFonts.inter(
                                              color: Colors.white.withOpacity(
                                                0.55,
                                              ),
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),

                        if (_showAll && _hasMore)
                          TextButton(
                            onPressed: _loading
                                ? null
                                : () => _fetchLeaderboard(more: true),
                            child: Text(
                              _loading
                                  ? 'Loading results…'
                                  : _hasError
                                  ? 'Retry loading more'
                                  : 'Load more results',
                            ),
                          ),

                        // ── View All / Collapse Button ──────────────────
                        if (participants.length > 3) ...[
                          SizedBox(height: 16.h),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _showAll = !_showAll;
                              });
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _showAll ? 'View Less' : 'View All',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFF266FEF),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Icon(
                                  _showAll
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: const Color(0xFF266FEF),
                                  size: 18.sp,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    Color badgeColor;
    String rankText;
    if (rank == 1) {
      badgeColor = const Color(0xFFFFD700); // Golden color
      rankText = "#1st";
    } else if (rank == 2) {
      badgeColor = const Color(0xFFC0C0C0); // Silver color
      rankText = "#2nd";
    } else if (rank == 3) {
      badgeColor = const Color(0xFFFF9800); // Orange color
      rankText = "#3rd";
    } else {
      badgeColor = Colors.white.withOpacity(0.3);
      rankText = "#${rank}th";
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: BoxDecoration(
            color: badgeColor.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: badgeColor, width: 1.5.w),
          ),
          alignment: Alignment.center,
          child: Text(
            '$rank',
            style: GoogleFonts.inter(
              color: badgeColor,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          rankText,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.55),
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(String? avatarUrl) {
    String? fullUrl = avatarUrl;
    if (fullUrl != null && fullUrl.isNotEmpty) {
      if (!fullUrl.startsWith('http')) {
        fullUrl = "${endpoints.imageUrl}/$fullUrl";
      }
    }

    final Widget defaultAvatar = Container(
      color: const Color(0xFF1E2830),
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        color: Colors.white.withOpacity(0.5),
        size: 20.sp,
      ),
    );

    return Container(
      width: 42.w,
      height: 42.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.w),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21.r),
        child: (fullUrl != null && fullUrl.isNotEmpty)
            ? CachedNetworkImage(
                imageUrl: fullUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: const Color(0xFF1E2830),
                  highlightColor: const Color(0xFF2E3C4A),
                  child: Container(color: const Color(0xFF1E2830)),
                ),
                errorWidget: (context, url, error) => defaultAvatar,
              )
            : defaultAvatar,
      ),
    );
  }
}

// ── Filter Options Dialog Overlay ──────────────────────────────────────────
class FilterOptionsDialog extends StatefulWidget {
  final String initialGender;
  final String initialAgeGroupKey;

  const FilterOptionsDialog({
    super.key,
    required this.initialGender,
    required this.initialAgeGroupKey,
  });

  @override
  State<FilterOptionsDialog> createState() => _FilterOptionsDialogState();
}

class _FilterOptionsDialogState extends State<FilterOptionsDialog> {
  late String _tempGender;
  late String _tempAgeGroupKey;

  // Age group options: display label -> API query value
  final List<Map<String, String>> _ageGroupOptions = [
    {"label": "All", "key": "all"},
    {"label": "Under 18", "key": "under_18"},
    {"label": "18-29", "key": "18-29"},
    {"label": "30-39", "key": "30-39"},
    {"label": "40-49", "key": "40-49"},
    {"label": "50+", "key": "50_plus"},
  ];

  @override
  void initState() {
    super.initState();
    _tempGender = widget.initialGender;
    _tempAgeGroupKey = widget.initialAgeGroupKey;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Container(
        width: 295.w,
        decoration: BoxDecoration(
          color: const Color(0xFF101B20), // Matching dialog background color
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white.withOpacity(0.04), width: 1.w),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header (Title & Close Button) ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Options',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white.withOpacity(0.7),
                      size: 20.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // ── Gender Section ──
              Text(
                'Gender',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12.h),
              _buildGenderOption("All"),
              SizedBox(height: 10.h),
              _buildGenderOption("Male"),
              SizedBox(height: 10.h),
              _buildGenderOption("Female"),
              SizedBox(height: 20.h),

              // ── Age Groups Section ──
              Text(
                'Age Groups',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 12.h),
              ..._ageGroupOptions.map((opt) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: _buildAgeRadio(opt["label"]!, opt["key"]!),
                );
              }),
              SizedBox(height: 20.h),

              // ── Action Buttons ──
              Row(
                children: [
                  // Clear All Button
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _tempGender = "All";
                          _tempAgeGroupKey = "all";
                        });
                      },
                      child: Container(
                        height: 40.h,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: const Color(0xFF266FEF),
                            width: 1.5.w,
                          ),
                        ),
                        child: Text(
                          'Clear All',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // Apply Filters Button
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context, {
                          'gender': _tempGender,
                          'ageGroup': _tempAgeGroupKey,
                        });
                      },
                      child: Container(
                        height: 40.h,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF266FEF),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          'Apply Filters',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOption(String gender) {
    final isSelected = _tempGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _tempGender = gender;
        });
      },
      child: Row(
        children: [
          Container(
            width: 18.w,
            height: 18.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? const Color(0xFF266FEF) : Colors.transparent,
              border: isSelected
                  ? null
                  : Border.all(
                      color: Colors.white.withOpacity(0.6),
                      width: 1.5.w,
                    ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 12.w),
          Text(
            gender,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeRadio(String label, String key) {
    final isSelected = _tempAgeGroupKey == key;
    return GestureDetector(
      onTap: () {
        setState(() {
          _tempAgeGroupKey = key;
        });
      },
      child: Row(
        children: [
          Container(
            width: 18.w,
            height: 18.w,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF266FEF) : Colors.transparent,
              borderRadius: BorderRadius.circular(4.r),
              border: isSelected
                  ? null
                  : Border.all(
                      color: Colors.white.withOpacity(0.6),
                      width: 1.5.w,
                    ),
            ),
            child: isSelected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 13)
                : null,
          ),
          SizedBox(width: 12.w),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// "5 km" or "21.1 km" from metres; empty when the race has no distance.
String raceDistanceLabel(Object? meters) {
  final km = (double.tryParse('${meters ?? ''}') ?? 0) / 1000;
  if (km <= 0) return '';
  return '${km.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')} km';
}
