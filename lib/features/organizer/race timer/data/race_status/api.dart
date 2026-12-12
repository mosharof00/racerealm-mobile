import 'dart:convert';
import 'package:aarongonzales01/features/organizer/race timer/model/race_status_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class RaceStatusApi {
  static final RaceStatusApi _singleton = RaceStatusApi._internal();
  RaceStatusApi._internal();
  static RaceStatusApi get instance => _singleton;

  Future<RaceStatusModel> getRaceStatus(
    String slug, {
    String? raceStatus,
  }) async {
    try {
      Response response = await getHttp( 
        Endpoints.raceStatus(slug, raceStatus: raceStatus),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = RaceStatusModel.fromRawJson(json.encode(response.data));
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
