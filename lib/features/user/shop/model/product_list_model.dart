import 'dart:convert';

class ProducListModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    ProducListModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    ProducListModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        ProducListModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory ProducListModel.fromRawJson(String str) => ProducListModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ProducListModel.fromJson(Map<String, dynamic> json) => ProducListModel(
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
    List<Datum>? data;
    int? total;
    bool? hasMorePages;

    Data({
        this.data,
        this.total,
        this.hasMorePages,
    });

    Data copyWith({
        List<Datum>? data,
        int? total,
        bool? hasMorePages,
    }) => 
        Data(
            data: data ?? this.data,
            total: total ?? this.total,
            hasMorePages: hasMorePages ?? this.hasMorePages,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        total: json["total"],
        hasMorePages: json["has_more_pages"],
    );

    Map<String, dynamic> toJson() => {
        "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total": total,
        "has_more_pages": hasMorePages,
    };
}

class Datum {
    String? name;
    String? slug;
    String? firstVariantSku;
    String? regularPrice;
    String? salePrice;
    int? pointsPrice;
    String? featuredImageFullUrl;
    bool? isWishlisted;
    String? type;
    bool? isInCart;

    Datum({
        this.type,
        this.isInCart,
        this.name,
        this.slug,
        this.firstVariantSku,
        this.regularPrice,
        this.salePrice,
        this.pointsPrice,
        this.featuredImageFullUrl,
        this.isWishlisted,
    });

    Datum copyWith({
        String? name,
        String? slug,
        String? firstVariantSku,
        String? regularPrice,
        String? salePrice,
        int? pointsPrice,
        String? featuredImageFullUrl,
        bool? isWishlisted,
    }) => 
        Datum(
            name: name ?? this.name,
            slug: slug ?? this.slug,
            firstVariantSku: firstVariantSku ?? this.firstVariantSku,
            regularPrice: regularPrice ?? this.regularPrice,
            salePrice: salePrice ?? this.salePrice,
            pointsPrice: pointsPrice ?? this.pointsPrice,
            featuredImageFullUrl: featuredImageFullUrl ?? this.featuredImageFullUrl,
            isWishlisted: isWishlisted ?? this.isWishlisted,
        );

    factory Datum.fromRawJson(String str) => Datum.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        name: json["name"],
        slug: json["slug"],
        firstVariantSku: json["first_variant_sku"],
        regularPrice: json["regular_price"],
        salePrice: json["sale_price"],
        pointsPrice: json["points_price"],
        featuredImageFullUrl: json["featured_image_full_url"],
        isWishlisted: json["is_wishlisted"] ?? json["is_favorite"] ?? json["isWishlisted"],
        type: json["type"],
        isInCart: json["is_in_cart"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "slug": slug,
        "first_variant_sku": firstVariantSku,
        "regular_price": regularPrice,
        "sale_price": salePrice,
        "points_price": pointsPrice,
        "featured_image_full_url": featuredImageFullUrl,
        "is_wishlisted": isWishlisted,
    };
}
