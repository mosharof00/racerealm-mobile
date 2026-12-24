import 'dart:async';

import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/custom_textfield_widget.dart';
import 'package:aarongonzales01/features/user/home/data/race_search_api.dart';
import 'package:aarongonzales01/features/user/home/presentation/slider_event_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

const _blue = Color(0xFF2196F3);
const _card = Color(0xFF1C2526);

/// Finds upcoming public races by name or place, type and activity.
class SearchRacesScreen extends StatefulWidget {
  const SearchRacesScreen({super.key});

  @override
  State<SearchRacesScreen> createState() => _SearchRacesScreenState();
}

class _SearchRacesScreenState extends State<SearchRacesScreen> {
  final _api = RaceSearchApi.instance;
  final _searchController = TextEditingController();
  final _scroll = ScrollController();
  Timer? _debounce;

  String? _type;
  String? _category;
  List<RaceSummary>? _races;
  bool _failed = false;
  bool _hasMore = false;
  bool _loadingMore = false;
  int _page = 1;
  int _request = 0;

  static const _activities = <(String, String, IconData)>[
    ('running', 'Running', Icons.directions_run),
    ('cycling', 'Cycling', Icons.directions_bike),
    ('swimming', 'Swimming', Icons.pool),
    ('hiking', 'Hiking', Icons.terrain),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onQueryChanged);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });
    _search();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _lastQuery = '';

  void _onQueryChanged() {
    final query = _searchController.text.trim();
    if (query == _lastQuery) return;
    _lastQuery = query;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _search);
  }

  Future<void> _search() async {
    final request = ++_request;
    setState(() {
      _failed = false;
      _races = null;
    });
    try {
      final page = await _api.search(
        query: _searchController.text,
        type: _type,
        category: _category,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _races = page.races;
        _hasMore = page.hasMore;
        _page = 1;
      });
    } catch (_) {
      if (mounted && request == _request) setState(() => _failed = true);
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _races == null) return;
    final request = _request;
    setState(() => _loadingMore = true);
    try {
      final page = await _api.search(
        query: _searchController.text,
        type: _type,
        category: _category,
        page: _page + 1,
      );
      if (!mounted || request != _request) return;
      final known = {for (final race in _races!) race.slug};
      setState(() {
        _races = [
          ..._races!,
          ...page.races.where((race) => !known.contains(race.slug)),
        ];
        _hasMore = page.hasMore;
        _page++;
      });
    } catch (_) {
      // Scrolling again retries.
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _toggleType(String type) {
    setState(() => _type = _type == type ? null : type);
    _search();
  }

  void _toggleCategory(String category) {
    setState(() => _category = _category == category ? null : category);
    _search();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071112),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              sliver: SliverToBoxAdapter(child: _buildFilters()),
            ),
            ..._buildResults(),
            SliverToBoxAdapter(child: SizedBox(height: 24.h)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const CustomBackButton(),
            Text(
              "Search races",
              style: TextFontStyle.textStyle16InterW600.copyWith(
                fontSize: 18.sp,
              ),
            ),
            const SizedBox(width: 44),
          ],
        ),
        SizedBox(height: 30.h),
        CustomTextfieldWidget(
          hintText: "Search races or places",
          controller: _searchController,
          prefixIcon: Icon(Icons.search, color: Colors.white70, size: 20.sp),
        ),
        SizedBox(height: 24.h),
        Row(
          children: [
            Expanded(
              child: _buildRaceTypeCard(
                title: "Virtual Races",
                icon: Icons.directions_run,
                type: 'online',
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildRaceTypeCard(
                title: "Physical Races",
                icon: Icons.groups,
                type: 'physical',
              ),
            ),
          ],
        ),
        SizedBox(height: 32.h),
        Text(
          "Explore activities",
          style: TextFontStyle.textStyle16InterW600.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (slug, label, icon) in _activities)
              _buildActivityIcon(slug: slug, label: label, icon: icon),
          ],
        ),
        SizedBox(height: 28.h),
        Text(
          _type == null &&
                  _category == null &&
                  _searchController.text.trim().isEmpty
              ? "Upcoming races"
              : "Results",
          style: TextFontStyle.textStyle16InterW600.copyWith(fontSize: 18.sp),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }

  List<Widget> _buildResults() {
    final races = _races;
    final muted = TextStyle(color: Colors.white60, fontSize: 14.sp);
    Widget message(Widget child) => SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Center(child: child),
      ),
    );

    if (_failed) {
      return [
        message(
          Column(
            children: [
              Text("Couldn't load races.", style: muted),
              TextButton(onPressed: _search, child: const Text('Try again')),
            ],
          ),
        ),
      ];
    }
    if (races == null) {
      return [message(const CircularProgressIndicator(color: _blue))];
    }
    if (races.isEmpty) {
      return [
        message(
          Text(
            "No races match. Try another word or clear the filters.",
            style: muted,
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        sliver: SliverList.builder(
          itemCount: races.length,
          itemBuilder: (context, index) => _RaceCard(race: races[index]),
        ),
      ),
      if (_loadingMore) message(const CircularProgressIndicator(color: _blue)),
    ];
  }

  Widget _buildRaceTypeCard({
    required String title,
    required IconData icon,
    required String type,
  }) {
    final selected = _type == type;
    return GestureDetector(
      onTap: () => _toggleType(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: selected ? _blue.withValues(alpha: 0.18) : _card,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: selected ? _blue : Colors.transparent),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                title,
                style: TextFontStyle.textStyle14InterW500.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
            Icon(icon, color: _blue, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityIcon({
    required String slug,
    required String label,
    required IconData icon,
  }) {
    final selected = _category == slug;
    return GestureDetector(
      onTap: () => _toggleCategory(slug),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: selected ? _blue : _card,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                icon,
                color: selected ? Colors.white : _blue,
                size: 24.sp,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextFontStyle.textStyle14InterW500.copyWith(
              fontSize: 13.sp,
              color: selected ? _blue : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _RaceCard extends StatelessWidget {
  const _RaceCard({required this.race});

  final RaceSummary race;

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(color: Colors.white60, fontSize: 12.sp);
    final date = race.startsAt == null
        ? null
        : DateFormat('EEE d MMM yyyy').format(race.startsAt!);
    final details = [?date, ?race.location].join(' · ');
    final tags = [
      race.typeLabel,
      ?race.category,
      ?race.distanceLabel,
    ].join(' · ');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Get.to(() => SliderEventDetailsScreen(eventSlug: race.slug)),
      child: Container(
        key: ValueKey('race-${race.slug}'),
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: race.coverUrl != null && race.coverUrl!.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: race.coverUrl!,
                      width: 72.w,
                      height: 72.w,
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    race.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextFontStyle.textStyle14InterW500.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15.sp,
                    ),
                  ),
                  if (details.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small,
                    ),
                  ],
                  SizedBox(height: 4.h),
                  Text(tags, style: small),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              race.priceLabel,
              style: TextStyle(
                color: _blue,
                fontWeight: FontWeight.w700,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 72.w,
    height: 72.w,
    color: const Color(0xFF263133),
    child: const Icon(Icons.flag_outlined, color: _blue),
  );
}
