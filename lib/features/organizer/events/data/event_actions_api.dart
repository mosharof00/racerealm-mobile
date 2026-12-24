import 'dart:convert';
import 'dart:typed_data';

import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';
import 'package:share_plus/share_plus.dart';

/// Organizer actions on one event that are not part of the edit form.
final class EventActionsApi {
  EventActionsApi._();
  static final EventActionsApi instance = EventActionsApi._();

  /// Makes a draft copy of the event and returns the copy's slug.
  Future<String> duplicate(String slug) async {
    final response = await postHttp(Endpoints.duplicateEvent(slug));
    final data = (response.data as Map)['data'] as Map;
    return data['slug'].toString();
  }

  /// The registered runners as CSV text.
  Future<String> participantsCsv(String slug) async {
    final response = await DioSingleton.instance.dio.get<String>(
      Endpoints.exportEventParticipants(slug),
      options: Options(responseType: ResponseType.plain),
    );
    return response.data ?? '';
  }

  /// Opens the share sheet with the runners' CSV, so the organizer can save
  /// it to Files, mail it or open it in a spreadsheet.
  Future<void> shareParticipantsCsv(String slug, String title) async {
    final csv = await participantsCsv(slug);
    // A byte order mark lets Excel read names with accents correctly.
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
    await Share.shareXFiles([
      XFile.fromData(
        bytes,
        mimeType: 'text/csv',
        name: '$slug-participants.csv',
      ),
    ], subject: '$title participants');
  }
}
