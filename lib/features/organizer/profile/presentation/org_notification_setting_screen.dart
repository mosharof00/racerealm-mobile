import 'package:aarongonzales01/features/organizer/profile/model/OrgNotificationModel.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/notification_setting_tile.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrgNotificationSettingScreen extends StatefulWidget {
  const OrgNotificationSettingScreen({super.key});

  @override
  State<OrgNotificationSettingScreen> createState() =>
      _OrgNotificationSettingScreenState();
}

class _OrgNotificationSettingScreenState
    extends State<OrgNotificationSettingScreen> {
  bool _newRegistrations = true;
  bool _completionUpdates = true;
  bool _paymentNotifications = true;
  bool _certificateGeneration = true;
  bool _communityActivity = true;

  @override
  void initState() {
    super.initState();
    getOrgNotificationRxObj.fetchOrgNotification();
  }

  String _getDescriptionForType(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('registration')) {
      return "Get notified when someone joins your event";
    } else if (lower.contains('completion')) {
      return "Track when participants complete challenges";
    } else if (lower.contains('payment') || lower.contains('revenue')) {
      return "Receive alerts for new payments and revenue";
    } else if (lower.contains('certificate')) {
      return "Know when certificates are auto-generated";
    } else if (lower.contains('community') || lower.contains('club')) {
      return "Updates from your clubs and groups";
    }
    return "Receive alerts and updates for $text";
  }

  String _getTypeKey(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('registration')) {
      return "new_participant_registrations";
    } else if (lower.contains('completion')) {
      return "event_completion_updates";
    } else if (lower.contains('payment') || lower.contains('revenue')) {
      return "payment_notifications";
    } else if (lower.contains('certificate')) {
      return "certificate_generation";
    } else if (lower.contains('community') || lower.contains('club')) {
      return "community_activity";
    }
    return lower.replaceAll(' ', '_');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: "Notification Setting",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: StreamBuilder<OrgNotificationModel>(
        stream: getOrgNotificationRxObj.dataFetcher.stream,
        initialData: getOrgNotificationRxObj.dataFetcher.valueOrNull,
        builder: (context, snapshot) {
          final settingsList = snapshot.data?.data?.notificationSettings;

          if (settingsList != null && settingsList.isNotEmpty) {
            for (var setting in settingsList) {
              final type = (setting.type ?? '').toLowerCase();
              final label = (setting.label ?? '').toLowerCase();
              final enabled = setting.enabled ?? true;

              if (type.contains('registration') ||
                  label.contains('registration')) {
                _newRegistrations = enabled;
              } else if (type.contains('completion') ||
                  label.contains('completion')) {
                _completionUpdates = enabled;
              } else if (type.contains('payment') ||
                  label.contains('payment') ||
                  type.contains('revenue')) {
                _paymentNotifications = enabled;
              } else if (type.contains('certificate') ||
                  label.contains('certificate')) {
                _certificateGeneration = enabled;
              } else if (type.contains('community') ||
                  label.contains('community') ||
                  type.contains('club')) {
                _communityActivity = enabled;
              }
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 7.h),
              child: Column(
                children: settingsList.map((setting) {
                  final type = (setting.type ?? '').toLowerCase();
                  final label = (setting.label ?? '').toLowerCase();

                  bool currentValue = setting.enabled ?? true;
                  if (type.contains('registration') ||
                      label.contains('registration')) {
                    currentValue = _newRegistrations;
                  } else if (type.contains('completion') ||
                      label.contains('completion')) {
                    currentValue = _completionUpdates;
                  } else if (type.contains('payment') ||
                      label.contains('payment') ||
                      type.contains('revenue')) {
                    currentValue = _paymentNotifications;
                  } else if (type.contains('certificate') ||
                      label.contains('certificate')) {
                    currentValue = _certificateGeneration;
                  } else if (type.contains('community') ||
                      label.contains('community') ||
                      type.contains('club')) {
                    currentValue = _communityActivity;
                  }

                  return NotificationSettingTile(
                    title: setting.label ?? setting.type ?? "",
                    description: _getDescriptionForType(
                      setting.label ?? setting.type ?? "",
                    ),
                    value: currentValue,
                    onChanged: (val) async {
                      setState(() {
                        setting.enabled = val;
                        if (type.contains('registration') ||
                            label.contains('registration')) {
                          _newRegistrations = val;
                        } else if (type.contains('completion') ||
                            label.contains('completion')) {
                          _completionUpdates = val;
                        } else if (type.contains('payment') ||
                            label.contains('payment') ||
                            type.contains('revenue')) {
                          _paymentNotifications = val;
                        } else if (type.contains('certificate') ||
                            label.contains('certificate')) {
                          _certificateGeneration = val;
                        } else if (type.contains('community') ||
                            label.contains('community') ||
                            type.contains('club')) {
                          _communityActivity = val;
                        }
                      });
                      final typeKey =
                          setting.type != null && setting.type!.isNotEmpty
                          ? setting.type!
                          : _getTypeKey(setting.label ?? "");
                      await toggleNotificationRxObj.toggleNotification(typeKey);
                    },
                  );
                }).toList(),
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 7.h),
            child: Column(
              children: [
                NotificationSettingTile(
                  title: "New Participant Registrations",
                  description: "Get notified when someone joins your event",
                  value: _newRegistrations,
                  onChanged: (val) async {
                    setState(() => _newRegistrations = val);
                    await toggleNotificationRxObj.toggleNotification(
                      "new_participant_registrations",
                    );
                  },
                ),
                NotificationSettingTile(
                  title: "Event Completion Updates",
                  description: "Track when participants complete challenges",
                  value: _completionUpdates,
                  onChanged: (val) async {
                    setState(() => _completionUpdates = val);
                    await toggleNotificationRxObj.toggleNotification(
                      "event_completion_updates",
                    );
                  },
                ),
                NotificationSettingTile(
                  title: "Payment Notifications",
                  description: "Receive alerts for new payments and revenue",
                  value: _paymentNotifications,
                  onChanged: (val) async {
                    setState(() => _paymentNotifications = val);
                    await toggleNotificationRxObj.toggleNotification(
                      "payment_notifications",
                    );
                  },
                ),
                NotificationSettingTile(
                  title: "Certificate Generation",
                  description: "Know when certificates are auto-generated",
                  value: _certificateGeneration,
                  onChanged: (val) async {
                    setState(() => _certificateGeneration = val);
                    await toggleNotificationRxObj.toggleNotification(
                      "certificate_generation",
                    );
                  },
                ),
                NotificationSettingTile(
                  title: "Community Activity",
                  description: "Updates from your clubs and groups",
                  value: _communityActivity,
                  onChanged: (val) async {
                    setState(() => _communityActivity = val);
                    await toggleNotificationRxObj.toggleNotification(
                      "community_activity",
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
