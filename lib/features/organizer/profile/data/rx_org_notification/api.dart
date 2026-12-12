import 'dart:convert';
import 'package:aarongonzales01/features/organizer/profile/model/OrgNotificationModel.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class OrgNotificationApi {
  static final OrgNotificationApi _singleton = OrgNotificationApi._internal();
  OrgNotificationApi._internal();
  static OrgNotificationApi get instance => _singleton;

  Future<OrgNotificationModel> fetchOrgNotification() async {
    try {
      Response response = await getHttp(Endpoints.orgNotificationPreferences());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model =
            OrgNotificationModel.fromRawJson(json.encode(response.data));
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
