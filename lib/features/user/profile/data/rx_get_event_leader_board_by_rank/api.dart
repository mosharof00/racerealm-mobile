import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/get_event_leader_board_by_rank_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class GetEventLeaderBoardByRangApi {
  static final GetEventLeaderBoardByRangApi _singleton =
      GetEventLeaderBoardByRangApi._internal();
  GetEventLeaderBoardByRangApi._internal();
  static GetEventLeaderBoardByRangApi get instance => _singleton;

  Future<GetEventLeaderBoardByRangModel> getEventLeaderBoardByRank({
    required String eventSlug,
    String? search,
    String? gender,
    String? ageGroup,
    int? page,
    int? perPage,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.getEventLeaderBoardByRang(
          eventSlug,
          search: search,
          gender: gender,
          ageGroup: ageGroup,
          page: page,
          perPage: perPage,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = GetEventLeaderBoardByRangModel.fromRawJson(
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
