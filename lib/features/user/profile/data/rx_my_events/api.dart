import 'dart:convert';
import 'package:aarongonzales01/features/user/profile/model/my_events_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class MyEventsApi {
  static final MyEventsApi _singleton = MyEventsApi._internal();
  MyEventsApi._internal();
  static MyEventsApi get instance => _singleton;

  Future<MyEventModel> getMyEvents() async {
    try {
      Response response = await getHttp(Endpoints.myEvent());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        MyEventModel model;
        if (data is Map<String, dynamic>) {
          model = MyEventModel.fromJson(data);
        } else if (data is String) {
          model = MyEventModel.fromRawJson(data);
        } else {
          model = MyEventModel.fromJson(json.decode(json.encode(data)));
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
