import 'dart:convert';
import 'package:aarongonzales01/features/user/activity_summary/model/activity_summary_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class ActivitySummaryApi {
  static final ActivitySummaryApi _singleton = ActivitySummaryApi._internal();
  ActivitySummaryApi._internal();
  static ActivitySummaryApi get instance => _singleton;

  Future<ActivitySummaryModel> getActivitySummary() async {
    try {
      Response response = await getHttp(Endpoints.userActivitySummary());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        ActivitySummaryModel model;
        if (data is Map<String, dynamic>) {
          model = ActivitySummaryModel.fromJson(data);
        } else if (data is String) {
          model = ActivitySummaryModel.fromRawJson(data);
        } else {
          model = ActivitySummaryModel.fromJson(json.decode(json.encode(data)));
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
