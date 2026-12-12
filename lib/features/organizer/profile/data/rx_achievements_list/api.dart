import 'dart:convert';
import 'package:aarongonzales01/features/organizer/profile/model/achievements_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class AchievementsListApi {
  static final AchievementsListApi _singleton = AchievementsListApi._internal();
  AchievementsListApi._internal();
  static AchievementsListApi get instance => _singleton;

  Future<AchievementsListModel> fetchAchievementsList() async {
    try {
      Response response = await getHttp(Endpoints.achievementsList());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        AchievementsListModel model;
        if (data is Map<String, dynamic>) {
          model = AchievementsListModel.fromJson(data);
        } else if (data is String) {
          model = AchievementsListModel.fromJson(json.decode(data));
        } else {
          model = AchievementsListModel.fromJson(json.decode(json.encode(data)));
        }
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
