import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class JoinEventApi {
  static final JoinEventApi _singleton = JoinEventApi._internal();
  JoinEventApi._internal();
  static JoinEventApi get instance => _singleton;

  Future<Map<String, dynamic>> joinEvent(
    String eventSlug, {
    Map<String, dynamic>? body,
  }) async {
    try {
      Response response = await postHttp(
        Endpoints.joinEvent(eventSlug),
        body ?? {},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          return response.data as Map<String, dynamic>;
        }
        return {"success": true, "data": response.data};
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
