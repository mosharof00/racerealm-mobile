import 'dart:convert';

class MakeWishListModel {
  final bool? success;
  final int? code;
  final String? message;
  final Data? data;
  final String? timestamp;

  MakeWishListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  MakeWishListModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => MakeWishListModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory MakeWishListModel.fromRawJson(String str) =>
      MakeWishListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MakeWishListModel.fromJson(Map<String, dynamic> json) =>
      MakeWishListModel(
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
  final bool? isWishlisted;

  Data({this.isWishlisted});

  Data copyWith({bool? isWishlisted}) =>
      Data(isWishlisted: isWishlisted ?? this.isWishlisted);

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) =>
      Data(isWishlisted: json["is_wishlisted"] ?? json["isWishlisted"]);

  Map<String, dynamic> toJson() => {"is_wishlisted": isWishlisted};
}
