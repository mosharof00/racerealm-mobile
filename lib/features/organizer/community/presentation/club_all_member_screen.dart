import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_textfield_widget.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_members_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/widgets/delete_member_dialog_widget.dart';
import 'package:aarongonzales01/features/organizer/community/widgets/member_card_widget.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClubAllMemberScreen extends StatefulWidget {
  const ClubAllMemberScreen({super.key});

  @override
  State<ClubAllMemberScreen> createState() => _ClubAllMemberScreenState();
}

class _ClubAllMemberScreenState extends State<ClubAllMemberScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _clubSlug;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && _clubSlug == null) {
      _clubSlug = args;
      clubMemberListRxObj.fetchClubMemberList(
        slug: _clubSlug!,
        scope: "approved",
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: "All Member",
        onBackTap: () {
          NavigationService.goBack;
        },
      ),
      body: SafeArea(
        child: ValueListenableBuilder<bool>(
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
                final allMembers = snapshot.data?.data ?? [];
                final filteredMembers = _searchQuery.isEmpty
                    ? allMembers
                    : allMembers.where((m) {
                        final name = (m.firstName ?? m.username ?? "")
                            .toLowerCase();
                        final location = (m.location ?? "").toLowerCase();
                        return name.contains(_searchQuery) ||
                            location.contains(_searchQuery);
                      }).toList();

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),
                      Text(
                        "${allMembers.length} Total Members",
                        style: TextFontStyle.textStyle16InterW600.copyWith(
                          fontSize: 20.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Search Bar
                      CustomTextfieldWidget(
                        hintText: "Search member",
                        controller: _searchController,
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColor.c797A7C,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      // Member List
                      if (filteredMembers.isEmpty)
                        Expanded(
                          child: Center(
                            child: Text(
                              "No members found",
                              style: TextFontStyle.textStyle16InterW600
                                  .copyWith(color: Colors.white60),
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: filteredMembers.length,
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final member = filteredMembers[index];
                              final String name =
                                  member.firstName ??
                                  member.username ??
                                  "Unknown Member";
                              final String location =
                                  member.location ?? "Unknown Location";
                              final String image =
                                  (member.avatar != null &&
                                      member.avatar!.isNotEmpty)
                                  ? member.avatar!
                                  : "https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1974&auto=format&fit=crop";

                              return MemberCardWidget(
                                name: name,
                                location: location,
                                image: image,
                                onOptionsTap: () {
                                  if (_clubSlug != null &&
                                      member.username != null) {
                                    showDialog(
                                      context: context,
                                      builder: (context) =>
                                          DeleteMemberDialogWidget(
                                            onConfirmDelete: () async {
                                              Navigator.pop(context);
                                              bool success =
                                                  await deleteMemberRxObj
                                                      .deleteMemberRx(
                                                        _clubSlug!,
                                                        member.username!,
                                                      );
                                              if (success) {
                                                clubMemberListRxObj
                                                    .fetchClubMemberList(
                                                      slug: _clubSlug!,
                                                      scope: "approved",
                                                    );
                                              }
                                            },
                                          ),
                                    );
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
      ),
    );
  }
}
