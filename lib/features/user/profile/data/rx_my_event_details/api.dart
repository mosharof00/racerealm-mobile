import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/my_event_details_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class MyEventDetailsApi {
  static final MyEventDetailsApi _singleton = MyEventDetailsApi._internal();
  MyEventDetailsApi._internal();
  static MyEventDetailsApi get instance => _singleton;

  Future<MyEventDetailsModel> getMyEventDetails(String eventSlug) async {
    try {
      Response response = await getHttp(Endpoints.myEventDetails(eventSlug));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        MyEventDetailsModel model;
        if (data is Map<String, dynamic>) {
          model = MyEventDetailsModel.fromJson(data);
        } else if (data is String) {
          model = MyEventDetailsModel.fromRawJson(data);
        } else {
          model = MyEventDetailsModel.fromJson(json.decode(json.encode(data)));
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
