import 'dart:convert';
import 'package:aarongonzales01/features/user/achivement/model/certificates_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class CertificatesApi {
  static final CertificatesApi _singleton = CertificatesApi._internal();
  CertificatesApi._internal();
  static CertificatesApi get instance => _singleton;

  Future<CertificatesModel> getCertificates() async {
    try {
      Response response = await getHttp(Endpoints.userCertificates());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        CertificatesModel model;
        if (data is Map<String, dynamic>) {
          model = CertificatesModel.fromJson(data);
        } else if (data is String) {
          model = CertificatesModel.fromRawJson(data);
        } else {
          model = CertificatesModel.fromJson(json.decode(json.encode(data)));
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
