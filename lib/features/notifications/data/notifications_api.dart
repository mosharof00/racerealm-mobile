import 'package:aarongonzales01/features/notifications/data/app_notification.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';

/// The signed-in user's notification list and push device registration.
final class NotificationsApi {
  NotificationsApi._();
  static final NotificationsApi instance = NotificationsApi._();

  Future<NotificationPage> fetch({int page = 1, int perPage = 20}) async {
    final response = await getHttp(
      Endpoints.notifications(page: page, perPage: perPage),
    );
    return NotificationPage.fromJson(_data(response));
  }

  Future<void> markRead(String id) =>
      postHttp(Endpoints.readNotification(id), {});

  Future<void> markAllRead() => postHttp(Endpoints.readAllNotifications(), {});

  Future<void> delete(String id) =>
      deleteHttp(Endpoints.deleteNotification(id));

  /// Links this phone's push token to the current sign-in, so the server can
  /// send push notifications to it.
  Future<void> registerPushToken(String token) =>
      postHttp(Endpoints.updateProfile(), {'fcm_token': token});

  static Map<String, dynamic> _data(Response response) {
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    return data is Map ? Map<String, dynamic>.from(data) : const {};
  }
}
