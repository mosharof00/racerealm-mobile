import 'dart:convert';

class AchievementsListModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  AchievementsListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  AchievementsListModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => AchievementsListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory AchievementsListModel.fromRawJson(String str) =>
      AchievementsListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AchievementsListModel.fromJson(Map<String, dynamic> json) =>
      AchievementsListModel(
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
  List<Badge>? badges;

  Data({this.badges});

  Data copyWith({List<Badge>? badges}) => Data(badges: badges ?? this.badges);

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    badges: json["badges"] == null
        ? []
        : List<Badge>.from(json["badges"]!.map((x) => Badge.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "badges": badges == null
        ? []
        : List<dynamic>.from(badges!.map((x) => x.toJson())),
  };
}

class Badge {
  String? title;
  String? icon;
  String? description;
  DateTime? completedAt;

  Badge({this.title, this.icon, this.description, this.completedAt});

  Badge copyWith({
    String? title,
    String? icon,
    String? description,
    DateTime? completedAt,
  }) => Badge(
    title: title ?? this.title,
    icon: icon ?? this.icon,
    description: description ?? this.description,
    completedAt: completedAt ?? this.completedAt,
  );

  factory Badge.fromRawJson(String str) => Badge.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Badge.fromJson(Map<String, dynamic> json) => Badge(
    title: json["title"],
    icon: json["icon"],
    description: json["description"],
    completedAt: json["completed_at"] == null
        ? null
        : DateTime.parse(json["completed_at"]),
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "icon": icon,
    "description": description,
    "completed_at": completedAt?.toIso8601String(),
  };
}
