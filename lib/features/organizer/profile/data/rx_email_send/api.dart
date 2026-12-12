import 'dart:convert';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class EmailSendApi {
  static final EmailSendApi _singleton = EmailSendApi._internal();
  EmailSendApi._internal();
  static EmailSendApi get instance => _singleton;

  Future<Map<String, dynamic>> sendEmail(FormData formData) async {
    try {
      Response response = await postHttp(Endpoints.emailSend(), formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(response.data.toString());
        final String message =
            data['message'] ?? 'Email sent successfully.';
        ToastUtil.showShortToast(message);
        return data;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
