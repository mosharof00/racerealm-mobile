import 'dart:convert';

class EmailListModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  EmailListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  EmailListModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => EmailListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory EmailListModel.fromRawJson(String str) =>
      EmailListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EmailListModel.fromJson(Map<String, dynamic> json) => EmailListModel(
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
  List<Email>? emails;
  Pagination? pagination;

  Data({this.emails, this.pagination});

  Data copyWith({List<Email>? emails, Pagination? pagination}) => Data(
    emails: emails ?? this.emails,
    pagination: pagination ?? this.pagination,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    emails: json["emails"] == null
        ? []
        : List<Email>.from(json["emails"]!.map((x) => Email.fromJson(x))),
    pagination: json["pagination"] == null
        ? null
        : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "emails": emails == null
        ? []
        : List<dynamic>.from(emails!.map((x) => x.toJson())),
    "pagination": pagination?.toJson(),
  };
}

class Email {
  int? id;
  String? audienceTitle;
  Event? event;
  String? subject;
  String? status;
  DateTime? createdAt;

  Email({
    this.id,
    this.audienceTitle,
    this.event,
    this.subject,
    this.status,
    this.createdAt,
  });

  Email copyWith({
    int? id,
    String? audienceTitle,
    Event? event,
    String? subject,
    String? status,
    DateTime? createdAt,
  }) => Email(
    id: id ?? this.id,
    audienceTitle: audienceTitle ?? this.audienceTitle,
    event: event ?? this.event,
    subject: subject ?? this.subject,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );

  factory Email.fromRawJson(String str) => Email.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Email.fromJson(Map<String, dynamic> json) => Email(
    id: json["id"],
    audienceTitle: json["audience_title"],
    event: json["event"] == null ? null : Event.fromJson(json["event"]),
    subject: json["subject"],
    status: json["status"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "audience_title": audienceTitle,
    "event": event?.toJson(),
    "subject": subject,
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
