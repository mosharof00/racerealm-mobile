import 'package:aarongonzales01/features/organizer/profile/model/achievements_list_model.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/achievement_card.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:aarongonzales01/networks/endpoints.dart' as endpoints;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class OrgAchievementsScreen extends StatefulWidget {
  const OrgAchievementsScreen({super.key});

  @override
  State<OrgAchievementsScreen> createState() => _OrgAchievementsScreenState();
}

class _OrgAchievementsScreenState extends State<OrgAchievementsScreen> {
  @override
  void initState() {
    super.initState();
    achievementsListRxObj.fetchAchievementsList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: "Achievements",
        onBackTap: () {
          Navigator.pop(context);
        },
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: achievementsListRxObj.isLoading,
        builder: (context, isLoading, _) {
          return StreamBuilder<AchievementsListModel>(
            stream: achievementsListRxObj.getAchievementsListData,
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
                        'Failed to load achievements',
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
                        onPressed: () =>
                            achievementsListRxObj.fetchAchievementsList(),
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

              final badges = snapshot.data?.data?.badges ?? [];

              if (badges.isEmpty) {
                return RefreshIndicator(
                  color: const Color(0xFF266FEF),
                  backgroundColor: const Color(0xFF061115),
                  onRefresh: () async =>
                      achievementsListRxObj.fetchAchievementsList(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.7,
                      alignment: Alignment.center,
                      child: Text(
                        'No achievements found',
                        style: GoogleFonts.inter(
                          color: Colors.white54,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                color: const Color(0xFF266FEF),
                backgroundColor: const Color(0xFF061115),
                onRefresh: () async =>
                    achievementsListRxObj.fetchAchievementsList(),
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  itemCount: badges.length,
                  itemBuilder: (context, index) {
                    final badge = badges[index];
                    final String title = badge.title ?? '';

                    String subtitle = '';
                    if (badge.description != null &&
                        badge.description!.isNotEmpty) {
                      subtitle = badge.description!;
                    } else if (badge.completedAt != null) {
                      subtitle =
                          "Unlocked ${DateFormat('MMM yyyy').format(badge.completedAt!)}";
                    }

                    return AchievementCard(
                      icon: _buildBadgeIcon(badge.icon, index),
                      title: title,
                      subtitle: subtitle,
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBadgeIcon(String? iconUrl, int index) {
    final List<Color> badgeColors = [
      const Color(0xFFE9B981),
      Colors.amber,
      Colors.blue,
      Colors.purple,
      Colors.green,
    ];
    final color = badgeColors[index % badgeColors.length];

    if (iconUrl != null && iconUrl.isNotEmpty) {
      String fullUrl = iconUrl;
      if (!fullUrl.startsWith('http') && !fullUrl.startsWith('assets/')) {
        fullUrl =
            "${endpoints.imageUrl}/${fullUrl.startsWith('/') ? fullUrl.substring(1) : fullUrl}";
      }

      if (fullUrl.startsWith('http')) {
        return ClipOval(
          child: CachedNetworkImage(
            imageUrl: fullUrl,
            width: 30.w,
            height: 30.w,
            fit: BoxFit.cover,
            placeholder: (context, url) => Center(
              child: SizedBox(
                width: 16.w,
                height: 16.w,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              ),
            ),
            errorWidget: (context, url, error) =>
                Icon(Icons.emoji_events, color: color, size: 30.sp),
          ),
        );
      }
    }

    return Icon(Icons.emoji_events, color: color, size: 30.sp);
  }
}
