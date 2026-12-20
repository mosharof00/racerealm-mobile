import 'dart:convert';

class RaceStatusModel {
  final String? eventSlug;
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  RaceStatusModel({
    this.eventSlug,
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  RaceStatusModel copyWith({
    String? eventSlug,
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => RaceStatusModel(
    eventSlug: eventSlug ?? this.eventSlug,
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory RaceStatusModel.fromRawJson(String str) =>
      RaceStatusModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RaceStatusModel.fromJson(Map<String, dynamic> json) =>
      RaceStatusModel(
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
  Summary? summary;
  List<Participant>? participants;
  bool resultsReviewAvailable;

  Data({this.summary, this.participants, this.resultsReviewAvailable = false});

  Data copyWith({
    Summary? summary,
    List<Participant>? participants,
    bool? resultsReviewAvailable,
  }) => Data(
    summary: summary ?? this.summary,
    participants: participants ?? this.participants,
    resultsReviewAvailable:
        resultsReviewAvailable ?? this.resultsReviewAvailable,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    resultsReviewAvailable: json["results_review_available"] == true,
    summary: json["summary"] == null ? null : Summary.fromJson(json["summary"]),
    participants: json["participants"] == null
        ? []
        : List<Participant>.from(
            json["participants"]!.map((x) => Participant.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "summary": summary?.toJson(),
    "results_review_available": resultsReviewAvailable,
    "participants": participants == null
        ? []
        : List<dynamic>.from(participants!.map((x) => x.toJson())),
  };
}

class Participant {
  int? id;
  String? bibNumber;
  String? name;
  String? avatarUrl;
  String? raceStatus;
  int? recordedTime;

  Participant({
    this.id,
    this.bibNumber,
    this.name,
    this.avatarUrl,
    this.raceStatus,
    this.recordedTime,
  });

  Participant copyWith({
    int? id,
    String? bibNumber,
    String? name,
    String? avatarUrl,
    String? raceStatus,
    int? recordedTime,
  }) => Participant(
    id: id ?? this.id,
    bibNumber: bibNumber ?? this.bibNumber,
    name: name ?? this.name,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    raceStatus: raceStatus ?? this.raceStatus,
    recordedTime: recordedTime ?? this.recordedTime,
  );

  factory Participant.fromRawJson(String str) =>
      Participant.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json["id"],
    bibNumber: json["bib_number"],
    name: json["name"],
    avatarUrl: json["avatar_url"],
    raceStatus: json["race_status"],
    recordedTime: json["recorded_time"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "bib_number": bibNumber,
    "name": name,
    "avatar_url": avatarUrl,
    "race_status": raceStatus,
    "recorded_time": recordedTime,
  };
}

class Summary {
  int? total;
  int? finished;
  int? dnf;
  int? dns;
  int? inProgress;
  int? registered;

  Summary({
    this.total,
    this.finished,
    this.dnf,
    this.dns,
    this.inProgress,
    this.registered,
  });

  Summary copyWith({
    int? total,
    int? finished,
    int? dnf,
    int? dns,
    int? inProgress,
    int? registered,
  }) => Summary(
    total: total ?? this.total,
    finished: finished ?? this.finished,
    dnf: dnf ?? this.dnf,
    dns: dns ?? this.dns,
    inProgress: inProgress ?? this.inProgress,
    registered: registered ?? this.registered,
  );

  factory Summary.fromRawJson(String str) => Summary.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
    total: json["total"],
    finished: json["finished"],
    dnf: json["dnf"],
    dns: json["dns"],
    inProgress: json["in_progress"],
    registered: json["registered"],
  );

  Map<String, dynamic> toJson() => {
    "total": total,
    "finished": finished,
    "dnf": dnf,
    "dns": dns,
    "in_progress": inProgress,
    "registered": registered,
  };
}
