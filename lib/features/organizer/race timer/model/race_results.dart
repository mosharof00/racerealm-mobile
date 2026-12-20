import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:dio/dio.dart';

class RaceResults {
  RaceResults.fromJson(Map<String, dynamic> json)
    : runKey = json['run_key'] as String,
      revision = json['revision'] as int,
      published = json['published_at'] != null,
      standings = (json['standings'] as List)
          .cast<Map<String, dynamic>>()
          .map(RaceStanding.fromJson)
          .toList(growable: false),
      captures = (json['captures'] as List)
          .cast<Map<String, dynamic>>()
          .map(ReviewCapture.fromJson)
          .toList(growable: false),
      history = (json['history'] as List).cast<Map<String, dynamic>>();

  final String runKey;
  final int revision;
  final bool published;
  final List<RaceStanding> standings;
  final List<ReviewCapture> captures;
  final List<Map<String, dynamic>> history;

  static String endpoint(String slug) =>
      '/v1/events/${Uri.encodeComponent(slug)}/race/results';

  static Options get _timeouts => Options(
    connectTimeout: const Duration(seconds: 5),
    sendTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 12),
  );

  static Future<RaceResults> load(String slug) async {
    final response = await DioSingleton.instance.dio.get<Map<String, dynamic>>(
      endpoint(slug),
      options: _timeouts,
    );
    return RaceResults.fromJson(response.data!['data'] as Map<String, dynamic>);
  }

  static Future<void> save(String slug, Map<String, Object> action) async {
    final response = await DioSingleton.instance.dio.post<Map<String, dynamic>>(
      '${endpoint(slug)}/actions',
      data: action,
      options: _timeouts,
    );
    if (response.data?['success'] != true) {
      throw StateError('The server did not confirm this change.');
    }
  }
}

class RaceStanding {
  RaceStanding.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      bib = json['bib_number']?.toString() ?? '',
      name = json['name'] as String,
      status = json['race_status'] as String,
      canAssign = json['can_assign'] == true,
      elapsedMs = json['recorded_time_ms'] as int?,
      rank = json['rank'] as int?;

  final int id;
  final String bib;
  final String name;
  final String status;
  final bool canAssign;
  final int? elapsedMs;
  final int? rank;

  String get label => bib.isEmpty ? name : '$bib · $name';
}

class ReviewCapture {
  ReviewCapture.fromJson(Map<String, dynamic> json)
    : id = json['operation_id'] as String,
      elapsedMs = json['elapsed_ms'] as int,
      duplicate = json['duplicate'] as bool,
      originalAttendeeId = json['original_attendee_id'] as int?,
      originalElapsedMs = json['original_elapsed_ms'] as int?;

  final String id;
  final int elapsedMs;
  final bool duplicate;
  final int? originalAttendeeId;
  final int? originalElapsedMs;
}
