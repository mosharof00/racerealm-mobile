import 'dart:convert';

class GetEventLeaderBoardByRangModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  GetEventLeaderBoardByRangModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  GetEventLeaderBoardByRangModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => GetEventLeaderBoardByRangModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory GetEventLeaderBoardByRangModel.fromRawJson(String str) =>
      GetEventLeaderBoardByRangModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetEventLeaderBoardByRangModel.fromJson(Map<String, dynamic> json) =>
      GetEventLeaderBoardByRangModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        timestamp: json["timestamp"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "code": code,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp,
  };
}

class Data {
  Event? event;
  List<Leaderboard>? leaderboard;
  Pagination? pagination;
  String? resultsStatus;

  Data({this.event, this.leaderboard, this.pagination, this.resultsStatus});

  Data copyWith({
    Event? event,
    List<Leaderboard>? leaderboard,
    Pagination? pagination,
    String? resultsStatus,
  }) => Data(
    event: event ?? this.event,
    leaderboard: leaderboard ?? this.leaderboard,
    pagination: pagination ?? this.pagination,
    resultsStatus: resultsStatus ?? this.resultsStatus,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    resultsStatus: json["results_status"] as String?,
    event: json["event"] == null ? null : Event.fromJson(json["event"]),
    leaderboard: json["leaderboard"] == null
        ? []
        : List<Leaderboard>.from(
            json["leaderboard"]!.map((x) => Leaderboard.fromJson(x)),
          ),
    pagination: json["pagination"] == null
        ? null
        : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "event": event?.toJson(),
    "leaderboard": leaderboard == null
        ? []
        : List<dynamic>.from(leaderboard!.map((x) => x.toJson())),
    "pagination": pagination?.toJson(),
    "results_status": resultsStatus,
  };
}

class Event {
  String? slug;
  String? title;
  int? totalParticipants;

  Event({this.slug, this.title, this.totalParticipants});

  Event copyWith({String? slug, String? title, int? totalParticipants}) =>
      Event(
        slug: slug ?? this.slug,
        title: title ?? this.title,
        totalParticipants: totalParticipants ?? this.totalParticipants,
      );

  factory Event.fromRawJson(String str) => Event.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    slug: json["slug"],
    title: json["title"],
    totalParticipants: json["total_participants"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "title": title,
    "total_participants": totalParticipants,
  };
}

class Leaderboard {
  int? rank;
  String? name;
  String? username;
  String? avatarUrl;
  dynamic recordedTimeSeconds;
  int? recordedTimeMs;
  String? gender;
  String? ageGroup;
  String? raceStatus;
  String? eventDistanceMeters;

  Leaderboard({
    this.rank,
    this.name,
    this.username,
    this.avatarUrl,
    this.recordedTimeSeconds,
    this.recordedTimeMs,
    this.gender,
    this.ageGroup,
    this.raceStatus,
    this.eventDistanceMeters,
  });

  Leaderboard copyWith({
    int? rank,
    String? name,
    String? username,
    String? avatarUrl,
    dynamic recordedTimeSeconds,
    int? recordedTimeMs,
    String? gender,
    String? ageGroup,
    String? raceStatus,
    String? eventDistanceMeters,
  }) => Leaderboard(
    rank: rank ?? this.rank,
    name: name ?? this.name,
    username: username ?? this.username,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    recordedTimeSeconds: recordedTimeSeconds ?? this.recordedTimeSeconds,
    recordedTimeMs: recordedTimeMs ?? this.recordedTimeMs,
    gender: gender ?? this.gender,
    ageGroup: ageGroup ?? this.ageGroup,
    raceStatus: raceStatus ?? this.raceStatus,
    eventDistanceMeters: eventDistanceMeters ?? this.eventDistanceMeters,
  );

  factory Leaderboard.fromRawJson(String str) =>
      Leaderboard.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Leaderboard.fromJson(Map<String, dynamic> json) => Leaderboard(
    rank: json["rank"] is int
        ? json["rank"]
        : int.tryParse(json["rank"]?.toString() ?? ''),
    name: json["name"],
    username: json["username"],
    avatarUrl: json["avatar_url"],
    recordedTimeSeconds: json["recorded_time_seconds"],
    recordedTimeMs: json["recorded_time_ms"] as int?,
    gender: json["gender"],
    ageGroup: json["age_group"],
    raceStatus: json["race_status"],
    eventDistanceMeters: json["event_distance_meters"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "rank": rank,
    "name": name,
    "username": username,
    "avatar_url": avatarUrl,
    "recorded_time_seconds": recordedTimeSeconds,
    "recorded_time_ms": recordedTimeMs,
    "gender": gender,
    "age_group": ageGroup,
    "race_status": raceStatus,
    "event_distance_meters": eventDistanceMeters,
  };
}

class Pagination {
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  Pagination({this.currentPage, this.lastPage, this.perPage, this.total});

  Pagination copyWith({
    int? currentPage,
    int? lastPage,
    int? perPage,
    int? total,
  }) => Pagination(
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    perPage: perPage ?? this.perPage,
    total: total ?? this.total,
  );

  factory Pagination.fromRawJson(String str) =>
      Pagination.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    currentPage: json["current_page"] is int
        ? json["current_page"]
        : int.tryParse(json["current_page"]?.toString() ?? ''),
    lastPage: json["last_page"] is int
        ? json["last_page"]
        : int.tryParse(json["last_page"]?.toString() ?? ''),
    perPage: json["per_page"] is int
        ? json["per_page"]
        : int.tryParse(json["per_page"]?.toString() ?? ''),
    total: json["total"] is int
        ? json["total"]
        : int.tryParse(json["total"]?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "last_page": lastPage,
    "per_page": perPage,
    "total": total,
  };
}
