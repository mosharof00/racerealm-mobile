import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/user_event_leader_board_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class UserEventLeaderboardApi {
  static final UserEventLeaderboardApi _singleton =
      UserEventLeaderboardApi._internal();
  UserEventLeaderboardApi._internal();
  static UserEventLeaderboardApi get instance => _singleton;

  Future<UserEventLeaderboardModel> getUserEventLeaderboard({
    int? page,
    int? perPage,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.userEventLeaderboard(page: page, perPage: perPage),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = UserEventLeaderboardModel.fromRawJson(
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
