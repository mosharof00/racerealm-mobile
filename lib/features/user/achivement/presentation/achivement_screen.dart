// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/achivement/model/achievements_model.dart';
import 'package:aarongonzales01/features/user/achivement/model/certificates_model.dart'
    as cert_model;
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/helpers/url_lunch.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:aarongonzales01/networks/endpoints.dart' as endpoints;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AchivementScreen extends StatefulWidget {
  const AchivementScreen({super.key});

  @override
  State<AchivementScreen> createState() => _AchivementScreenState();
}

class _AchivementScreenState extends State<AchivementScreen> {
  int _selectedTabIndex = 0; // 0 for Badges, 1 for Certificates

  @override
  void initState() {
    super.initState();
    achievementsRxObj.fetchAchievements();
    certificatesRxObj.fetchCertificates();
  }

  Future<void> _downloadCertificate(String? rawUrl) async {
    if (rawUrl == null || rawUrl.trim().isEmpty) {
      ToastUtil.showShortToast('No certificate file available for download');
      return;
    }

    String fileUrl = rawUrl.trim();
    if (!fileUrl.startsWith('http://') && !fileUrl.startsWith('https://')) {
      fileUrl =
          "${endpoints.imageUrl}/${fileUrl.startsWith('/') ? fileUrl.substring(1) : fileUrl}";
    }

    try {
      final uri = Uri.parse(fileUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        urlLunch(fileUrl);
      }
    } catch (e) {
      try {
        urlLunch(fileUrl);
      } catch (err) {
        ToastUtil.showShortToast('Could not download certificate');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115), // Deep premium background color
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    'Achievements',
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

            // ── Tab Selection Row ──────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: StreamBuilder<AchievementsModel>(
                stream: achievementsRxObj.getAchievementsData,
                builder: (context, achSnapshot) {
                  return StreamBuilder<cert_model.CertificatesModel>(
                    stream: certificatesRxObj.getCertificatesData,
                    builder: (context, certSnapshot) {
                      final achData = achSnapshot.data?.data;
                      final badgesCount =
                          achData?.badgesCount ?? achData?.badges?.length ?? 0;
                      final certData = certSnapshot.data?.data;
                      final certsCount =
                          certData?.total ??
                          certData?.certificates?.length ??
                          achData?.certificatesCount ??
                          0;

                      return Row(
                        children: [
                          // Badges Tab
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedTabIndex = 0;
                                });
                              },
                              child: Container(
                                height: 44.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _selectedTabIndex == 0
                                      ? const Color(0xFF266FEF) // Active blue
                                      : const Color(
                                          0xFF131E25,
                                        ), // Inactive dark bg
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  'Badges ($badgesCount)',
                                  style: GoogleFonts.inter(
                                    color: _selectedTabIndex == 0
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.55),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),

                          // Certificates Tab
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedTabIndex = 1;
                                });
                              },
                              child: Container(
                                height: 44.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _selectedTabIndex == 1
                                      ? const Color(0xFF266FEF) // Active blue
                                      : const Color(
                                          0xFF131E25,
                                        ), // Inactive dark bg
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Text(
                                  'Certificates ($certsCount)',
                                  style: GoogleFonts.inter(
                                    color: _selectedTabIndex == 1
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.55),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(height: 28.h),

            // ── Tab Content ────────────────────────────────────────────
            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildBadgesStreamView()
                  : _buildCertificatesStreamView(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Badges Stream View ─────────────────────────────────────────────────────
  Widget _buildBadgesStreamView() {
    return ValueListenableBuilder<bool>(
      valueListenable: achievementsRxObj.isLoading,
      builder: (context, isLoading, _) {
        return StreamBuilder<AchievementsModel>(
          stream: achievementsRxObj.getAchievementsData,
          builder: (context, snapshot) {
            if (isLoading && !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF266FEF)),
              );
            }

            if (snapshot.hasError && !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Failed to load badges',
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
                      onPressed: () => achievementsRxObj.fetchAchievements(),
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
            final badges = data?.badges ?? [];
            final nextMilestone = data?.nextMilestone;

            return RefreshIndicator(
              color: const Color(0xFF266FEF),
              backgroundColor: const Color(0xFF091115),
              onRefresh: () async => achievementsRxObj.fetchAchievements(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Horizontally Scrollable Badges List
                    if (badges.isEmpty)
                      Container(
                        height: 144.h,
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(horizontal: 20.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF091115),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.04),
                            width: 1.w,
                          ),
                        ),
                        child: Text(
                          'No badges earned yet',
                          style: GoogleFonts.inter(
                            color: Colors.white54,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 144.h,
                        child: ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: badges.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(width: 12.w),
                          itemBuilder: (context, index) {
                            final badge = badges[index];
                            return Container(
                              width: 104.w,
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFF091115),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: const Color(
                                    0xFF266FEF,
                                  ).withOpacity(0.4),
                                  width: 1.5.w,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _buildBadgeIcon(badge.icon, index),
                                  SizedBox(height: 14.h),
                                  Text(
                                    badge.title ?? '',
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      color: Colors.white,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    SizedBox(height: 36.h),

                    // Next Milestone Info
                    if (nextMilestone != null)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Next Milestone',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            _buildMilestoneCard(nextMilestone),
                          ],
                        ),
                      ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Certificates Stream View ───────────────────────────────────────────────
  Widget _buildCertificatesStreamView() {
    return ValueListenableBuilder<bool>(
      valueListenable: certificatesRxObj.isLoading,
      builder: (context, isLoading, _) {
        return StreamBuilder<cert_model.CertificatesModel>(
          stream: certificatesRxObj.getCertificatesData,
          builder: (context, snapshot) {
            if (isLoading && !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF266FEF)),
              );
            }

            if (snapshot.hasError && !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Failed to load certificates',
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
                      onPressed: () => certificatesRxObj.fetchCertificates(),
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

            final certificates = snapshot.data?.data?.certificates ?? [];

            if (certificates.isEmpty) {
              return RefreshIndicator(
                color: const Color(0xFF266FEF),
                backgroundColor: const Color(0xFF091115),
                onRefresh: () async => certificatesRxObj.fetchCertificates(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  children: [
                    SizedBox(height: 100.h),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64.w,
                            height: 64.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFF131E25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.article_outlined,
                              color: Colors.white38,
                              size: 32.sp,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No certificates earned yet',
                            style: GoogleFonts.inter(
                              color: Colors.white54,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF266FEF),
              backgroundColor: const Color(0xFF091115),
              onRefresh: () async => certificatesRxObj.fetchCertificates(),
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                itemCount: certificates.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final cert = certificates[index];
                  final formattedDate = cert.issuedAt != null
                      ? DateFormat('MMM dd, yyyy').format(cert.issuedAt!)
                      : '';

                  return Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: const Color(0xFF091115),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.04),
                        width: 1.w,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Icon Badge style
                        Container(
                          width: 46.w,
                          height: 46.w,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2830),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.article_outlined,
                            color: const Color(0xFF266FEF),
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cert.title ?? 'Certificate',
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Row(
                                children: [
                                  if (formattedDate.isNotEmpty) ...[
                                    Text(
                                      formattedDate,
                                      style: GoogleFonts.inter(
                                        color: Colors.white.withOpacity(0.4),
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                    if (cert.id != null &&
                                        cert.id!.isNotEmpty) ...[
                                      SizedBox(width: 8.w),
                                      Container(
                                        width: 3.r,
                                        height: 3.r,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.4),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                    ],
                                  ],
                                  if (cert.id != null && cert.id!.isNotEmpty)
                                    Expanded(
                                      child: Text(
                                        cert.id!,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          color: Colors.white.withOpacity(0.4),
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (cert.fileUrl != null && cert.fileUrl!.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.file_download_outlined,
                              color: Colors.white.withOpacity(0.55),
                              size: 20.sp,
                            ),
                            onPressed: () => _downloadCertificate(cert.fileUrl),
                          ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ── Milestone Card ─────────────────────────────────────────────────────────
  Widget _buildMilestoneCard(NextMilestone milestone) {
    final currentRuns = milestone.currentRuns ?? 0;
    final targetRuns = milestone.targetRuns ?? 100;
    final percentage =
        milestone.currentPercentage ??
        (targetRuns > 0 ? ((currentRuns / targetRuns) * 100).toInt() : 0);
    final widthFactor = (percentage / 100.0).clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: const Color(0xFF101B20),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.white.withOpacity(0.04), width: 1.w),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: const Color(0xFF1E2830),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: _buildMilestoneIcon(milestone.icon),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title ?? 'Next Milestone',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6.h),
                // Progress bar
                Stack(
                  children: [
                    Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(3.r),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: widthFactor,
                      child: Container(
                        height: 6.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFF266FEF),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      milestone.description ?? 'Complete $targetRuns runs',
                      style: GoogleFonts.inter(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12.sp,
                      ),
                    ),
                    Text(
                      '$currentRuns/$targetRuns',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF266FEF),
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Badge Icon Builder ─────────────────────────────────────────────────────
  Widget _buildBadgeIcon(String? iconUrl, int index) {
    final List<Color> badgeColors = [
      const Color(0xFFFFB300), // Yellow
      const Color(0xFFFF5722), // Orange
      const Color(0xFF9C27B0), // Purple
      const Color(0xFF00ACC1), // Teal
      const Color(0xFF4CAF50), // Green
      const Color(0xFFE53935), // Red
    ];
    final color = badgeColors[index % badgeColors.length];

    if (iconUrl != null && iconUrl.isNotEmpty) {
      String fullUrl = iconUrl;
      if (!fullUrl.startsWith('http') && !fullUrl.startsWith('assets/')) {
        fullUrl =
            "${endpoints.imageUrl}/${fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl}";
      }

      if (fullUrl.startsWith('http')) {
        return Container(
          width: 48.w,
          height: 48.w,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8.r,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: fullUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Center(
                child: SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: color,
                  ),
                ),
              ),
              errorWidget: (context, url, error) =>
                  Icon(Icons.emoji_events, color: Colors.white, size: 24.sp),
            ),
          ),
        );
      }
    }

    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8.r,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(Icons.emoji_events, color: Colors.white, size: 24.sp),
    );
  }

  // ── Milestone Icon Builder ─────────────────────────────────────────────────
  Widget _buildMilestoneIcon(String? iconUrl) {
    if (iconUrl != null && iconUrl.isNotEmpty) {
      String fullUrl = iconUrl;
      if (!fullUrl.startsWith('http') && !fullUrl.startsWith('assets/')) {
        fullUrl =
            "${endpoints.imageUrl}/${fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl}";
      }

      if (fullUrl.startsWith('http')) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: CachedNetworkImage(
            imageUrl: fullUrl,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => Icon(
              Icons.insights_rounded,
              color: const Color(0xFF266FEF),
              size: 22.sp,
            ),
          ),
        );
      }
    }
    return Icon(
      Icons.insights_rounded,
      color: const Color(0xFF266FEF),
      size: 22.sp,
    );
  }
}
