import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/model/email_list_model.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/mail_card.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class AllMailScreen extends StatefulWidget {
  const AllMailScreen({super.key});

  @override
  State<AllMailScreen> createState() => _AllMailScreenState();
}

class _AllMailScreenState extends State<AllMailScreen> {
  int _selectedMailIndex = -1;

  @override
  void initState() {
    super.initState();
    emailListRxObj.fetchEmailList();
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hour ago';
    if (diff.inDays < 7) return '${diff.inDays} day ago';
    return DateFormat('MMM d, yyyy').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "All mail",
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: emailListRxObj.isLoading,
        builder: (context, isLoading, _) {
          return StreamBuilder<EmailListModel>(
            stream: emailListRxObj.getEmailListData,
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
                      Icon(
                        Icons.mail_outline,
                        color: Colors.white24,
                        size: 48.sp,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Failed to load emails',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14.sp,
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
                        onPressed: () => emailListRxObj.fetchEmailList(),
                        child: Text(
                          'Retry',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final emails = snapshot.data?.data?.emails ?? [];

              if (emails.isEmpty) {
                return RefreshIndicator(
                  color: const Color(0xFF266FEF),
                  backgroundColor: const Color(0xFF061115),
                  onRefresh: () async => emailListRxObj.fetchEmailList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    children: [
                      SizedBox(height: 120.h),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.mail_outline,
                              color: Colors.white24,
                              size: 48.sp,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'No emails found',
                              style: TextFontStyle.textStyle14InterW500
                                  .copyWith(color: Colors.white54),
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
                backgroundColor: const Color(0xFF061115),
                onRefresh: () async => emailListRxObj.fetchEmailList(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  itemCount: emails.length,
                  itemBuilder: (context, index) {
                    final email = emails[index];
                    final name =
                        email.event?.title ?? email.audienceTitle ?? 'Email';
                    final message = email.subject ?? '';
                    final time = _formatTime(email.createdAt);

                    return MailCard(
                      name: name,
                      message: message,
                      time: time,
                      isSelected: _selectedMailIndex == index,
                      onTap: () {
                        setState(() {
                          _selectedMailIndex = index;
                        });
                        NavigationService.navigateTo(
                          Routes.emailPreviewScreen,
                          arguments: email.id?.toString() ?? '',
                        );
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          NavigationService.navigateTo(Routes.orgEmailSendScreen);
        },
        backgroundColor: AppColor.cCAF0F8,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        icon: Icon(Icons.edit_outlined, color: AppColor.c2196F3, size: 20.sp),
        label: Text(
          "Compose",
          style: TextFontStyle.textStyle14InterW500.copyWith(
            color: AppColor.c2196F3,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
