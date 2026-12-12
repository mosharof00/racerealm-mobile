import 'dart:convert';
import 'package:aarongonzales01/features/organizer/home/model/statistics_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class StatisticsApi {
  static final StatisticsApi _singleton = StatisticsApi._internal();
  StatisticsApi._internal();
  static StatisticsApi get instance => _singleton;

  Future<StatisticsModel> getStatistics() async {
    try {
      Response response = await getHttp(Endpoints.statistics());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = StatisticsModel.fromRawJson(json.encode(response.data));
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
