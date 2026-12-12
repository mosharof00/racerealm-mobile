import 'dart:convert';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class ParticipantDeleteApi {
  static final ParticipantDeleteApi _singleton =
      ParticipantDeleteApi._internal();
  ParticipantDeleteApi._internal();
  static ParticipantDeleteApi get instance => _singleton;

  Future<Map<String, dynamic>> deleteParticipant(
    String slugId,
    int participantId,
  ) async {
    try { 
      Response response = await deleteHttp(
        Endpoints.perticipentDelete(slugId), 
        {"participant_id": participantId},  
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(response.data.toString());
        final String message =
            data['message'] ?? "Participant removed successfully.";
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
