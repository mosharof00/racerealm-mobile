import 'dart:convert';
import 'package:aarongonzales01/features/user/home/model/home_section_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';

final class ParticipantHomeApi {
  static final ParticipantHomeApi _singleton =
      ParticipantHomeApi._internal();
  ParticipantHomeApi._internal();
  static ParticipantHomeApi get instance => _singleton;

  Future<HomeSectionModel> getHomeSliderEventsList() async {
    try {
      Response response = await getHttp(Endpoints.participantHomeApi());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = HomeSectionModel.fromRawJson(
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
