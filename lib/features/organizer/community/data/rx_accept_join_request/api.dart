import 'dart:convert';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class AcceptJoinRequestApi {
  static final AcceptJoinRequestApi _singleton = AcceptJoinRequestApi._internal();
  AcceptJoinRequestApi._internal();
  static AcceptJoinRequestApi get instance => _singleton;

  Future<Map<String, dynamic>> acceptJoinRequest(
      String clubSlug, String username) async {
    try {
      Response response = await postHttp(
        Endpoints.acceptJoinRequest(clubSlug, username),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData =
            response.data is Map<String, dynamic>
                ? response.data as Map<String, dynamic>
                : json.decode(json.encode(response.data))
                    as Map<String, dynamic>;
        return responseData;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
