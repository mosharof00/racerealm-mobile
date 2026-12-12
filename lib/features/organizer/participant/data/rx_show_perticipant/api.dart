import 'dart:convert';
import 'package:aarongonzales01/features/organizer/participant/model/event_participants_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/exception_handler/data_source.dart';
import 'package:dio/dio.dart';
import '/networks/endpoints.dart';

final class EventParticipantsApi {
  static final EventParticipantsApi _singleton =
      EventParticipantsApi._internal();
  EventParticipantsApi._internal();
  static EventParticipantsApi get instance => _singleton;

  Future<EventParticipantsModel> getEventParticipants({
    required String eventSlug,
    String? query,
    int? page,
    int? perPage,
  }) async {
    try {
      Response response = await getHttp(
        Endpoints.eventParticipants(
          eventSlug: eventSlug,
          query: query,
          page: page,
          perPage: perPage,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final model = EventParticipantsModel.fromRawJson(
          json.encode(response.data),
        );
        return model;
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
