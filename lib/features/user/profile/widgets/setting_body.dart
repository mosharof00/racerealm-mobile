// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/helpers/session.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/custom_delete_account_widget.dart';
import 'package:aarongonzales01/common_widgets/custom_logout_widget.dart';
import 'package:aarongonzales01/features/devices/signed_in_devices_screen.dart';
import 'package:aarongonzales01/features/moderation/blocked_users_screen.dart';
import 'package:aarongonzales01/features/user/profile/model/personal_information_info_model.dart';
import 'package:aarongonzales01/features/user/profile/presentation/change_password_screen.dart';
import 'package:aarongonzales01/features/user/profile/presentation/daily_step_screen.dart';
import 'package:aarongonzales01/features/user/profile/widgets/setting_expandable_tile.dart';
import 'package:aarongonzales01/features/user/profile/widgets/setting_info_row.dart';
import 'package:aarongonzales01/features/user/profile/widgets/setting_item.dart';
import 'package:aarongonzales01/features/user/profile/widgets/setting_notif_tile.dart';
import 'package:aarongonzales01/features/user/profile/widgets/setting_trailing_helpers.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:google_fonts/google_fonts.dart';

/// The full scrollable body of the Settings screen.
/// Receives all state values and callbacks from [_SettingScreenState].
class SettingBody extends StatelessWidget {
  const SettingBody({
    super.key,
    // Section expand flags
    required this.accountExpanded,
    required this.appExpanded,
    required this.dataExpanded,
    required this.notifExpanded,
    // Animations
    required this.accountAnimation,
    required this.appAnimation,
    required this.dataAnimation,
    required this.notifAnimation,
    // Toggle callbacks
    required this.onToggleAccount,
    required this.onToggleApp,
    required this.onToggleData,
    required this.onToggleNotif,
    // Notif state
    required this.pushNotifEnabled,
    required this.emailNotifEnabled,
    required this.onPushChanged,
    required this.onEmailChanged,
    // App settings state
    required this.dailyStepGoal,
    required this.onDailyStepGoalChanged,
    required this.onTargetWeightChanged,
  });

  final bool accountExpanded;
  final bool appExpanded;
  final bool dataExpanded;
  final bool notifExpanded;
  final Animation<double> accountAnimation;
  final Animation<double> appAnimation;
  final Animation<double> dataAnimation;
  final Animation<double> notifAnimation;
  final VoidCallback onToggleAccount;
  final VoidCallback onToggleApp;
  final VoidCallback onToggleData;
  final VoidCallback onToggleNotif;
  final bool pushNotifEnabled;
  final bool emailNotifEnabled;
  final ValueChanged<bool> onPushChanged;
  final ValueChanged<bool> onEmailChanged;
  final int dailyStepGoal;
  final ValueChanged<int> onDailyStepGoalChanged;
  final ValueChanged<int> onTargetWeightChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CustomBackButton(),
              Text(
                "Settings",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 44.w),
            ],
          ),
          SizedBox(height: 32.h),

          // Account Settings
          StreamBuilder<PersonalInformationModel>(
            stream: getUserInfoRxObj.getUserInfoData,
            initialData: getUserInfoRxObj.dataFetcher.valueOrNull,
            builder: (context, snapshot) {
              final user = snapshot.data?.data?.user;
              final String username = user?.username ?? "N/A";
              final String email = user?.email ?? "N/A";

              return SettingExpandableTile(
                assetIcon: 'assets/images/account_setting.png',
                title: "Account Settings",
                isExpanded: accountExpanded,
                onToggle: onToggleAccount,
                animation: accountAnimation,
                children: [
                  SettingInfoRow(
                    icon: Icons.account_circle_outlined,
                    label: "Race Realm ID",
                    trailing: settingTrailingText(username),
                    showDivider: true,
                  ),
                  SettingInfoRow(
                    icon: Icons.mail_outline_rounded,
                    label: "Email",
                    trailing: settingTrailingText(email),
                    showDivider: true,
                  ),
                  SettingInfoRow(
                    icon: Icons.lock_outline_rounded,
                    label: "Password",
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        settingTrailingText("Set a Password"),
                        SizedBox(width: 6.w),
                        settingOrangeDot(),
                      ],
                    ),
                    showDivider: true,
                    onTap: () => Get.to(() => const ChangePasswordScreen()),
                  ),
                  SettingInfoRow(
                    icon: Icons.devices_rounded,
                    label: "Signed-in devices",
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 20.sp,
                    ),
                    showDivider: true,
                    onTap: () => Get.to(() => const SignedInDevicesScreen()),
                  ),
                  SettingInfoRow(
                    icon: Icons.block_rounded,
                    label: "Blocked users",
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 20.sp,
                    ),
                    showDivider: false,
                    onTap: () => Get.to(() => const BlockedUsersScreen()),
                  ),
                  // SettingInfoRow(
                  //   icon: Icons.link_rounded,
                  //   label: "Connect with Social Account",
                  //   trailing: Icon(
                  //     Icons.check_rounded,
                  //     color: Colors.white.withOpacity(0.7),
                  //     size: 20.sp,
                  //   ),
                  //   showDivider: false,
                  // ),
                ],
              );
            },
          ),

          // Personal Information
          SettingItem(
            iconWidget: Image.asset(
              'assets/images/profile.png',
              width: 22.w,
              height: 22.w,
              color: const Color(0xFF266FEF),
            ),
            title: "Personal Information",
            onTap: () =>
                NavigationService.navigateTo(Routes.personalInformationScreen),
          ),

          // App Settings
          StreamBuilder<PersonalInformationModel>(
            stream: getUserInfoRxObj.getUserInfoData,
            initialData: getUserInfoRxObj.dataFetcher.valueOrNull,
            builder: (context, snapshot) {
              final user = snapshot.data?.data?.user;
              // A new account stores 0, meaning "not set": show the default.
              final int savedGoal = user?.dailyStepGoal ?? 0;
              final int stepGoal = savedGoal > 0 ? savedGoal : dailyStepGoal;
              final double? targetWeight = double.tryParse(
                '${user?.targetWeight ?? ''}',
              );
              final String weightText = targetWeight != null && targetWeight > 0
                  ? "${targetWeight.round()} lbs"
                  : "Set";

              return SettingExpandableTile(
                assetIcon: 'assets/images/app_setting.png',
                title: "App Settings",
                isExpanded: appExpanded,
                onToggle: onToggleApp,
                animation: appAnimation,
                children: [
                  SettingInfoRow(
                    assetIcon: 'assets/images/daily_step.png',
                    label: "Daily Step Goal",
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        settingTrailingText("$stepGoal"),
                        SizedBox(width: 6.w),
                        settingOrangeDot(),
                      ],
                    ),
                    showDivider: true,
                    onTap: () async {
                      final v = await showDialog<int>(
                        context: context,
                        barrierDismissible: true,
                        builder: (_) =>
                            DailyStepScreen.steps(initialGoal: stepGoal),
                      );
                      if (v != null) onDailyStepGoalChanged(v);
                    },
                  ),
                  SettingInfoRow(
                    assetIcon: 'assets/images/target_weight.png',
                    label: "Target Weight",
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        settingTrailingText(weightText),
                        if (weightText != "Set") ...[
                          SizedBox(width: 6.w),
                          settingOrangeDot(),
                        ],
                      ],
                    ),
                    showDivider: false,
                    onTap: () async {
                      final v = await showDialog<int>(
                        context: context,
                        barrierDismissible: true,
                        builder: (_) =>
                            DailyStepScreen.weight(initialWeight: targetWeight),
                      );
                      if (v != null) onTargetWeightChanged(v);
                    },
                  ),
                ],
              );
            },
          ),

          // Data & Syncing
          // SettingExpandableTile(
          //   assetIcon: 'assets/images/data_synce.png',
          //   title: "Data & Syncing",
          //   isExpanded: dataExpanded,
          //   onToggle: onToggleData,
          //   animation: dataAnimation,
          //   children: [
          //     SettingInfoRow(
          //       icon: Icons.sync_rounded,
          //       label: "Data Sync",
          //       trailing: const SizedBox.shrink(),
          //       showDivider: true,
          //     ),
          //     SettingInfoRow(
          //       icon: Icons.devices_other_rounded,
          //       label: "Connect Devices",
          //       trailing: const SizedBox.shrink(),
          //       showDivider: false,
          //     ),
          //   ],
          // ),

          // Notification & Reminders
          StreamBuilder<PersonalInformationModel>(
            stream: getUserInfoRxObj.getUserInfoData,
            initialData: getUserInfoRxObj.dataFetcher.valueOrNull,
            builder: (context, snapshot) {
              final user = snapshot.data?.data?.user;
              final bool currentPush =
                  user?.pushNotification ?? pushNotifEnabled;
              final bool currentEmail =
                  user?.emailNotification ?? emailNotifEnabled;

              return SettingNotifTile(
                isExpanded: notifExpanded,
                onToggle: onToggleNotif,
                animation: notifAnimation,
                pushNotifEnabled: currentPush,
                emailNotifEnabled: currentEmail,
                onPushChanged: onPushChanged,
                onEmailChanged: onEmailChanged,
              );
            },
          ),

          // Privacy Policy
          SettingItem(
            iconWidget: Image.asset(
              'assets/images/privacy_policy.png',
              width: 22.w,
              height: 22.w,
              color: const Color(0xFF266FEF),
            ),
            title: "Privacy Policy",
            onTap: () =>
                NavigationService.navigateTo(Routes.privacyPolicyScreen),
          ),

          // Help and Support
          SettingItem(
            iconWidget: Image.asset(
              'assets/images/help_and_support.png',
              width: 22.w,
              height: 22.w,
              color: const Color(0xFF266FEF),
            ),
            title: "Help & Support",
            onTap: () =>
                NavigationService.navigateTo(Routes.helpAndSupportScreen),
          ),
          // Terms & Conditions
          SettingItem(
            iconWidget: Image.asset(
              'assets/images/term_and_condition.png',
              width: 22.w,
              height: 22.w,
              color: const Color(0xFF266FEF),
            ),
            title: "Terms & Conditions",
            onTap: () =>
                NavigationService.navigateTo(Routes.termsAndConditionsScreen),
          ),
          // Log Out
          SettingItem(
            iconWidget: SvgPicture.asset(
              'assets/images/logout.svg',
              width: 22.w,
              height: 22.w,
              colorFilter: const ColorFilter.mode(
                Color(0xFF266FEF),
                BlendMode.srcIn,
              ),
            ),
            title: "Log Out",
            onTap: () {
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (_) => CustomLogoutWidget(
                  onTap: () async {
                    // Revoke the token on the server when reachable,
                    // but always sign out on this device.
                    await logoutRxObj.logoutRx();
                    Session.end();
                  },
                  subtitle: "Are you sure want to Log Out",
                  title: "Log Out",
                ),
              );
            },
          ),

          // Delete Account
          SettingItem(
            iconWidget: Image.asset(
              'assets/images/delete.png',
              width: 22.w,
              height: 22.w,
              color: const Color(0xFFEF2626),
            ),
            title: "Delete Account",
            isDestructive: true,
            onTap: () {
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (_) => const CustomDeleteAccountWidget(),
              );
            },
          ),

          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
