import 'dart:convert';

class ShopCategoriesModel {
    bool? success;
    int? code;
    String? message;
    List<Datum>? data;
    String? timestamp;

    ShopCategoriesModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    ShopCategoriesModel copyWith({
        bool? success,
        int? code,
        String? message,
        List<Datum>? data,
        String? timestamp,
    }) => 
        ShopCategoriesModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory ShopCategoriesModel.fromRawJson(String str) => ShopCategoriesModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ShopCategoriesModel.fromJson(Map<String, dynamic> json) => ShopCategoriesModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        timestamp: json["timestamp"],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "code": code,
        "message": message,
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "timestamp": timestamp,
    };
}

class Datum {
    String? name;
    String? slug;

    Datum({
        this.name,
        this.slug,
    });

    Datum copyWith({
        String? name,
        String? slug,
    }) => 
        Datum(
            name: name ?? this.name,
            slug: slug ?? this.slug,
        );

    factory Datum.fromRawJson(String str) => Datum.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        name: json["name"],
        slug: json["slug"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "slug": slug,
    };
}
