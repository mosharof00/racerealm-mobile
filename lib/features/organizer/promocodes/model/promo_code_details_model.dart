import 'dart:convert';

class PromoCodeDetailsModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  PromoCodeDetailsModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  PromoCodeDetailsModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => PromoCodeDetailsModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory PromoCodeDetailsModel.fromRawJson(String str) =>
      PromoCodeDetailsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PromoCodeDetailsModel.fromJson(Map<String, dynamic> json) =>
      PromoCodeDetailsModel(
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
  String? slug;
  String? name;
  String? code;
  String? discountType;
  String? discountValue;
  int? maxUses;
  int? usedCount;
  DateTime? startDate;
  DateTime? endDate;
  String? applyTo;
  String? status;
  bool? isValid;
  List<dynamic>? events;
  String? shareLink;
  String? createdAt;

  Data({
    this.slug,
    this.name,
    this.code,
    this.discountType,
    this.discountValue,
    this.maxUses,
    this.usedCount,
    this.startDate,
    this.endDate,
    this.applyTo,
    this.status,
    this.isValid,
    this.events,
    this.shareLink,
    this.createdAt,
  });

  Data copyWith({
    String? slug,
    String? name,
    String? code,
    String? discountType,
    String? discountValue,
    int? maxUses,
    int? usedCount,
    DateTime? startDate,
    DateTime? endDate,
    String? applyTo,
    String? status,
    bool? isValid,
    List<dynamic>? events,
    String? shareLink,
    String? createdAt,
  }) => Data(
    slug: slug ?? this.slug,
    name: name ?? this.name,
    code: code ?? this.code,
    discountType: discountType ?? this.discountType,
    discountValue: discountValue ?? this.discountValue,
    maxUses: maxUses ?? this.maxUses,
    usedCount: usedCount ?? this.usedCount,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    applyTo: applyTo ?? this.applyTo,
    status: status ?? this.status,
    isValid: isValid ?? this.isValid,
    events: events ?? this.events,
    shareLink: shareLink ?? this.shareLink,
    createdAt: createdAt ?? this.createdAt,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    slug: json["slug"],
    name: json["name"],
    code: json["code"],
    discountType: json["discount_type"],
    discountValue: json["discount_value"],
    maxUses: json["max_uses"],
    usedCount: json["used_count"],
    startDate: json["start_date"] == null
        ? null
        : DateTime.parse(json["start_date"]),
    endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
    applyTo: json["apply_to"],
    status: json["status"],
    isValid: json["is_valid"],
    events: json["events"] == null
        ? []
        : List<dynamic>.from(json["events"]!.map((x) => x)),
    shareLink: json["share_link"],
    createdAt: json["created_at"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "name": name,
    "code": code,
    "discount_type": discountType,
    "discount_value": discountValue,
    "max_uses": maxUses,
    "used_count": usedCount,
    "start_date": startDate?.toIso8601String(),
    "end_date": endDate?.toIso8601String(),
    "apply_to": applyTo,
    "status": status,
    "is_valid": isValid,
    "events": events == null ? [] : List<dynamic>.from(events!.map((x) => x)),
    "share_link": shareLink,
    "created_at": createdAt,
  };
}
