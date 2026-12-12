import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/profile/model/email_details_model.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class EmailPreviewScreen extends StatefulWidget {
  final String emailId;

  const EmailPreviewScreen({super.key, required this.emailId});

  @override
  State<EmailPreviewScreen> createState() => _EmailPreviewScreenState();
}

class _EmailPreviewScreenState extends State<EmailPreviewScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.emailId.isNotEmpty) {
      emailDetailsRxObj.fetchEmailDetails(widget.emailId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        onBackTap: () {
          NavigationService.goBack;
        },
        title: "Email Preview",
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: emailDetailsRxObj.isLoading,
        builder: (context, isLoading, _) {
          return StreamBuilder<EmailDetailsModel>(
            stream: emailDetailsRxObj.getEmailDetailsData,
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
                        'Failed to load email details',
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
                        onPressed: () =>
                            emailDetailsRxObj.fetchEmailDetails(widget.emailId),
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

              final detail = snapshot.data?.data;
              return _buildContent(detail);
            },
          );
        },
      ),
    );
  }

  Widget _buildContent(Data? detail) {
    final recipientName = detail?.event?.title ?? detail?.audienceTitle ?? '—';
    final recipientLabel = detail?.recipientLabel ?? '';
    final subject = detail?.subject ?? '—';
    final message = detail?.message ?? '';
    final status = detail?.status;
    final createdAt = detail?.createdAt;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge (if available)
          if (status != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: status.toLowerCase() == 'sent'
                        ? const Color(0xFF0D3B2E)
                        : const Color(0xFF2A1F0D),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        status.toLowerCase() == 'sent'
                            ? Icons.check_circle_outline
                            : Icons.schedule,
                        color: status.toLowerCase() == 'sent'
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                        size: 14.sp,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        status[0].toUpperCase() + status.substring(1),
                        style: TextStyle(
                          color: status.toLowerCase() == 'sent'
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (createdAt != null)
                  Text(
                    DateFormat('MMM d, yyyy • h:mm a').format(createdAt),
                    style: TextFontStyle.textStyle14InterW400.copyWith(
                      color: Colors.white38,
                      fontSize: 11.sp,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 16.h),
          ],

          // To Card
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
            decoration: BoxDecoration(
              color: const Color(0xFF1B232A),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0x0DFFFFFF), width: 1.w),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 6.h),
                  padding: EdgeInsets.all(12.w),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0E1E26),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.people_outline,
                    color: AppColor.c2196F3,
                    size: 20.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "To",
                        style: TextFontStyle.textStyle14InterW400.copyWith(
                          color: Colors.white38,
                          fontSize: 12.sp,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        recipientName,
                        style: TextFontStyle.textStyle16InterW600.copyWith(
                          color: Colors.white,
                          fontSize: 15.sp,
                        ),
                      ),
                      if (recipientLabel.isNotEmpty) ...[
                        SizedBox(height: 6.h),
                        Text(
                          recipientLabel,
                          style: TextFontStyle.textStyle14InterW400.copyWith(
                            color: Colors.white38,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Subject Card
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: 16.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
            decoration: BoxDecoration(
              color: const Color(0xFF1B232A),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0x0DFFFFFF), width: 1.w),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Subject",
                  style: TextFontStyle.textStyle14InterW400.copyWith(
                    color: Colors.white38,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  subject,
                  style: TextFontStyle.textStyle16InterW600.copyWith(
                    color: Colors.white,
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ),
          ),

          // Message Preview Card
          Container(
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFF1B232A),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0x0DFFFFFF), width: 1.w),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    color: const Color(0xFF1B232A),
                    child: Text(
                      "Message Preview",
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        color: Colors.white,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  Container(height: 1.h, color: const Color(0x0DFFFFFF)),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 20.h,
                    ),
                    color: const Color(0xFF141C22),
                    child: message.isEmpty
                        ? Text(
                            'No message content',
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: Colors.white38,
                              fontSize: 13.sp,
                            ),
                          )
                        : Text(
                            message,
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: Colors.white70,
                              fontSize: 13.sp,
                              height: 1.5,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
