import 'package:aarongonzales01/features/organizer/profile/data/rx_org_notification/rx.dart';
import 'package:aarongonzales01/features/user/home/data/rx_home_section/rx.dart';
import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/features/user/home/data/rx_slider_event_detail/rx.dart';
import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:aarongonzales01/features/user/home/data/rx_join_event/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/data/rx_toggle_notification/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/model/OrgNotificationModel.dart';
import 'package:aarongonzales01/features/user/achivement/data/rx_achievements/rx.dart';
import 'package:aarongonzales01/features/user/achivement/model/achievements_model.dart';
import 'package:aarongonzales01/features/user/achivement/data/rx_certificates/rx.dart';
import 'package:aarongonzales01/features/user/achivement/model/certificates_model.dart';
import 'package:aarongonzales01/features/user/activity_summary/data/rx_activity_summary/rx.dart';
import 'package:aarongonzales01/features/user/activity_summary/model/activity_summary_model.dart';
import 'package:aarongonzales01/features/user/profile/data/my_posts/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/my_posts_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_my_post_delete/rx.dart';
import 'package:aarongonzales01/features/user/shop/data/rx_shop_categories/rx.dart';
import 'package:aarongonzales01/features/user/shop/model/shop_categories_model.dart';
import 'package:aarongonzales01/features/user/shop/data/rx_product_list/rx.dart';
import 'package:aarongonzales01/features/user/shop/model/product_list_model.dart';
import 'package:aarongonzales01/features/user/shop/data/rx_make_wishlist/rx.dart';
import 'package:aarongonzales01/features/user/shop/model/make_wish_list_model.dart';
import 'package:aarongonzales01/features/user/shop/data/rx_wishlist/rx.dart';
import 'package:aarongonzales01/features/user/shop/model/wish_list_model.dart';
import 'package:aarongonzales01/features/auth/register/data/rx_register/rx.dart';
import 'package:aarongonzales01/features/auth/register/model/register_model.dart';
import 'package:aarongonzales01/features/auth/register/data/rx_register_verify_otp/rx.dart';
import 'package:aarongonzales01/features/auth/register/model/register_verify_otp_model.dart';
import 'package:aarongonzales01/features/auth/login/data/rx_login/rx.dart';
import 'package:aarongonzales01/features/auth/login/model/login_model.dart';
import 'package:aarongonzales01/features/auth/forget_password/data/rx_forget_password/rx.dart';
import 'package:aarongonzales01/features/auth/forget_password/model/forget_password_model.dart';
import 'package:aarongonzales01/features/auth/forget_password_verify_otp/data/rx_forget_password_verify_otp/rx.dart';
import 'package:aarongonzales01/features/auth/forget_password_verify_otp/model/forget_password_otp_verify_model.dart';
import 'package:aarongonzales01/features/auth/forget_password_verify_otp/data/rx_resend_otp/rx.dart';
import 'package:aarongonzales01/features/auth/forget_password_verify_otp/model/resend_otp_model.dart';
import 'package:aarongonzales01/features/auth/update_password/data/rx_reset_password/rx.dart';
import 'package:aarongonzales01/features/auth/update_password/model/reset_password_model.dart';
import 'package:aarongonzales01/features/auth/choose_role/data/rx.dart';
import 'package:aarongonzales01/features/auth/choose_role/model/choose_role_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_logout/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/logout_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_delete_account/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/delete_account_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_change_password/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/change_password_model.dart';
import 'package:aarongonzales01/features/user/profile/data/get_user_info/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/personal_information_info_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_help_and_support/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/help_and_support_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_privacy_policy/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/privacy_policy_model.dart';
import 'package:aarongonzales01/features/user/profile/data/terms_and_conditions/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/terms_and_condition_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_user_statistics/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/user_statistics_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_user_event_leader_board/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/user_event_leader_board_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_get_event_leader_board_by_rank/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/get_event_leader_board_by_rank_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_update_profile/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/update_profile_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_my_events/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/my_events_model.dart';
import 'package:aarongonzales01/features/user/profile/data/rx_my_event_details/rx.dart';
import 'package:aarongonzales01/features/user/profile/model/my_event_details_model.dart';
import 'package:aarongonzales01/features/organizer/home/data/rx_event_list/rx.dart';
import 'package:aarongonzales01/features/organizer/home/model/event_list_model.dart';
import 'package:aarongonzales01/features/organizer/home/data/rx_statistics/rx.dart';
import 'package:aarongonzales01/features/organizer/home/model/statistics_model.dart';
import 'package:aarongonzales01/features/organizer/events/data/rx_event_details/rx.dart';
import 'package:aarongonzales01/features/organizer/events/model/event_details_model.dart';
import 'package:aarongonzales01/features/organizer/events/data/rx_event_update/rx.dart';
import 'package:aarongonzales01/features/organizer/events/data/rx_event_delete/rx.dart';
import 'package:aarongonzales01/features/organizer/events/data/rx_event_create/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_club_category_list/rx.dart';
import 'package:aarongonzales01/features/organizer/participant/data/rx_show_perticipant/rx.dart';
import 'package:aarongonzales01/features/organizer/participant/data/rx_participants_delete/rx.dart';
import 'package:aarongonzales01/features/organizer/participant/model/event_participants_model.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_category_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_create_club/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/create_club_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_club_list/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_delete_club/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_delete_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/update_club/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/update_club_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_club_show/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_show_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_club_challenge_list/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_challenge_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_challenge_create/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_challenge_delete/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_accept_join_request/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_reject_join_request/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_delete_member/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_club_member_list/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/club_members_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_list/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/social_feed_list_model.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_create/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_delete/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_like/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_comments/rx.dart';
import 'package:aarongonzales01/features/organizer/community/data/rx_social_feed_comment_create/rx.dart';
import 'package:aarongonzales01/features/organizer/community/model/all_comment_model.dart';
import 'package:rxdart/subjects.dart';
import 'package:aarongonzales01/features/user/social/data/rx_get_feed_list/rx.dart';
import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/features/user/social/data/rx_follow_user/rx.dart';
import 'package:aarongonzales01/features/user/social/model/user_follow_model.dart';
import 'package:aarongonzales01/features/user/social/data/rx_get_following_feed_list/rx.dart';
import 'package:aarongonzales01/features/user/social/model/get_following_list_model.dart';
import 'package:aarongonzales01/features/user/social/data/rx_get_club_list/rx.dart';
import 'package:aarongonzales01/features/user/social/model/get_club_list_model.dart';
import 'package:aarongonzales01/features/user/social/data/rx_join_club/rx.dart';
import 'package:aarongonzales01/features/user/social/model/join_club_model.dart';
import 'package:aarongonzales01/features/user/social/data/rx_show_club/rx.dart';
import 'package:aarongonzales01/features/user/social/model/show_club_model.dart';
import 'package:aarongonzales01/features/user/club_details/data/rx_club_details/rx.dart';
import 'package:aarongonzales01/features/user/club_details/model/club_details_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/rx_create_promocode/rx.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/rx_promo_code_list/rx.dart';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_list_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/rx_promo_code_details/rx.dart';
import 'package:aarongonzales01/features/organizer/promocodes/model/promo_code_details_model.dart';
import 'package:aarongonzales01/features/organizer/promocodes/data/rx_delete_promo_code/rx.dart';
import 'package:aarongonzales01/features/organizer/race timer/data/race_status/rx.dart';
import 'package:aarongonzales01/features/organizer/race timer/model/race_status_model.dart';
import 'package:aarongonzales01/features/organizer/race timer/data/rx_start_race/rx.dart';
import 'package:aarongonzales01/features/organizer/race timer/data/rx_stop_race/rx.dart';
import 'package:aarongonzales01/features/organizer/race timer/data/rx_record_race/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/data/rx_achievements_list/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/model/achievements_list_model.dart';
import 'package:aarongonzales01/features/organizer/profile/data/rx_email_list/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/model/email_list_model.dart';
import 'package:aarongonzales01/features/organizer/profile/data/rx_email_details/rx.dart';
import 'package:aarongonzales01/features/organizer/profile/model/email_details_model.dart';
import 'package:aarongonzales01/features/organizer/profile/data/rx_email_send/rx.dart';

// ------------- Create Promo Code Api Access -----------------//
CreatePromoCodeRx createPromoCodeRxObj = CreatePromoCodeRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Promo Code List Api Access -----------------//
PromoCodeListRx promoCodeListRxObj = PromoCodeListRx(
  empty: PromoCodeListModel(),
  dataFetcher: BehaviorSubject<PromoCodeListModel>(),
);

// ------------- Promo Code Details Api Access -----------------//
PromoCodeDetailsRx promoCodeDetailsRxObj = PromoCodeDetailsRx(
  empty: PromoCodeDetailsModel(),
  dataFetcher: BehaviorSubject<PromoCodeDetailsModel>(),
);

// ------------- Delete Promo Code Api Access -----------------//
DeletePromoCodeRx deletePromoCodeRxObj = DeletePromoCodeRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Shop Categories Api Access ---------------//
ShopCategoriesRx shopCategoriesRxObj = ShopCategoriesRx(
  empty: ShopCategoriesModel(),
  dataFetcher: BehaviorSubject<ShopCategoriesModel>(),
);

// ------------- Product List Api Access -----------------//
ProductListRx productListRxObj = ProductListRx(
  empty: ProducListModel(),
  dataFetcher: BehaviorSubject<ProducListModel>(),
);

// ------------- Make Wishlist Api Access -----------------//
MakeWishListRx makeWishListRxObj = MakeWishListRx(
  empty: MakeWishListModel(),
  dataFetcher: BehaviorSubject<MakeWishListModel>(),
);

// ------------- Wishlist Api Access -----------------//
WishListRx wishListRxObj = WishListRx(
  empty: WishListModel(),
  dataFetcher: BehaviorSubject<WishListModel>(),
);

// ------------- Club Category List Api Access --------------//
ClubCategoryListRx clubCategoryListRxObj = ClubCategoryListRx(
  empty: ClubCategoryListModel(),
  dataFetcher: BehaviorSubject<ClubCategoryListModel>(),
);

// ------------- Create Club Api Access -----------------//
CreateClubRx createClubRxObj = CreateClubRx(
  empty: CreateClubModel(),
  dataFetcher: BehaviorSubject<CreateClubModel>(),
);

// ------------- Club List Api Access -----------------//
ClubListRx clubListRxObj = ClubListRx(
  empty: ClubListModel(),
  dataFetcher: BehaviorSubject<ClubListModel>(),
);

// ------------- Delete Club Api Access -----------------//
DeleteClubRx deleteClubRxObj = DeleteClubRx(
  empty: ClubDeleteModel(),
  dataFetcher: BehaviorSubject<ClubDeleteModel>(),
);

// ------------- Update Club Api Access -----------------//
UpdateClubRx updateClubRxObj = UpdateClubRx(
  empty: UpdateClubModel(),
  dataFetcher: BehaviorSubject<UpdateClubModel>(),
);

// ------------- Club Show Api Access -----------------//
ClubShowRx clubShowRxObj = ClubShowRx(
  empty: ClubShowModel(),
  dataFetcher: BehaviorSubject<ClubShowModel>(),
);

// ------------- Club Challenge List Api Access -----------------//
ClubChallengeListRx clubChallengeListRxObj = ClubChallengeListRx(
  empty: ClubChallengeListModel(),
  dataFetcher: BehaviorSubject<ClubChallengeListModel>(),
);

// ------------- Challenge Create Api Access -----------------//
ChallengeCreateRx challengeCreateRxObj = ChallengeCreateRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Challenge Delete Api Access -----------------//
ChallengeDeleteRx challengeDeleteRxObj = ChallengeDeleteRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Social Feed List Api Access -----------------//
SocialFeedListRX socialFeedListRXObj = SocialFeedListRX(
  empty: SocialFeedListModel(),
  dataFetcher: BehaviorSubject<SocialFeedListModel>(),
);

// ------------- Social Feed Create Api Access -----------------//
SocialFeedCreateRx socialFeedCreateRxObj = SocialFeedCreateRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Social Feed Delete Api Access -----------------//
SocialFeedDeleteRx socialFeedDeleteRxObj = SocialFeedDeleteRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Social Feed Like Api Access -----------------//
SocialFeedLikeRx socialFeedLikeRxObj = SocialFeedLikeRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Social Feed Comments Api Access -----------------//
SocialFeedCommentsRx socialFeedCommentsRxObj = SocialFeedCommentsRx(
  empty: AllCommentModel(),
  dataFetcher: BehaviorSubject<AllCommentModel>(),
);

// ------------- Social Feed Comment Create Api Access -----------------//
SocialFeedCommentCreateRx socialFeedCommentCreateRxObj =
    SocialFeedCommentCreateRx(
      empty: const {},
      dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
    );

// ------------- Register Api Access -----------------//
RegisterRx registerRxObj = RegisterRx(
  empty: RegisterModel(),
  dataFetcher: BehaviorSubject<RegisterModel>(),
);

// ------------- Register Verify Otp Api Access -----------------//
RegisterVerifyOtpRx registerVerifyOtpRxObj = RegisterVerifyOtpRx(
  empty: RegisterVerifyOtpModel(),
  dataFetcher: BehaviorSubject<RegisterVerifyOtpModel>(),
);

// ------------- Login Api Access -----------------//
LoginRx loginRxObj = LoginRx(
  empty: LoginModel(),
  dataFetcher: BehaviorSubject<LoginModel>(),
);

// ------------- Choose Role Api Access -----------------//
ChooseRoleRx chooseRoleRxObj = ChooseRoleRx(
  empty: ChooseRoleModel(),
  dataFetcher: BehaviorSubject<ChooseRoleModel>(),
);

// ------------- Logout Api Access -----------------//
LogoutRx logoutRxObj = LogoutRx(
  empty: LogoutModel(),
  dataFetcher: BehaviorSubject<LogoutModel>(),
);

// ------------- Forget Password Api Access -----------------//
ForgetPasswordRx forgetPasswordRxObj = ForgetPasswordRx(
  empty: ForgetPasswordModel(),
  dataFetcher: BehaviorSubject<ForgetPasswordModel>(),
);

// ------------- Delete Account Api Access -----------------//
DeleteAccountRx deleteAccountRxObj = DeleteAccountRx(
  empty: DeleteAccountModel(),
  dataFetcher: BehaviorSubject<DeleteAccountModel>(),
);

// ------------- Change Password Api Access -----------------//
ChangePasswordRx changePasswordRxObj = ChangePasswordRx(
  empty: ChangePasswordModel(),
  dataFetcher: BehaviorSubject<ChangePasswordModel>(),
);

// ------------- Get User Info / Personal Information Api Access -----------------//
GetUserInfoRx getUserInfoRxObj = GetUserInfoRx(
  empty: PersonalInformationModel(),
  dataFetcher: BehaviorSubject<PersonalInformationModel>(),
);
GetUserInfoRx personalInformationRxObj = getUserInfoRxObj;

// ------------- User Statistics Api Access -----------------//
UserStatisticsRx userStatisticsRxObj = UserStatisticsRx(
  empty: UserStatisticsModel(),
  dataFetcher: BehaviorSubject<UserStatisticsModel>(),
);

// ------------- User Event Leaderboard Api Access -----------------//
UserEventLeaderboardRx userEventLeaderboardRxObj = UserEventLeaderboardRx(
  empty: UserEventLeaderboardModel(),
  dataFetcher: BehaviorSubject<UserEventLeaderboardModel>(),
);

// ------------- Get Event Leaderboard By Rank Api Access -----------------//
GetEventLeaderBoardByRangRx getEventLeaderBoardByRangRxObj =
    GetEventLeaderBoardByRangRx(
      empty: GetEventLeaderBoardByRangModel(),
      dataFetcher: BehaviorSubject<GetEventLeaderBoardByRangModel>(),
    );

// ------------- Org Notification Preferences Api Access -----------------//
GetOrgNotificationRx getOrgNotificationRxObj = GetOrgNotificationRx(
  empty: OrgNotificationModel(),
  dataFetcher: BehaviorSubject<OrgNotificationModel>(),
);

// ------------- Toggle Notification Preference Api Access -----------------//
ToggleNotificationRx toggleNotificationRxObj = ToggleNotificationRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Help And Support Api Access -----------------//
HelpAndSupportRx helpAndSupportRxObj = HelpAndSupportRx(
  empty: HelpAndSupportModel(),
  dataFetcher: BehaviorSubject<HelpAndSupportModel>(),
);

// ------------- Privacy Policy Api Access -----------------//
PrivacyPolicyRx privacyPolicyRxObj = PrivacyPolicyRx(
  empty: PrivacyPolicyModel(),
  dataFetcher: BehaviorSubject<PrivacyPolicyModel>(),
);

// ------------- Terms And Conditions Api Access -----------------//
TermsAndConditionsRx termsAndConditionsRxObj = TermsAndConditionsRx(
  empty: TermsAndConditionModel(),
  dataFetcher: BehaviorSubject<TermsAndConditionModel>(),
);

// ------------- Update Profile Api Access -----------------//
UpdateProfileRx updateProfileRxObj = UpdateProfileRx(
  empty: UpdateProfileModel(),
  dataFetcher: BehaviorSubject<UpdateProfileModel>(),
);

// ------------- My Events Api Access -----------------//
MyEventsRx myEventsRxObj = MyEventsRx(
  empty: MyEventModel(),
  dataFetcher: BehaviorSubject<MyEventModel>(),
);

// ------------- My Event Details Api Access -----------------//
MyEventDetailsRx myEventDetailsRxObj = MyEventDetailsRx(
  empty: MyEventDetailsModel(),
  dataFetcher: BehaviorSubject<MyEventDetailsModel>(),
);

// ------------- Event Create Api Access -----------------//
EventCreateRx eventCreateRxObj = EventCreateRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Event List Api Access -----------------//
EventListRx eventListRxObj = EventListRx(
  empty: EventListModel(),
  dataFetcher: BehaviorSubject<EventListModel>(),
);

// ------------- Statistics Api Access -----------------//
StatisticsRx statisticsRxObj = StatisticsRx(
  empty: StatisticsModel(),
  dataFetcher: BehaviorSubject<StatisticsModel>(),
);

// ------------- Event Details Api Access -----------------//
EventDetailsRx eventDetailsRxObj = EventDetailsRx(
  empty: EventDetailsModel(),
  dataFetcher: BehaviorSubject<EventDetailsModel>(),
);

// ------------- Event Update Api Access -----------------//
EventUpdateRx eventUpdateRxObj = EventUpdateRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Event Delete Api Access -----------------//
EventDeleteRx eventDeleteRxObj = EventDeleteRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

VerifyForgetPasswordOtpRx verifyForgetPasswordOtpRxObj =
    VerifyForgetPasswordOtpRx(
      empty: ForgetPasswordOtpVerifyModel(),
      dataFetcher: BehaviorSubject<ForgetPasswordOtpVerifyModel>(),
    );

ResendOtpRx resendOtpRxObj = ResendOtpRx(
  empty: ResennOtpModel(),
  dataFetcher: BehaviorSubject<ResennOtpModel>(),
);

// ------------- Reset Password Api Access -----------------//
ResetPasswordRx resetPasswordRxObj = ResetPasswordRx(
  empty: ResetPasswordModel(),
  dataFetcher: BehaviorSubject<ResetPasswordModel>(),
);

// ------------- Get Feed List Api Access -----------------//
GetFeedListRx getFeedListRxObj = GetFeedListRx(
  empty: GetFeedListModel(),
  dataFetcher: BehaviorSubject<GetFeedListModel>(),
);

// ------------- Follow User Api Access -----------------//
FollowUserRx followUserRxObj = FollowUserRx(
  empty: UserFollowModel(),
  dataFetcher: BehaviorSubject<UserFollowModel>(),
);

// ------------- Event Participants Api Access -----------------//
EventParticipantsRx eventParticipantsRxObj = EventParticipantsRx(
  empty: EventParticipantsModel(),
  dataFetcher: BehaviorSubject<EventParticipantsModel>(),
);

// ------------- Participant Delete Api Access -----------------//
ParticipantDeleteRx participantDeleteRxObj = ParticipantDeleteRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Get Following Feed List Api Access -----------------//
GetFollowingFeedListRx getFollowingFeedListRxObj = GetFollowingFeedListRx(
  empty: GetFollowingListModel(),
  dataFetcher: BehaviorSubject<GetFollowingListModel>(),
);

// ------------- Get Club List Api Access -----------------//
GetClubListRx getClubListRxObj = GetClubListRx(
  empty: GetClubListModel(),
  dataFetcher: BehaviorSubject<GetClubListModel>(),
);

// ------------- Join Club Api Access -----------------//
JoinClubRx joinClubRxObj = JoinClubRx(
  empty: JoinClubModel(),
  dataFetcher: BehaviorSubject<JoinClubModel>(),
);

// ------------- Show Club Api Access -----------------//
ShowClubRx showClubRxObj = ShowClubRx(
  empty: ShowClubModel(),
  dataFetcher: BehaviorSubject<ShowClubModel>(),
);

// ------------- Club Details Api Access -----------------//
ClubDetailsRx clubDetailsRxObj = ClubDetailsRx(
  empty: ClubDetailsModel(),
  dataFetcher: BehaviorSubject<ClubDetailsModel>(),
);

// ------------- Club Members List Api Access -----------------//
ClubMemberListRx clubMemberListRxObj = ClubMemberListRx(
  empty: ClubMembersListModel(),
  dataFetcher: BehaviorSubject<ClubMembersListModel>(),
);

// ------------- Accept Join Request Api Access -----------------//
AcceptJoinRequestRx acceptJoinRequestRxObj = AcceptJoinRequestRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Reject Join Request Api Access -----------------//
RejectJoinRequestRx rejectJoinRequestRxObj = RejectJoinRequestRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Delete Member Api Access -----------------//
DeleteMemberRx deleteMemberRxObj = DeleteMemberRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Activity Summary Api Access -----------------//
ActivitySummaryRx activitySummaryRxObj = ActivitySummaryRx(
  empty: ActivitySummaryModel(),
  dataFetcher: BehaviorSubject<ActivitySummaryModel>(),
);

// ------------- Achievements Api Access -----------------//
AchievementsRx achievementsRxObj = AchievementsRx(
  empty: AchievementsModel(),
  dataFetcher: BehaviorSubject<AchievementsModel>(),
);

// ------------- Certificates Api Access -----------------//
CertificatesRx certificatesRxObj = CertificatesRx(
  empty: CertificatesModel(),
  dataFetcher: BehaviorSubject<CertificatesModel>(),
);

// ------------- My Posts Api Access -----------------//
MyPostsRx myPostsRxObj = MyPostsRx(
  empty: MyPostsModel(),
  dataFetcher: BehaviorSubject<MyPostsModel>(),
);

// ------------- My Post Delete Api Access -----------------//
MyPostDeleteRx myPostDeleteRxObj = MyPostDeleteRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Race Status Api Access -----------------//
RaceStatusRx raceStatusRxObj = RaceStatusRx(
  empty: RaceStatusModel(),
  dataFetcher: BehaviorSubject<RaceStatusModel>(),
);

// ------------- Start Race Api Access -----------------//
StartRaceRx startRaceRxObj = StartRaceRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Stop Race Api Access -----------------//
StopRaceRx stopRaceRxObj = StopRaceRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Record Race Api Access -----------------//
RecordRaceRx recordRaceRxObj = RecordRaceRx(
  empty: const {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Home Slider Events List Api Access -----------------//
HomeSliderEventListRx homeSliderEventListRxObj = HomeSliderEventListRx(
  empty: HomeSectionModel(),
  dataFetcher: BehaviorSubject<HomeSectionModel>(),
);

// ------------- Slider Event Detail Api Access -----------------//
SliderEventDetailRx sliderEventDetailRxObj = SliderEventDetailRx(
  empty: SliderEventDetailModel(),
  dataFetcher: BehaviorSubject<SliderEventDetailModel>(),
);

// ------------- Join Event Api Access -----------------//
JoinEventRx joinEventRxObj = JoinEventRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

// ------------- Organizer Achievements List Api Access -----------------//
AchievementsListRx achievementsListRxObj = AchievementsListRx(
  empty: AchievementsListModel(),
  dataFetcher: BehaviorSubject<AchievementsListModel>(),
);

// ------------- Email List Api Access -----------------//
EmailListRx emailListRxObj = EmailListRx(
  empty: EmailListModel(),
  dataFetcher: BehaviorSubject<EmailListModel>(),
);

// ------------- Email Details Api Access -----------------//
EmailDetailsRx emailDetailsRxObj = EmailDetailsRx(
  empty: EmailDetailsModel(),
  dataFetcher: BehaviorSubject<EmailDetailsModel>(),
);

// ------------- Email Send Api Access -----------------//
EmailSendRx emailSendRxObj = EmailSendRx(
  empty: {},
  dataFetcher: BehaviorSubject<Map<String, dynamic>>(),
);

