// ignore_for_file: curly_braces_in_flow_control_structures, constant_identifier_names, unnecessary_string_interpolations

const String url = String.fromEnvironment('RACE_REALM_API_URL');
const String imageUrl = url;

final class NetworkConstants {
  NetworkConstants._();
  static const ACCEPT = "Accept";
  static const APP_KEY = "App-Key";
  static const ACCEPT_LANGUAGE = "Accept-Language";
  static const ACCEPT_LANGUAGE_VALUE = "pt";
  static const APP_KEY_VALUE = String.fromEnvironment("APP_KEY_VALUE");
  static const ACCEPT_TYPE = "application/json";
  static const AUTHORIZATION = "Authorization";
  static const CONTENT_TYPE = "content-Type";
}

final class Endpoints {
  Endpoints._();

  // --------------------- Role: Participant -----------------
  static String participantHomeApi() => "/v1/home";
  static String eventDetail(String eventSlug) =>
      "/v1/events/$eventSlug/participant";
  static String joinEvent(String eventSlug) => "/v1/events/$eventSlug/join";
  static String confirmEventPayment(String eventSlug) =>
      "/v1/events/$eventSlug/payment/confirm";

  // --------------------- Azizul Hakim -----------------
  static String register() => "/auth/register";
  static String refreshToken() => "/auth/refresh";
  static String registerVerifyOtp() => "/auth/verify-otp";
  static String resendOtp() => "/auth/resend-otp";
  static String login() => "/auth/login";
  static String logout() => "/auth/logout";
  static String deleteAccount() => "/user/delete-account";
  static String forgetPassword() => "/auth/forget-password";
  static String forgetPasswordVerifyOtp() => "/auth/verify-otp";
  static String resetPassword() => "/auth/reset-password";
  static String chooseRole() => "/user/update-profile";
  static String updatePassword() => "/user/update-password";
  static String getUserInfo() => "/user/user-info";
  static String privacyPolicy() => "/privacy-policy";
  static String helpAndSupport() => "/help-and-support";
  static String termsAndConditions() => "/terms-and-conditions";
  static String updateProfile() => "/user/update-profile";
  static String statistics() => "/v1/organizer/metrics";
  static String orgNotificationPreferences() =>
      "/user/notification-preferences";
  static String toggleNotificationPreference(String type) =>
      "/user/notification-preferences/toggle?type=$type";
  static String notifications({int page = 1, int perPage = 20}) =>
      "/user/notifications?page=$page&per_page=$perPage";
  static String readNotification(String id) => "/user/notifications/$id/read";
  static String readAllNotifications() => "/user/notifications/read-all";
  static String deleteNotification(String id) => "/user/notifications/$id";
  static String signedInDevices() => "/user/devices";
  static String signOutDevice(int id) => "/user/devices/$id";
  static String signOutAllDevices() => "/user/devices/sign-out-all";

  // moderation: report, hide, block
  static String reportPost(String slug) => "/v1/posts/$slug/report";
  static String hidePost(String slug) => "/v1/posts/$slug/hide";
  static String reportComment(int commentId) =>
      "/v1/posts/comments/$commentId/report";
  static String blockUser(String username) => "/v1/users/$username/block";
  static String blockedUsers() => "/user/blocked-users";

  static String shopCategories() => "/v1/shop/categories";
  static String startRace(String slug) => "/v1/events/$slug/race/start";
  static String stopRace(String slug) => "/v1/events/$slug/race/stop";
  static String productList({
    int? perPage,
    int? page,
    String? search,
    String? categorySlug,
  }) {
    String endpoint = "/v1/shop/items";
    final List<String> params = [];
    if (perPage != null) params.add("per_page=$perPage");
    if (page != null) params.add("page=$page");
    if (search != null && search.isNotEmpty) params.add("search=$search");
    if (categorySlug != null && categorySlug.isNotEmpty)
      params.add("category_slug=$categorySlug");
    if (params.isNotEmpty) {
      endpoint += "?${params.join("&")}";
    }
    return endpoint;
  }

  static String clubMembersList(String clubSlug, {String? scope}) {
    String endpoint = "/v1/clubs/$clubSlug/members";
    if (scope != null && scope.isNotEmpty) {
      endpoint += "?scope=$scope";
    }
    return endpoint;
  }

  static String getFeedList({int? perPage, int? page}) {
    String endpoint = "/v1/posts";
    final List<String> params = [];
    if (perPage != null) params.add("per_page=$perPage");
    if (page != null) params.add("page=$page");
    if (params.isNotEmpty) {
      endpoint += "?${params.join("&")}";
    }
    return endpoint;
  }

  static String followUser(String postCreatorSlug) =>
      "/v1/users/$postCreatorSlug/follow";
  static String followingsFeedList({int? perPage, int? page}) {
    String endpoint = "/v1/posts?scope=following_only";
    if (perPage != null) endpoint += "&per_page=$perPage";
    if (page != null) endpoint += "&page=$page";
    return endpoint;
  }

  static String getClubList({int? perPage}) {
    String endpoint = "/v1/clubs/browse";
    if (perPage != null) endpoint += "?per_page=$perPage";
    return endpoint;
  }

  static String joinClub(String clubSlug) => "/v1/clubs/$clubSlug/join";
  // --------------------- Azizul Hakim -----------------

  static String createEvent() => "/v1/events";
  static String clubCategoryList() => "/v1/clubs/categories";
  static String createClub() => "/v1/clubs";
  static String achievementsList() => "/v1/organizer/achievements";
  static String emailList() => "/v1/organizer/emails";
  static String emailSend() => "/v1/organizer/emails/send";
  static String updateClub(String clubSlug) => "/v1/clubs/$clubSlug";
  static String emailDetails(String emailId) => "/v1/organizer/emails/$emailId";
  static String clubList(String query, int page) => 
      "/v1/clubs?query=$query&page=$page&per_page=20";
  static String deleteClub(String clubSlug) => "/v1/clubs/$clubSlug";
  static String eventDetails(String eventSlug) => "/v1/events/$eventSlug";
  static String updateEvent(String eventSlug) => "/v1/events/$eventSlug";
  static String deleteEvent(String eventSlug) => "/v1/events/$eventSlug";
  static String duplicateEvent(String eventSlug) =>
      "/v1/events/$eventSlug/duplicate";
  static String exportEventParticipants(String eventSlug) =>
      "/v1/events/$eventSlug/participants/export";
  static String leaveEvent(String eventSlug) => "/v1/events/$eventSlug/leave";
  static String discoverEvents({
    String query = '',
    String? type,
    String? category,
    int page = 1,
  }) => Uri(
    path: "/v1/events",
    queryParameters: {
      'scope': 'discover',
      'per_page': '15',
      'page': '$page',
      if (query.trim().isNotEmpty) 'query': query.trim(),
      'type': ?type,
      'category': ?category,
    },
  ).toString();
  static String walletOverview() => "/v1/organizer/wallet";
  static String walletWithdraw() => "/v1/organizer/wallet/withdraw";
  static String walletCancel(int withdrawalId) =>
      "/v1/organizer/wallet/withdrawals/$withdrawalId/cancel";
  static String walletTransactions({String status = 'all', int page = 1}) =>
      Uri(
        path: "/v1/organizer/wallet/transactions",
        queryParameters: {'status': status, 'page': '$page', 'per_page': '15'},
      ).toString();
  static String clubShow(String clubSlug) => "/v1/clubs/$clubSlug";
  static String createSocialFeed() => "/v1/posts";
  static String deleteSocialFeed(String postSlug) => "/v1/posts/$postSlug";
  static String likeSocialFeed(String postSlug) => "/v1/posts/$postSlug/like";
  static String allComments(String postSlug) => "/v1/posts/$postSlug/comments";
  static String updateSocialPost(String postSlug) => "/v1/posts/$postSlug";
  static String pinPost(String postSlug) => "/v1/posts/$postSlug/pin";
  static String participantClub(String clubSlug) => "/v1/clubs/browse/$clubSlug";
  static String participantClubChallenges(String clubSlug) =>
      "/v1/clubs/browse/$clubSlug/challenges?per_page=20";
  static String joinChallenge(String challengeSlug) =>
      "/v1/challenges/$challengeSlug/join";
  static String leaveChallenge(String challengeSlug) =>
      "/v1/challenges/$challengeSlug/leave";
  static String likeComment(int commentId) =>
      "/v1/posts/comments/$commentId/like";
  static String deleteComment(int commentId) =>
      "/v1/posts/comments/$commentId";
  static String acceptJoinRequest(String clubSlug, String username) =>
      "/v1/clubs/$clubSlug/join-requests/$username/accept";
  static String rejectJoinRequest(String clubSlug, String username) =>
      "/v1/clubs/$clubSlug/join-requests/$username/reject";
  static String deleteMember(String clubSlug, String username) =>
      "/v1/clubs/$clubSlug/members/$username/delete";

  static String raceStatus(String slug, {String? raceStatus}) {
    if (raceStatus != null && raceStatus.isNotEmpty) {
      return "/v1/events/$slug/race/participants?race_status=${Uri.encodeComponent(raceStatus)}";
    }
    return "/v1/events/$slug/race/participants";
  }

  static String recordRace(String slug) => "/v1/events/$slug/race/record";

  static String perticipentDelete(String slugId) =>
      "/v1/events/$slugId/remove-participant";
  static String eventParticipants({
    required String eventSlug,
    String? query,
    int? page,
    int? perPage,
  }) {
    final List<String> params = ["event_slug=$eventSlug"];
    if (query != null && query.isNotEmpty) {
      params.add("query=$query");
    }
    if (page != null) {
      params.add("page=$page");
    }
    if (perPage != null) {
      params.add("per_page=$perPage");
    }
    return "/v1/events/organizer/participants?${params.join('&')}";
  }

  static String clubChallengeList({String? clubSlug, int? perPage, int? page}) {
    String endpoint = "/v1/clubs/$clubSlug/challenges";
    Map<String, dynamic> queryParams = {};
    if (perPage != null) queryParams['per_page'] = perPage;
    if (page != null) queryParams['page'] = page;
    if (queryParams.isNotEmpty) {
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');
      endpoint += '?$queryString';
    }
    return endpoint;
  }

  static String createChallenge(String clubSlug) =>
      "/v1/clubs/$clubSlug/challenges";
  static String deleteChallenge(String clubSlug) => "/v1/challenges/$clubSlug";

  static String socialFeedList({int? perPage, String? clubSlug, int? page}) {
    String endpoint = "/v1/posts";
    Map<String, dynamic> queryParams = {};
    if (perPage != null) queryParams['per_page'] = perPage;
    if (clubSlug != null && clubSlug.isNotEmpty)
      queryParams['club_slug'] = clubSlug;
    if (page != null) queryParams['page'] = page;
    if (queryParams.isNotEmpty) {
      final queryString = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value.toString())}')
          .join('&');
      endpoint += '?$queryString';
    }
    return endpoint;
  }

  //

  static String createPromoCode() => "/v1/promo-codes";
  static String validatePromoCode() => "/v1/promo-codes/validate";
  static String showPromoCodeDetails(String slug) => "/v1/promo-codes/$slug";
  static String deletePromoCode(String slug) => "/v1/promo-codes/$slug";
  static String promoCodeList({String? status, int? perPage, int? page}) {
    final List<String> params = [];
    if (status != null && status.isNotEmpty) {
      params.add("status=$status");
    }
    if (perPage != null) {
      params.add("per_page=$perPage");
    }
    if (page != null) {
      params.add("page=$page");
    }
    return "/v1/promo-codes${params.isEmpty ? '' : '?${params.join('&')}'}";
  }

  static String eventList({
    String? query,
    String? status,
    int? page,
    int? perPage,
  }) {
    final List<String> params = [];
    if (query != null && query.isNotEmpty) {
      params.add("query=$query");
    }
    if (status != null && status.isNotEmpty) {
      params.add("status=$status");
    }
    if (page != null) {
      params.add("page=$page");
    }
    if (perPage != null) {
      params.add("per_page=$perPage");
    }
    return "/v1/events${params.isEmpty ? '' : '?${params.join('&')}'}";
  }

  // --------------------- User Statistics -----------------
  static String userStatistics() => "/user/statistics";
  // --------------------- User event leaderboard ---------------------
  static String userEventLeaderboard({int? page, int? perPage}) {
    String endpoint = "/v1/events/leaderboard";
    final List<String> params = [];
    if (page != null) params.add("page=$page");
    if (perPage != null) params.add("per_page=$perPage");
    if (params.isNotEmpty) {
      endpoint += "?${params.join('&')}";
    }
    return endpoint;
  }

  // --------------------- User event leaderboard rank ---------------------
  static String getEventLeaderBoardByRang(
    String eventSlug, {
    String? search,
    String? gender,
    String? ageGroup,
    int? page,
    int? perPage,
  }) {
    String endpoint = "/v1/events/$eventSlug/leaderboard";
    final List<String> params = [];
    if (search != null && search.isNotEmpty) {
      params.add("search=${Uri.encodeQueryComponent(search)}");
    }
    if (gender != null && gender.isNotEmpty && gender.toLowerCase() != "all") {
      params.add("gender=${gender.toLowerCase()}");
    }
    if (ageGroup != null &&
        ageGroup.isNotEmpty &&
        ageGroup.toLowerCase() != "all") {
      params.add("age_group=$ageGroup");
    }
    if (page != null) {
      params.add("page=$page");
    }
    if (perPage != null) {
      params.add("per_page=$perPage");
    }
    if (params.isNotEmpty) {
      endpoint += "?${params.join('&')}";
    }
    return endpoint;
  }

  // --------------------- My Events ---------------------
  static String myEvent() => "/v1/events";

  // event participant
  static String myEventDetails(String eventSlug) =>
      "/v1/events/$eventSlug/participant";

  // user activity summary
  static String userActivitySummary() => "/user/activity-summary";

  // user badges
  static String userBadges() => "/v1/badges";

  // user certificates
  static String userCertificates() => "/v1/certificates";

  // my post
  static String myPost({int? perPage, int? page}) {
    String endpoint = "/v1/posts";
    final List<String> params = ["scope=my_feed"];
    if (perPage != null) params.add("per_page=$perPage");
    if (page != null) params.add("page=$page");
    if (params.isNotEmpty) {
      endpoint += "?${params.join("&")}";
    }
    return endpoint;
  }


  static String makeWishList(String slug) =>
      "/v1/wishlist/${Uri.encodeComponent(slug)}";
  static String shopItem(String slug) =>
      "/v1/shop/items/${Uri.encodeComponent(slug)}";
  static String cart() => "/v1/cart";
  static String cartItems() => "/v1/cart/items";
  static String cartItem(String sku) =>
      "/v1/cart/items/${Uri.encodeComponent(sku)}";
  static String checkout() => "/v1/checkout";
  static String confirmOrderPayment(String uid) =>
      "/v1/orders/${Uri.encodeComponent(uid)}/confirm-payment";
  static String orders({int page = 1}) => "/v1/orders?page=$page&per_page=15";
  static String order(String uid) => "/v1/orders/${Uri.encodeComponent(uid)}";

  static String wishList({String? search, int? page, int? perPage}) {
    String endpoint = "/v1/wishlist";
    final List<String> params = [];
    if (search != null && search.isNotEmpty) params.add("search=$search");
    if (page != null) params.add("page=$page");
    if (perPage != null) params.add("per_page=$perPage");
    if (params.isNotEmpty) {
      endpoint += "?${params.join("&")}";
    }
    return endpoint;
  }
}
