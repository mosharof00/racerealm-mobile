import 'dart:convert';

class EmailDetailsModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  EmailDetailsModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  EmailDetailsModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => EmailDetailsModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory EmailDetailsModel.fromRawJson(String str) =>
      EmailDetailsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EmailDetailsModel.fromJson(Map<String, dynamic> json) =>
      EmailDetailsModel(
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
  int? id;
  String? audienceType;
  String? audienceTitle;
  Event? event;
  String? subject;
  String? message;
  String? recipientLabel;
  String? status;
  DateTime? createdAt;

  Data({
    this.id,
    this.audienceType,
    this.audienceTitle,
    this.event,
    this.subject,
    this.message,
    this.recipientLabel,
    this.status,
    this.createdAt,
  });

  Data copyWith({
    int? id,
    String? audienceType,
    String? audienceTitle,
    Event? event,
    String? subject,
    String? message,
    String? recipientLabel,
    String? status,
    DateTime? createdAt,
  }) => Data(
    id: id ?? this.id,
    audienceType: audienceType ?? this.audienceType,
    audienceTitle: audienceTitle ?? this.audienceTitle,
    event: event ?? this.event,
    subject: subject ?? this.subject,
    message: message ?? this.message,
    recipientLabel: recipientLabel ?? this.recipientLabel,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    audienceType: json["audience_type"],
    audienceTitle: json["audience_title"],
    event: json["event"] == null ? null : Event.fromJson(json["event"]),
    subject: json["subject"],
    message: json["message"],
    recipientLabel: json["recipient_label"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "audience_type": audienceType,
    "audience_title": audienceTitle,
    "event": event?.toJson(),
    "subject": subject,
    "message": message,
    "recipient_label": recipientLabel,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
  };
}

class Event {
  String? slug;
  String? title;

  Event({this.slug, this.title});

  Event copyWith({String? slug, String? title}) =>
      Event(slug: slug ?? this.slug, title: title ?? this.title);

  factory Event.fromRawJson(String str) => Event.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Event.fromJson(Map<String, dynamic> json) =>
      Event(slug: json["slug"], title: json["title"]);

  Map<String, dynamic> toJson() => {"slug": slug, "title": title};
}
