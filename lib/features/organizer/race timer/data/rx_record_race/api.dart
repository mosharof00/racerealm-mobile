import 'dart:convert';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';

final class RecordRaceApi {
  static final RecordRaceApi _singleton = RecordRaceApi._internal();
  RecordRaceApi._internal();
  static RecordRaceApi get instance => _singleton;

  Future<Map<String, dynamic>> recordRace({
    required String eventSlug,
    required dynamic attendeeId,
    required dynamic bibNumber,
    required String raceStatus,
    required dynamic recordedTime,
    required String racerName,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'attendee_id': attendeeId,
        'bib_number': bibNumber,
        'race_status': raceStatus,
        'recorded_time': recordedTime,
        'racer_name': racerName,
      });

      Response response = await postHttp(
        Endpoints.recordRace(eventSlug),
        formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> data = response.data is Map<String, dynamic>
            ? response.data
            : json.decode(response.data.toString());
        final String message =
            data['message'] ?? "Race record saved successfully.";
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
