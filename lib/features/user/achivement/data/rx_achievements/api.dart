import 'dart:convert';
import 'package:aarongonzales01/features/user/achivement/model/achievements_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class AchievementsApi {
  static final AchievementsApi _singleton = AchievementsApi._internal();
  AchievementsApi._internal();
  static AchievementsApi get instance => _singleton;

  Future<AchievementsModel> getAchievements() async {
    try {
      Response response = await getHttp(Endpoints.userBadges());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        AchievementsModel model;
        if (data is Map<String, dynamic>) {
          model = AchievementsModel.fromJson(data);
        } else if (data is String) {
          model = AchievementsModel.fromRawJson(data);
        } else {
          model = AchievementsModel.fromJson(json.decode(json.encode(data)));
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
