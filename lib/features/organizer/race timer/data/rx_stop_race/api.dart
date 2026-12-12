import 'dart:convert';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class StopRaceApi {
  static final StopRaceApi _singleton = StopRaceApi._internal();
  StopRaceApi._internal();
  static StopRaceApi get instance => _singleton;

  Future<Map<String, dynamic>> stopRace(String slug) async {
    try {
      Response response = await postHttp(Endpoints.stopRace(slug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data =
            response.data is Map<String, dynamic>
                ? response.data
                : json.decode(response.data.toString());
        final String message =
            data['message'] ?? "Race stopped successfully.";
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
