import 'package:aarongonzales01/features/user/profile/model/personal_information_info_model.dart';
import 'package:aarongonzales01/features/user/profile/widgets/profile_header_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/profile_menu_list_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/profile_role_switch_widget.dart';
import 'package:aarongonzales01/features/user/profile/widgets/profile_stats_grid_widget.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isParticipant = true;

  @override
  void initState() {
    super.initState();
    // Refresh on every visit so the screen is always up-to-date
    getUserInfoRxObj.fetchUserInfo();
    userStatisticsRxObj.fetchUserStatistics();
  }

  /// Returns a formatted member-since string from a DateTime or ISO timestamp.
  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return '';
    if (timestamp is DateTime) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return 'Member since ${timestamp.day.toString().padLeft(2, '0')} ${months[timestamp.month - 1]} ${timestamp.year}';
    }
    final str = timestamp.toString();
    if (str.isEmpty) return '';
    try {
      final dt = DateTime.parse(str);
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return 'Member since ${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      try {
        final dt = DateTime.parse(str.split(' ').first);
        const months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        return 'Member since ${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
      } catch (_) {
        return '';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PersonalInformationModel>(
      stream: getUserInfoRxObj.dataFetcher.stream,
      initialData: getUserInfoRxObj.dataFetcher.valueOrNull,
      builder: (context, snapshot) {
        final userInfo = snapshot.data;
        final user = userInfo?.data?.user;
        final isLoading = !snapshot.hasData;
        final displayName =
            (user?.firstName?.isNotEmpty == true
                ? user!.firstName!
                : user?.username) ??
            '';
        final memberSince = _formatTimestamp(
          user?.createdAt ?? userInfo?.timestamp,
        );

        return Scaffold(
          backgroundColor: const Color(0xFF061115),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Header (Top Bar + Avatar + Name + Member Since)
                  ProfileHeaderWidget(
                    user: user,
                    isLoading: isLoading,
                    displayName: displayName,
                    memberSince: memberSince,
                  ),
                  SizedBox(height: 24.h),

                  // 2. Grid of Stats
                  const ProfileStatsGridWidget(),
                  SizedBox(height: 24.h),

                  // 3. Menu Items List
                  const ProfileMenuListWidget(),
                  SizedBox(height: 12.h),

                  // 4. Switch Profile Toggle
                  ProfileRoleSwitchWidget(
                    isParticipant: _isParticipant,
                    onParticipantSelected: () {
                      setState(() {
                        _isParticipant = true;
                      });
                    },
                    onOrganizerSelected: () {
                      setState(() {
                        _isParticipant = false;
                      });
                      NavigationService.navigateToReplacement(
                        Routes.chooseRoleScreen,
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
