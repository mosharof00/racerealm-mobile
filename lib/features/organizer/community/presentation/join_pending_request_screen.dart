import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_members_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/widgets/pending_request_card_widget.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class JoinPendingRequestScreen extends StatefulWidget {
  const JoinPendingRequestScreen({super.key});

  @override
  State<JoinPendingRequestScreen> createState() =>
      _JoinPendingRequestScreenState();
}

class _JoinPendingRequestScreenState extends State<JoinPendingRequestScreen> {
  String? _clubSlug;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && _clubSlug == null) {
      _clubSlug = args;
      clubMemberListRxObj.fetchClubMemberList(
        slug: _clubSlug!,
        scope: "pending",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: "Pending Requests",
        onBackTap: () => NavigationService.goBack,
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: clubMemberListRxObj.isLoading,
        builder: (context, isLoading, child) {
          if (isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColor.c2196F3),
            );
          }
          return StreamBuilder<ClubMembersListModel>(
            stream: clubMemberListRxObj.getClubMemberListData,
            builder: (context, snapshot) {
              final pendingList = snapshot.data?.data ?? [];

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    Text(
                      "${pendingList.length} Total Pending",
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        fontSize: 20.sp,
                        color: const Color(0xFFFFC107),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    if (pendingList.isEmpty)
                      Expanded(
                        child: Center(
                          child: Text(
                            "No pending requests found",
                            style: TextFontStyle.textStyle16InterW600.copyWith(
                              color: Colors.white60,
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: ListView.builder(
                          itemCount: pendingList.length,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            final member = pendingList[index];
                            final String name =
                                member.firstName ??
                                member.username ??
                                "Unknown User";
                            final String location =
                                member.location ?? "Unknown Location";
                            final String time = member.requestedAt != null
                                ? DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(member.requestedAt!)
                                : "Recently";
                            final String image =
                                (member.avatar != null &&
                                    member.avatar!.isNotEmpty)
                                ? member.avatar!
                                : "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop";

                            return PendingRequestCardWidget(
                              name: name,
                              location: location,
                              time: time,
                              image: image,
                              onAccept: () async {
                                if (_clubSlug != null &&
                                    member.username != null) {
                                  bool success = await acceptJoinRequestRxObj
                                      .acceptJoinRequestRx(
                                        _clubSlug!,
                                        member.username!,
                                      );
                                  if (success) {
                                    clubMemberListRxObj.fetchClubMemberList(
                                      slug: _clubSlug!,
                                      scope: "pending",
                                    );
                                  }
                                }
                              },
                              onDecline: () async {
                                if (_clubSlug != null &&
                                    member.username != null) {
                                  bool success = await rejectJoinRequestRxObj
                                      .rejectJoinRequestRx(
                                        _clubSlug!,
                                        member.username!,
                                      );
                                  if (success) {
                                    clubMemberListRxObj.fetchClubMemberList(
                                      slug: _clubSlug!,
                                      scope: "pending",
                                    );
                                  }
                                }
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
