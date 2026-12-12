import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class ToggleNotificationApi {
  static final ToggleNotificationApi _singleton =
      ToggleNotificationApi._internal();
  ToggleNotificationApi._internal();
  static ToggleNotificationApi get instance => _singleton;

  Future<Map<String, dynamic>> toggleNotification(String type) async {
    try {
      Response response = await postHttp(
        Endpoints.toggleNotificationPreference(type),
        {},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};
        return data;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
