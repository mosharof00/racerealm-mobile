import 'dart:convert';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class RejectJoinRequestApi {
  static final RejectJoinRequestApi _singleton = RejectJoinRequestApi._internal();
  RejectJoinRequestApi._internal();
  static RejectJoinRequestApi get instance => _singleton;

  Future<Map<String, dynamic>> rejectJoinRequest(
      String clubSlug, String username) async {
    try {
      Response response = await postHttp(
        Endpoints.rejectJoinRequest(clubSlug, username),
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
