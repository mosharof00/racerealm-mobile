import 'dart:convert';
import 'package:aarongonzales01/features/organizer/profile/model/email_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class EmailListApi {
  static final EmailListApi _singleton = EmailListApi._internal();
  EmailListApi._internal();
  static EmailListApi get instance => _singleton;

  Future<EmailListModel> fetchEmailList() async {
    try {
      Response response = await getHttp(Endpoints.emailList());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        EmailListModel model;
        if (data is Map<String, dynamic>) {
          model = EmailListModel.fromJson(data);
        } else if (data is String) {
          model = EmailListModel.fromJson(json.decode(data));
        } else {
          model = EmailListModel.fromJson(json.decode(json.encode(data)));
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
