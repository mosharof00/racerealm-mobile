import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/features/user/social/model/get_club_list_model.dart'
    as club;
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'club_card.dart';
import 'social_post_card.dart';

/// The list under the social screen's tabs: Feed, Following, Club, My post.
class SocialPostList extends StatelessWidget {
  final int selectedTab;
  final ScrollController scrollController;

  const SocialPostList({
    super.key,
    required this.selectedTab,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    switch (selectedTab) {
      case 0:
        return _PostFeed(
          key: const ValueKey('feed'),
          isLoading: getFeedListRxObj.isLoading,
          isLoadMore: getFeedListRxObj.isLoadMore,
          stream: getFeedListRxObj.getFeedListData,
          onRefresh: () => getFeedListRxObj.fetchFeedList(perPage: 10),
          emptyText:
              'No posts yet. Follow runners and join clubs to fill your feed.',
          scrollController: scrollController,
        );
      case 1:
        return _PostFeed(
          key: const ValueKey('following'),
          isLoading: getFollowingFeedListRxObj.isLoading,
          isLoadMore: getFollowingFeedListRxObj.isLoadMore,
          stream: getFollowingFeedListRxObj.getFollowingFeedListData,
          onRefresh: () =>
              getFollowingFeedListRxObj.fetchFollowingFeedList(perPage: 10),
          emptyText: 'Posts from people you follow show up here.',
          scrollController: scrollController,
        );
      case 2:
        return _clubs();
      default:
        return _PostFeed(
          key: const ValueKey('mine'),
          isLoading: myPostsRxObj.isLoading,
          isLoadMore: myPostsRxObj.isLoadMore,
          stream: myPostsRxObj.getMyPostsData,
          onRefresh: () => myPostsRxObj.fetchMyPosts(perPage: 10),
          emptyText: 'You haven\'t posted yet. Tap "Add post" to share a run.',
          scrollController: scrollController,
          isMine: true,
        );
    }
  }

  Widget _clubs() {
    return ValueListenableBuilder<bool>(
      valueListenable: getClubListRxObj.isLoading,
      builder: (context, isLoading, child) {
        if (isLoading) return const _Spinner();
        return StreamBuilder<club.GetClubListModel>(
          stream: getClubListRxObj.getClubListData,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _Message(
                'Couldn\'t load clubs.',
                onRetry: getClubListRxObj.fetchClubList,
              );
            }
            if (!snapshot.hasData) return const _Spinner();
            final clubs = snapshot.data?.data?.clubs ?? [];
            if (clubs.isEmpty) return const _Message('No clubs found.');
            return ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 150.h),
              itemCount: clubs.length,
              itemBuilder: (context, index) => ClubCard(club: clubs[index]),
            );
          },
        );
      },
    );
  }
}

class _PostFeed extends StatelessWidget {
  const _PostFeed({
    super.key,
    required this.isLoading,
    required this.isLoadMore,
    required this.stream,
    required this.onRefresh,
    required this.emptyText,
    required this.scrollController,
    this.isMine = false,
  });

  final ValueNotifier<bool> isLoading;
  final ValueNotifier<bool> isLoadMore;
  final Stream<GetFeedListModel> stream;
  final Future<void> Function() onRefresh;
  final String emptyText;
  final ScrollController scrollController;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isLoading,
      builder: (context, loading, child) {
        if (loading) return const _Spinner();
        return StreamBuilder<GetFeedListModel>(
          stream: stream,
          builder: (context, snapshot) {
            if (snapshot.hasError && !snapshot.hasData) {
              return _Message('Couldn\'t load posts.', onRetry: onRefresh);
            }
            if (!snapshot.hasData) return const _Spinner();
            final posts = snapshot.data?.data?.posts ?? [];
            return RefreshIndicator(
              color: AppColor.c2196F3,
              onRefresh: onRefresh,
              child: posts.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_Message(emptyText)],
                    )
                  : ListView.builder(
                      controller: scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        left: 16.w,
                        right: 16.w,
                        bottom: 150.h,
                      ),
                      itemCount: posts.length + 1,
                      itemBuilder: (context, index) {
                        if (index == posts.length) {
                          return ValueListenableBuilder<bool>(
                            valueListenable: isLoadMore,
                            builder: (context, more, child) => more
                                ? const _Spinner()
                                : const SizedBox.shrink(),
                          );
                        }
                        final post = posts[index];
                        return SocialPostCard(
                          key: ValueKey(post.slug),
                          post: post,
                          isMyPost: isMine || post.isOwnPost == true,
                        );
                      },
                    ),
            );
          },
        );
      },
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: CircularProgressIndicator(color: AppColor.c2196F3)),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(32.w, 80.h, 32.w, 32.h),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 15.sp,
            height: 1.4,
          ),
        ),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
