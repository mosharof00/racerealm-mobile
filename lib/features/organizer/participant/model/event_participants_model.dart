import 'dart:convert';

class EventParticipantsModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  EventParticipantsModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  EventParticipantsModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => EventParticipantsModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory EventParticipantsModel.fromRawJson(String str) =>
      EventParticipantsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EventParticipantsModel.fromJson(Map<String, dynamic> json) =>
      EventParticipantsModel(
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
  List<Participant>? participants;
  Pagination? pagination;

  Data({this.event, this.participants, this.pagination});

  Data copyWith({
    Event? event,
    List<Participant>? participants,
    Pagination? pagination,
  }) => Data(
    event: event ?? this.event,
    participants: participants ?? this.participants,
    pagination: pagination ?? this.pagination,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    event: json["event"] == null ? null : Event.fromJson(json["event"]),
    participants: json["participants"] == null
        ? []
        : List<Participant>.from(
            json["participants"]!.map((x) => Participant.fromJson(x)),
          ),
    pagination: json["pagination"] == null
        ? null
        : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "event": event?.toJson(),
    "participants": participants == null
        ? []
        : List<dynamic>.from(participants!.map((x) => x.toJson())),
    "pagination": pagination?.toJson(),
  };
}

class Event {
  String? slug;
  String? title;
  String? distanceMeters;
  int? totalParticipants;

  Event({this.slug, this.title, this.distanceMeters, this.totalParticipants});

  Event copyWith({
    String? slug,
    String? title,
    String? distanceMeters,
    int? totalParticipants,
  }) => Event(
    slug: slug ?? this.slug,
    title: title ?? this.title,
    distanceMeters: distanceMeters ?? this.distanceMeters,
    totalParticipants: totalParticipants ?? this.totalParticipants,
  );

  factory Event.fromRawJson(String str) => Event.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    slug: json["slug"],
    title: json["title"],
    distanceMeters: json["distance_meters"],
    totalParticipants: json["total_participants"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "title": title,
    "distance_meters": distanceMeters,
    "total_participants": totalParticipants,
  };
}

class Pagination {
  int? total;
  int? perPage;
  int? currentPage;
  int? lastPage;

  Pagination({this.total, this.perPage, this.currentPage, this.lastPage});

  Pagination copyWith({
    int? total,
    int? perPage,
    int? currentPage,
    int? lastPage,
  }) => Pagination(
    total: total ?? this.total,
    perPage: perPage ?? this.perPage,
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
  );

  factory Pagination.fromRawJson(String str) =>
      Pagination.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    total: json["total"],
    perPage: json["per_page"],
    currentPage: json["current_page"],
    lastPage: json["last_page"],
  );

  Map<String, dynamic> toJson() => {
    "total": total,
    "per_page": perPage,
    "current_page": currentPage,
    "last_page": lastPage,
  };
}

class Participant {
  int? id;
  dynamic bibNumber;
  String? firstName;
  String? username;
  String? email;
  String? avatarUrl;
  String? raceStatus;
  DateTime? registeredAt;
  AttendeeData? attendeeData;

  Participant({
    this.id,
    this.bibNumber,
    this.firstName,
    this.username,
    this.email,
    this.avatarUrl,
    this.raceStatus,
    this.registeredAt,
    this.attendeeData,
  });

  Participant copyWith({
    int? id,
    dynamic bibNumber,
    String? firstName,
    String? username,
    String? email,
    String? avatarUrl,
    String? raceStatus,
    DateTime? registeredAt,
    AttendeeData? attendeeData,
  }) => Participant(
    id: id ?? this.id,
    bibNumber: bibNumber ?? this.bibNumber,
    firstName: firstName ?? this.firstName,
    username: username ?? this.username,
    email: email ?? this.email,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    raceStatus: raceStatus ?? this.raceStatus,
    registeredAt: registeredAt ?? this.registeredAt,
    attendeeData: attendeeData ?? this.attendeeData,
  );

  factory Participant.fromRawJson(String str) =>
      Participant.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json["id"],
    bibNumber: json["bib_number"],
    firstName: json["first_name"],
    username: json["username"],
    email: json["email"],
    avatarUrl: json["avatar_url"],
    raceStatus: json["race_status"],
    registeredAt: json["registered_at"] == null
        ? null
        : DateTime.parse(json["registered_at"]),
    attendeeData: json["attendee_data"] == null
        ? null
        : AttendeeData.fromJson(json["attendee_data"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "bib_number": bibNumber,
    "first_name": firstName,
    "username": username,
    "email": email,
    "avatar_url": avatarUrl,
    "race_status": raceStatus,
    "registered_at": registeredAt?.toIso8601String(),
    "attendee_data": attendeeData?.toJson(),
  };
}

class AttendeeData {
  String? age;
  String? email;
  String? gender;
  String? custom1;
  String? custom2;
  String? lastName;
  String? firstName;
  String? phoneNumber;
  DateTime? dateOfBirth;

  AttendeeData({
    this.age,
    this.email,
    this.gender,
    this.custom1,
    this.custom2,
    this.lastName,
    this.firstName,
    this.phoneNumber,
    this.dateOfBirth,
  });

  AttendeeData copyWith({
    String? age,
    String? email,
    String? gender,
    String? custom1,
    String? custom2,
    String? lastName,
    String? firstName,
    String? phoneNumber,
    DateTime? dateOfBirth,
  }) => AttendeeData(
    age: age ?? this.age,
    email: email ?? this.email,
    gender: gender ?? this.gender,
    custom1: custom1 ?? this.custom1,
    custom2: custom2 ?? this.custom2,
    lastName: lastName ?? this.lastName,
    firstName: firstName ?? this.firstName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
  );

  factory AttendeeData.fromRawJson(String str) =>
      AttendeeData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AttendeeData.fromJson(Map<String, dynamic> json) => AttendeeData(
    age: json["age"],
    email: json["email"],
    gender: json["gender"],
    custom1: json["custom_1"],
    custom2: json["custom_2"],
    lastName: json["last_name"],
    firstName: json["first_name"],
    phoneNumber: json["phone_number"],
    dateOfBirth: json["date_of_birth"] == null
        ? null
        : DateTime.parse(json["date_of_birth"]),
  );

  Map<String, dynamic> toJson() => {
    "age": age,
    "email": email,
    "gender": gender,
    "custom_1": custom1,
    "custom_2": custom2,
    "last_name": lastName,
    "first_name": firstName,
    "phone_number": phoneNumber,
    "date_of_birth": dateOfBirth == null
        ? null
        : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
  };
}
