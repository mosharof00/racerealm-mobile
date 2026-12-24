// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/organizer/events/event_form_values.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/features/user/home/data/race_search_api.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/promo_code_api.dart';
import 'package:aarongonzales01/features/user/home/data/promo_quote_api.dart';
import 'package:aarongonzales01/features/user/home/join_event_logic.dart';
import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:aarongonzales01/features/user/home/widgets/join_event_sheets.dart';
import 'package:aarongonzales01/helpers/stripe_service.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

class SliderEventDetailsScreen extends StatefulWidget {
  final String? eventSlug;

  const SliderEventDetailsScreen({super.key, this.eventSlug});

  @override
  State<SliderEventDetailsScreen> createState() =>
      _SliderEventDetailsScreenState();
}

class _SliderEventDetailsScreenState extends State<SliderEventDetailsScreen> {
  late String _slug;
  final ValueNotifier<bool> _joinBusy = ValueNotifier(false);

  @override
  void dispose() {
    _joinBusy.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _slug =
        widget.eventSlug ??
        (Get.arguments is String ? Get.arguments as String : "");
    if (_slug.isNotEmpty) {
      if (sliderEventDetailRxObj.dataFetcher.valueOrNull?.data?.slug != _slug) {
        sliderEventDetailRxObj.clean();
      }
      sliderEventDetailRxObj.fetchSliderEventDetail(_slug);
    }
  }

  Future<void> _onRefresh() async {
    if (_slug.isNotEmpty) {
      await sliderEventDetailRxObj.fetchSliderEventDetail(_slug);
    }
  }

  /// Leaves the event after confirming. The server refuses paid entries
  /// and says to contact the organizer, which is shown as is.
  Future<void> _leaveEvent(Data eventData) async {
    if (_joinBusy.value || _slug.isEmpty) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF101B20),
        title: Text(
          "Leave ${eventData.title ?? 'this event'}?",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          "Your place and bib number will be given up.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Stay"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Leave", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (leave != true) return;
    _joinBusy.value = true;
    try {
      await RaceSearchApi.instance.leave(_slug);
      ToastUtil.showShortToast("You left this event.");
      await _onRefresh();
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, "Couldn't leave the event. Try again."),
      );
    } finally {
      _joinBusy.value = false;
    }
  }

  String _formatDistance(String? metersStr) {
    if (metersStr == null || metersStr.trim().isEmpty) return "N/A";
    final meters = double.tryParse(metersStr.trim());
    if (meters != null) {
      if (meters >= 1000) {
        final km = meters / 1000;
        return "${km.toStringAsFixed(km == km.roundToDouble() ? 0 : 1)} km";
      }
      return "${meters.toInt()} m";
    }
    return metersStr;
  }

  String _formatDateRange(DateTime? start, DateTime? end) {
    if (start == null && end == null) return "Date TBA";
    if (start != null && end != null) {
      final startFmt = DateFormat('MMM d, yyyy').format(start);
      final endFmt = DateFormat('MMM d, yyyy').format(end);
      if (startFmt == endFmt) {
        return "$startFmt • ${DateFormat('h:mm a').format(start)}";
      }
      return "$startFmt - $endFmt";
    }
    if (start != null) {
      return DateFormat('MMM d, yyyy • h:mm a').format(start);
    }
    return DateFormat('MMM d, yyyy').format(end!);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030C12),
      body: StreamBuilder<SliderEventDetailModel>(
        stream: sliderEventDetailRxObj.getSliderEventDetailData,
        initialData: sliderEventDetailRxObj.dataFetcher.valueOrNull,
        builder: (context, snapshot) {
          return ValueListenableBuilder<bool>(
            valueListenable: sliderEventDetailRxObj.isLoading,
            builder: (context, isLoading, _) {
              if (isLoading &&
                  (!snapshot.hasData || snapshot.data?.data == null)) {
                return _buildLoadingShimmer();
              }

              final eventData = snapshot.data?.data;

              if (eventData == null) {
                return _buildErrorState();
              }

              return RefreshIndicator(
                onRefresh: _onRefresh,
                color: const Color(0xFF2490FF),
                backgroundColor: const Color(0xFF13222E),
                child: Stack(
                  children: [
                    /// Scrollable Content
                    SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.only(
                        bottom: (eventData.isJoined == true) ? 24.h : 100.h,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Cover Image Header
                          _buildHeaderImage(eventData),

                          /// Details Body
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 16.h),

                                /// Category & Type Badges
                                _buildBadgesRow(eventData),

                                SizedBox(height: 12.h),

                                /// Title
                                Text(
                                  eventData.title ?? "Event Details",
                                  style: TextFontStyle.textStyle24RobotoW600
                                      .copyWith(
                                        fontSize: 22.sp,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                      ),
                                ),

                                SizedBox(height: 16.h),

                                /// Info Grid Cards (Date, Distance, Location, Participants)
                                _buildInfoCards(eventData),

                                SizedBox(height: 20.h),

                                /// Progress Bar (if percentage available)
                                if (eventData.completeParcentage != null)
                                  _buildProgressSection(eventData),

                                /// Joined Users Section
                                if (eventData.joinedUsers != null &&
                                    eventData.joinedUsers!.isNotEmpty)
                                  _buildJoinedUsersSection(eventData),

                                /// Description / About Section
                                if (eventData.description != null &&
                                    eventData.description!
                                        .trim()
                                        .isNotEmpty) ...[
                                  SizedBox(height: 20.h),
                                  _buildSectionTitle("About Event"),
                                  SizedBox(height: 8.h),
                                  Text(
                                    eventData.description!,
                                    style: TextFontStyle.textStyle14InterW400
                                        .copyWith(
                                          fontSize: 14.sp,
                                          color: AppColor.cD5D6D6,
                                          height: 1.5,
                                        ),
                                  ),
                                ],

                                /// Extra Sections
                                if (eventData.sections != null &&
                                    eventData.sections!.isNotEmpty) ...[
                                  SizedBox(height: 24.h),
                                  _buildDynamicSections(eventData.sections!),
                                ],

                                /// Tickets Section
                                if (eventData.tickets != null &&
                                    eventData.tickets!.isNotEmpty) ...[
                                  SizedBox(height: 24.h),
                                  _buildSectionTitle("Available Tickets"),
                                  SizedBox(height: 12.h),
                                  ...eventData.tickets!.map(
                                    (ticket) => _buildTicketCard(ticket),
                                  ),
                                ],

                                /// Organization Details
                                if (eventData.organization != null) ...[
                                  SizedBox(height: 24.h),
                                  _buildOrganizationCard(
                                    eventData.organization!,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    /// Top Floating Back Button
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 10.h,
                      left: 16.w,
                      child: const CustomBackButton(),
                    ),

                    /// Bottom Action Bar
                    _buildBottomActionBar(eventData),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  /// ─── Header Image with Gradient ───
  Widget _buildHeaderImage(Data eventData) {
    return Stack(
      children: [
        SizedBox(
          height: 320.h,
          width: double.infinity,
          child: eventData.coverUrl != null && eventData.coverUrl!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: eventData.coverUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: const Color(0xFF13222E),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2490FF),
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Image.asset(
                    'assets/images/placeholder.jpg',
                    fit: BoxFit.cover,
                  ),
                )
              : Image.asset('assets/images/placeholder.jpg', fit: BoxFit.cover),
        ),

        /// Top & Bottom Gradient Overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.65),
                  Colors.transparent,
                  const Color(0xFF030C12),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ─── Badges Row ───
  Widget _buildBadgesRow(Data eventData) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (eventData.category?.name != null)
          _buildBadge(
            label: eventData.category!.name!,
            bgColor: const Color(0xFF2490FF).withOpacity(0.2),
            textColor: const Color(0xFF2490FF),
            borderColor: const Color(0xFF2490FF).withOpacity(0.4),
          ),
        if (eventData.type != null && eventData.type!.isNotEmpty)
          _buildBadge(
            label: eventData.type!.toUpperCase(),
            bgColor: Colors.white.withOpacity(0.1),
            textColor: Colors.white70,
            borderColor: Colors.white.withOpacity(0.15),
          ),
        if (eventData.isJoined == true)
          _buildBadge(
            label: "JOINED",
            bgColor: const Color(0xFF00C853).withOpacity(0.2),
            textColor: const Color(0xFF00E676),
            borderColor: const Color(0xFF00C853).withOpacity(0.4),
          ),
      ],
    );
  }

  Widget _buildBadge({
    required String label,
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  /// ─── Info Cards ───
  Widget _buildInfoCards(Data eventData) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A24),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.calendar_today_rounded,
            title: "Date & Time",
            subtitle: _formatDateRange(eventData.startDate, eventData.endDate),
          ),
          Divider(color: Colors.white.withOpacity(0.06), height: 20.h),
          _buildInfoRow(
            icon: Icons.location_on_rounded,
            title: "Location",
            subtitle: (eventData.locationName ?? '').trim().isNotEmpty
                ? eventData.locationName!
                : "Location not specified",
            trailing: _directionsButton(eventData),
          ),
          Divider(color: Colors.white.withOpacity(0.06), height: 20.h),
          _buildInfoRow(
            icon: Icons.directions_run_rounded,
            title: "Distance",
            subtitle: _formatDistance(eventData.distanceMeters),
          ),
          if (eventData.totalParticipant != null) ...[
            Divider(color: Colors.white.withOpacity(0.06), height: 20.h),
            _buildInfoRow(
              icon: Icons.people_alt_rounded,
              title: "Participants",
              subtitle: "${eventData.totalParticipant} Joined",
            ),
          ],
        ],
      ),
    );
  }

  /// Opens maps with directions to the event's pin, when it has one.
  Widget? _directionsButton(Data eventData) {
    final pin = EventPin.tryParse(eventData.latitude, eventData.longitude);
    if (pin == null) return null;
    return TextButton.icon(
      onPressed: () async {
        final opened = await launchUrl(
          directionsUrl(pin),
          mode: LaunchMode.externalApplication,
        ).catchError((_) => false);
        if (!opened) ToastUtil.showShortToast("Couldn't open maps.");
      },
      icon: const Icon(Icons.directions_rounded, size: 18),
      label: const Text("Directions"),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2490FF).withOpacity(0.12),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(icon, size: 18.sp, color: const Color(0xFF2490FF)),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.white54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }

  /// ─── Progress Section ───
  Widget _buildProgressSection(Data eventData) {
    final percentage = (eventData.completeParcentage ?? 0).clamp(0, 100);
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A24),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Challenge Progress",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "$percentage%",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF2490FF),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 8.h,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF2490FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ─── Joined Users Section ───
  Widget _buildJoinedUsersSection(Data eventData) {
    final users = eventData.joinedUsers ?? [];
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A24),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          SizedBox(
            height: 36.h,
            width: (users.take(4).length * 24.w) + 12.w,
            child: Stack(
              children: List.generate(
                users.take(4).length,
                (index) => Positioned(
                  left: index * 24.w,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0E1A24),
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 16.r,
                      backgroundColor: const Color(0xFF1F3547),
                      backgroundImage:
                          users[index].avatarUrl != null &&
                              users[index].avatarUrl!.isNotEmpty
                          ? NetworkImage(users[index].avatarUrl!)
                          : null,
                      child: users[index].avatarUrl == null
                          ? Text(
                              (users[index].firstName ?? "U")
                                  .substring(0, 1)
                                  .toUpperCase(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              users.isNotEmpty
                  ? "Joined by ${users.first.firstName ?? users.first.username ?? 'Members'}${users.length > 1 ? ' and ${users.length - 1} others' : ''}"
                  : "Participants joined",
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// ─── Section Title ───
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextFontStyle.textStyle16InterW600.copyWith(
        fontSize: 17.sp,
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  /// ─── Dynamic Sections List ───
  Widget _buildDynamicSections(List<Section> sections) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sections.map((sec) {
        return Container(
          margin: EdgeInsets.only(bottom: 16.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1A24),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sec.title != null && sec.title!.isNotEmpty)
                Text(
                  sec.title!,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (sec.imageUrl != null &&
                  sec.imageUrl.toString().isNotEmpty) ...[
                SizedBox(height: 10.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: CachedNetworkImage(
                    imageUrl: sec.imageUrl.toString(),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 160.h,
                    errorWidget: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
              if (sec.description != null && sec.description!.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(
                  sec.description!,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColor.cD5D6D6,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  /// ─── Ticket Card ───
  Widget _buildTicketCard(Ticket ticket) {
    final bool isFree =
        ticket.isFree == true ||
        ticket.price == null ||
        ticket.price == "00" ||
        ticket.price == "0" ||
        ticket.price == "0.00";

    final priceStr = isFree
        ? "Free"
        : (ticket.price!.startsWith('\$')
              ? ticket.price!
              : '\$${ticket.price}');

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A24),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF2490FF).withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticket.name ?? "Standard Ticket",
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  ticket.quantity != null
                      ? "${ticket.quantity} Available"
                      : "Open registration",
                  style: TextStyle(fontSize: 12.sp, color: Colors.white54),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: isFree
                  ? const Color(0xFF00C853).withOpacity(0.15)
                  : const Color(0xFF2490FF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              priceStr,
              style: TextStyle(
                fontSize: 15.sp,
                color: isFree
                    ? const Color(0xFF00E676)
                    : const Color(0xFF2490FF),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ─── Organization Card ───
  Widget _buildOrganizationCard(Organization org) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A24),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: const Color(0xFF2490FF).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.business_rounded,
              color: const Color(0xFF2490FF),
              size: 22.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Organized by",
                  style: TextStyle(fontSize: 11.sp, color: Colors.white54),
                ),
                SizedBox(height: 2.h),
                Text(
                  org.name ?? "Organizer",
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (org.email != null)
                  Text(
                    org.email!,
                    style: TextStyle(fontSize: 12.sp, color: AppColor.cD5D6D6),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ─── Bottom Action Bar ───
  Widget _buildBottomActionBar(Data eventData) {
    final bool isAlreadyJoined = eventData.isJoined == true;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF061115),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.6),
              offset: const Offset(0, -4),
              blurRadius: 16,
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 50.h,
            child: isAlreadyJoined
                ? Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E382B),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: const Color(0xFF00E676).withOpacity(0.4),
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: const Color(0xFF00E676),
                            size: 20.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "Already Joined",
                            style: TextStyle(
                              color: const Color(0xFF00E676),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          TextButton(
                            onPressed: () => _leaveEvent(eventData),
                            child: Text(
                              "Leave",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14.sp,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ValueListenableBuilder<bool>(
                    valueListenable: _joinBusy,
                    builder: (context, isLoading, _) {
                      return ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _handleJoinEvent(eventData),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2490FF),
                          disabledBackgroundColor: const Color(0xFF1F3547),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          elevation: 0,
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: 22.h,
                                width: 22.h,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                "Join Event",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  /// ─── Handle Join Event Process ───
  ///
  /// 1. Pick a ticket and enter its access code if it needs one.
  /// 2. Collect any required details the profile cannot answer.
  /// 3. Join. Free events finish here.
  /// 4. Paid events: open Stripe's payment sheet, then ask the server to
  ///    confirm the payment with Stripe before showing success.
  Future<void> _handleJoinEvent(Data eventData) async {
    if (_joinBusy.value || _slug.isEmpty) return;
    _joinBusy.value = true;
    try {
      final joinBody = await _buildJoinRequest(eventData);
      if (joinBody == null || !mounted) return;

      final response = await joinEventRxObj.joinEvent(_slug, body: joinBody);
      if (response == null) return; // The server's error was already shown.

      final outcome = JoinOutcome.fromResponse(response);
      if (!outcome.paymentRequired) {
        ToastUtil.showShortToast("You're registered for this event");
        return;
      }
      if (!outcome.canPay) {
        ToastUtil.showShortToast(
          "Payment couldn't be started. Please try again later.",
        );
        return;
      }

      final paid = await StripeService.instance.presentStripePaymentSheet(
        clientSecret: outcome.clientSecret!,
        publishableKey: outcome.publishableKey,
        merchantDisplayName: eventData.title ?? "Race Realm",
      );
      if (!paid) {
        ToastUtil.showShortToast(
          "Payment was not completed. You have not been charged.",
        );
        return;
      }

      final confirmed = await joinEventRxObj.confirmPayment(
        _slug,
        outcome.paymentIntentId!,
      );
      final data = confirmed?['data'];
      if (data is Map && data['is_joined'] == true) {
        ToastUtil.showShortToast("Payment confirmed. You're registered!");
      } else if (data is Map) {
        ToastUtil.showShortToast(
          "Payment is processing. We'll confirm your registration shortly.",
        );
      }
    } finally {
      _joinBusy.value = false;
      _onRefresh();
      myEventsRxObj.fetchMyEvents();
      homeSliderEventListRxObj.fetchHomeSliderEventsList();
    }
  }

  /// Returns the join request body, or null if the participant backed out.
  Future<Map<String, dynamic>?> _buildJoinRequest(Data eventData) async {
    final body = <String, dynamic>{};

    final tickets = availableTickets(eventData.tickets);
    if ((eventData.tickets ?? const []).isNotEmpty && tickets.isEmpty) {
      ToastUtil.showShortToast("Tickets for this event are sold out");
      return null;
    }
    if (tickets.isNotEmpty) {
      final ticket = tickets.length == 1
          ? tickets.first
          : await showTicketPicker(context, tickets);
      if (ticket == null || !mounted) return null;
      body['ticket_id'] = ticket.id;

      if (ticket.accessCodeEnabled ?? false) {
        final code = await showAccessCodeSheet(
          context,
          ticket.name ?? 'This ticket',
        );
        if (code == null || !mounted) return null;
        body['access_code'] = code;
      }

      if (ticketPriceLabel(ticket) != 'Free') {
        final choice = await showPromoCodeSheet(
          context,
          ticketName: ticket.name ?? 'Ticket',
          priceLabel: ticketPriceLabel(ticket),
          check: (code) async {
            try {
              return await PromoQuoteApi.instance.check(
                code: code,
                eventSlug: _slug,
                ticketId: ticket.id,
              );
            } catch (error) {
              throw promoErrorMessage(
                error,
                "Couldn't check the code. Try again.",
              );
            }
          },
        );
        if (choice == null || !mounted) return null;
        final promo = choice.quote;
        if (promo != null) body['promo_code'] = promo.code;
      }
    }

    final fields = (eventData.requiredAttendeeInfo ?? const [])
        .where((f) => (f.key ?? '').isNotEmpty)
        .toList();
    if (fields.isEmpty) return body;

    final user =
        getUserInfoRxObj.dataFetcher.valueOrNull?.data?.user ??
        (await getUserInfoRxObj.fetchUserInfo())?.data?.user;
    if (!mounted) return null;

    var answers = prefillAttendeeData(
      fields,
      AttendeeProfile(
        fullName: user?.firstName,
        email: user?.email,
        phoneNumber: user?.phoneNumber,
        gender: user?.gender,
        dateOfBirth: user?.dateOfBirth,
      ),
    );
    if (missingAttendeeFields(fields, answers).isNotEmpty) {
      final entered = await showAttendeeDetailsSheet(
        context,
        fields: fields,
        prefilled: answers,
      );
      if (entered == null || !mounted) return null;
      answers = entered;
    }

    body['attendee_data'] = answers;
    return body;
  }

  /// ─── Loading Shimmer ───
  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF0E1A24),
      highlightColor: const Color(0xFF1F3547),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 320.h,
              width: double.infinity,
              color: Colors.white,
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 24.h,
                    width: 100.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    height: 28.h,
                    width: 250.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    height: 180.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Container(
                    height: 100.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ─── Error State ───
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56.sp,
              color: Colors.redAccent,
            ),
            SizedBox(height: 16.h),
            Text(
              "Failed to load event details",
              style: TextStyle(
                fontSize: 18.sp,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "Please check your internet connection and try again.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.sp, color: Colors.white54),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: _onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2490FF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: const Text("Retry", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
