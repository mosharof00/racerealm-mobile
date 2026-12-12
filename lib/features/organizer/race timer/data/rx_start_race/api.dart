import 'dart:convert';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class StartRaceApi {
  static final StartRaceApi _singleton = StartRaceApi._internal();
  StartRaceApi._internal();
  static StartRaceApi get instance => _singleton;

  Future<Map<String, dynamic>> startRace(
    String slug,
    FormData formData,
  ) async {
    try {
      Response response = await postHttp(Endpoints.startRace(slug), formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data =
            response.data is Map<String, dynamic>
                ? response.data
                : json.decode(response.data.toString());
        final String message =
            data['message'] ?? "Race started successfully.";
        ToastUtil.showShortToast(message);
        return data;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
