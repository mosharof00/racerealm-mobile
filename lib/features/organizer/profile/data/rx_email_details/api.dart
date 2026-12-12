import 'dart:convert';
import 'package:aarongonzales01/features/organizer/profile/model/email_details_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class EmailDetailsApi {
  static final EmailDetailsApi _singleton = EmailDetailsApi._internal();
  EmailDetailsApi._internal();
  static EmailDetailsApi get instance => _singleton;

  Future<EmailDetailsModel> fetchEmailDetails(String emailId) async {
    try {
      Response response = await getHttp(Endpoints.emailDetails(emailId));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        EmailDetailsModel model;
        if (data is Map<String, dynamic>) {
          model = EmailDetailsModel.fromJson(data);
        } else if (data is String) {
          model = EmailDetailsModel.fromJson(json.decode(data));
        } else {
          model = EmailDetailsModel.fromJson(json.decode(json.encode(data)));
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
