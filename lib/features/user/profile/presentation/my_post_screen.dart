// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/user/profile/model/my_posts_model.dart'
    as my_post;
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart'
    as feed;
import 'package:aarongonzales01/features/user/social/widgets/social_post_card.dart';
import 'package:aarongonzales01/features/user/social_media_add_post/presentation/social_media_post_screen.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class MyPostScreen extends StatefulWidget {
  const MyPostScreen({super.key});

  @override
  State<MyPostScreen> createState() => _MyPostScreenState();
}

class _MyPostScreenState extends State<MyPostScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    myPostsRxObj.fetchMyPosts(perPage: 10);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      myPostsRxObj.fetchMyPosts(isLoadMoreAction: true);
    }
  }

  feed.Post _mapToFeedPost(my_post.Post post) {
    String? formattedDate;
    if (post.createdAt != null) {
      formattedDate =
          my_post.createdAtValues.reverse[post.createdAt] ??
          post.createdAt.toString();
    }

    String? creatorName;
    if (post.postCreator?.name != null) {
      creatorName =
          my_post.nameValues.reverse[post.postCreator!.name] ??
          post.postCreator!.name.toString();
    }

    return feed.Post(
      slug: post.slug,
      caption: post.caption,
      images: post.images,
      videos: post.videos,
      likesCount: post.likesCount,
      commentsCount: post.commentsCount,
      isLiked: post.isLiked,
      shareLink: post.shareLink,
      createdAt: formattedDate,
      postCreator: post.postCreator != null
          ? feed.PostCreator(
              slug: post.postCreator!.slug,
              name: creatorName,
              avatar: post.postCreator!.avatar,
              isClub: post.postCreator!.isClub,
              isFollowing: post.postCreator!.isFollowing,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF061115),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1628), Color(0xFF0D1B38), Color(0xFF071020)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header (Back Button + Centered Title) ──────────────────
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 10.h,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const CustomBackButton(),
                        Text(
                          'My Posts',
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
                  SizedBox(height: 12.h),

                  // ── Stream & Loading View ─────────────────────────────────
                  Expanded(
                    child: ValueListenableBuilder<bool>(
                      valueListenable: myPostsRxObj.isLoading,
                      builder: (context, isLoading, _) {
                        return StreamBuilder<my_post.MyPostsModel>(
                          stream: myPostsRxObj.getMyPostsData,
                          builder: (context, snapshot) {
                            if (isLoading && !snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppColor.c2196F3,
                                ),
                              );
                            }

                            if (snapshot.hasError && !snapshot.hasData) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Failed to load posts',
                                      style: GoogleFonts.inter(
                                        color: Colors.white70,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColor.c2196F3,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          myPostsRxObj.fetchMyPosts(),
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

                            final posts = snapshot.data?.data?.posts ?? [];

                            if (posts.isEmpty) {
                              return _buildEmptyState();
                            }

                            return RefreshIndicator(
                              color: AppColor.c2196F3,
                              backgroundColor: const Color(0xFF091115),
                              onRefresh: () async =>
                                  myPostsRxObj.fetchMyPosts(perPage: 10),
                              child: ListView.builder(
                                controller: _scrollController,
                                physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics(),
                                ),
                                padding: EdgeInsets.only(
                                  left: 16.w,
                                  right: 16.w,
                                  top: 4.h,
                                  bottom: 120.h,
                                ),
                                itemCount: posts.length + 1,
                                itemBuilder: (context, index) {
                                  if (index == posts.length) {
                                    return ValueListenableBuilder<bool>(
                                      valueListenable: myPostsRxObj.isLoadMore,
                                      builder: (context, isLoadMore, _) {
                                        if (isLoadMore) {
                                          return const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 16.0,
                                            ),
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                color: AppColor.c2196F3,
                                              ),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    );
                                  }

                                  final post = posts[index];
                                  final mappedPost = _mapToFeedPost(post);

                                  return SocialPostCard(
                                    post: mappedPost,
                                    isFollowingTab: false,
                                    isMyPost: true,
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              // ── FLOATING ACTION BUTTON ─────────────────────────────────
              Positioned(
                bottom: 32.h,
                right: 20.w,
                child: GestureDetector(
                  onTap: () {
                    Get.to(() => const SocialMediaPostScreen());
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColor.c2196F3,
                      borderRadius: BorderRadius.circular(30.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColor.c2196F3.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit, color: Colors.white, size: 16.sp),
                        SizedBox(width: 8.w),
                        Text(
                          'Add post',
                          style: TextFontStyle.textStyle14InterW500.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      color: AppColor.c2196F3,
      backgroundColor: const Color(0xFF091115),
      onRefresh: () async => myPostsRxObj.fetchMyPosts(perPage: 10),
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
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF131E30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.post_add_rounded,
                    color: Colors.white38,
                    size: 36.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  'No posts yet',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40.w),
                  child: Text(
                    'Share your activities, achievements, and updates with the community!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13.sp,
                      height: 1.4,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.c2196F3,
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 12.h,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  onPressed: () {
                    Get.to(() => const SocialMediaPostScreen());
                  },
                  icon: Icon(Icons.add, color: Colors.white, size: 18.sp),
                  label: Text(
                    'Create Post',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
