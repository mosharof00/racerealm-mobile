import 'dart:convert';
import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';

final class SliderEventDetailApi {
  static final SliderEventDetailApi _singleton =
      SliderEventDetailApi._internal();
  SliderEventDetailApi._internal();
  static SliderEventDetailApi get instance => _singleton;

  Future<SliderEventDetailModel> getSliderEventDetail(String eventSlug) async {
    try {
      Response response = await getHttp(Endpoints.eventDetail(eventSlug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = SliderEventDetailModel.fromRawJson(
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
