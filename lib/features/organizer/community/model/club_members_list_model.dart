import 'dart:convert';

class ClubMembersListModel {
  bool? success;
  int? code;
  String? message;
  List<Datum>? data;
  String? timestamp;

  ClubMembersListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  ClubMembersListModel copyWith({
    bool? success,
    int? code,
    String? message,
    List<Datum>? data,
    String? timestamp,
  }) => ClubMembersListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory ClubMembersListModel.fromRawJson(String str) =>
      ClubMembersListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ClubMembersListModel.fromJson(Map<String, dynamic> json) =>
      ClubMembersListModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        timestamp: json["timestamp"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "code": code,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
    "timestamp": timestamp,
  };
}

class Datum {
  String? username;
  String? firstName;
  String? avatar;
  String? location;
  String? status;
  DateTime? requestedAt;

  Datum({
    this.username,
    this.firstName,
    this.avatar,
    this.location,
    this.status,
    this.requestedAt,
  });

  Datum copyWith({
    String? username,
    String? firstName,
    String? avatar,
    String? location,
    String? status,
    DateTime? requestedAt,
  }) => Datum(
    username: username ?? this.username,
    firstName: firstName ?? this.firstName,
    avatar: avatar ?? this.avatar,
    location: location ?? this.location,
    status: status ?? this.status,
    requestedAt: requestedAt ?? this.requestedAt,
  );

  factory Datum.fromRawJson(String str) => Datum.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    username: json["username"],
    firstName: json["first_name"],
    avatar: json["avatar"],
    location: json["location"],
    status: json["status"],
    requestedAt: json["requested_at"] == null
        ? null
        : DateTime.parse(json["requested_at"]),
  );

  Map<String, dynamic> toJson() => {
    "username": username,
    "first_name": firstName,
    "avatar": avatar,
    "location": location,
    "status": status,
    "requested_at": requestedAt?.toIso8601String(),
  };
}
