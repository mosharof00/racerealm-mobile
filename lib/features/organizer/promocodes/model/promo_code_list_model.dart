import 'dart:convert';

class PromoCodeListModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  PromoCodeListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  PromoCodeListModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => PromoCodeListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory PromoCodeListModel.fromRawJson(String str) =>
      PromoCodeListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PromoCodeListModel.fromJson(Map<String, dynamic> json) =>
      PromoCodeListModel(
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
  List<PromoCode>? promoCodes;
  Pagination? pagination;

  Data({this.promoCodes, this.pagination});

  Data copyWith({List<PromoCode>? promoCodes, Pagination? pagination}) => Data(
    promoCodes: promoCodes ?? this.promoCodes,
    pagination: pagination ?? this.pagination,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    promoCodes: json["promo_codes"] == null
        ? []
        : List<PromoCode>.from(
            json["promo_codes"]!.map((x) => PromoCode.fromJson(x)),
          ),
    pagination: json["pagination"] == null
        ? null
        : Pagination.fromJson(json["pagination"]),
  );

  Map<String, dynamic> toJson() => {
    "promo_codes": promoCodes == null
        ? []
        : List<dynamic>.from(promoCodes!.map((x) => x.toJson())),
    "pagination": pagination?.toJson(),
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
    currentPage: json["current_page"],
    lastPage: json["last_page"],
    perPage: json["per_page"],
    total: json["total"],
  );

  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "last_page": lastPage,
    "per_page": perPage,
    "total": total,
  };
}

class PromoCode {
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
  List<Event>? events;
  String? shareLink;
  String? createdAt;

  PromoCode({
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

  PromoCode copyWith({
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
    List<Event>? events,
    String? shareLink,
    String? createdAt,
  }) => PromoCode(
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

  factory PromoCode.fromRawJson(String str) =>
      PromoCode.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PromoCode.fromJson(Map<String, dynamic> json) => PromoCode(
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
        : List<Event>.from(json["events"]!.map((x) => Event.fromJson(x))),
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
    "events": events == null
        ? []
        : List<dynamic>.from(events!.map((x) => x.toJson())),
    "share_link": shareLink,
    "created_at": createdAt,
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
