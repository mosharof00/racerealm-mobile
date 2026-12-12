import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/user_statistics_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class UserStatisticsApi {
  static final UserStatisticsApi _singleton = UserStatisticsApi._internal();
  UserStatisticsApi._internal();
  static UserStatisticsApi get instance => _singleton;

  Future<UserStatisticsModel> getUserStatistics() async {
    try {
      Response response = await getHttp(Endpoints.userStatistics());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = UserStatisticsModel.fromRawJson(
          json.encode(response.data),
        );
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
