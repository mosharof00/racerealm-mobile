import 'dart:convert';

class OrgNotificationModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  OrgNotificationModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  OrgNotificationModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => OrgNotificationModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory OrgNotificationModel.fromRawJson(String str) =>
      OrgNotificationModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OrgNotificationModel.fromJson(Map<String, dynamic> json) =>
      OrgNotificationModel(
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
  List<NotificationSetting>? notificationSettings;

  Data({this.notificationSettings});

  Data copyWith({List<NotificationSetting>? notificationSettings}) => Data(
    notificationSettings: notificationSettings ?? this.notificationSettings,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    notificationSettings: json["notification_settings"] == null
        ? []
        : List<NotificationSetting>.from(
            json["notification_settings"]!.map(
              (x) => NotificationSetting.fromJson(x),
            ),
          ),
  );

  Map<String, dynamic> toJson() => {
    "notification_settings": notificationSettings == null
        ? []
        : List<dynamic>.from(notificationSettings!.map((x) => x.toJson())),
  };
}

class NotificationSetting {
  String? type;
  String? label;
  bool? enabled;

  NotificationSetting({this.type, this.label, this.enabled});

  NotificationSetting copyWith({String? type, String? label, bool? enabled}) =>
      NotificationSetting(
        type: type ?? this.type,
        label: label ?? this.label,
        enabled: enabled ?? this.enabled,
      );

  factory NotificationSetting.fromRawJson(String str) =>
      NotificationSetting.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationSetting.fromJson(Map<String, dynamic> json) =>
      NotificationSetting(
        type: json["type"],
        label: json["label"],
        enabled: json["enabled"],
      );

  Map<String, dynamic> toJson() => {
    "type": type,
    "label": label,
    "enabled": enabled,
  };
}
