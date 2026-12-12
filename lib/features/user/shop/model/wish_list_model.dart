import 'dart:convert';

class WishListModel {
  bool? success;
  int? code;
  String? message;
  WishListData? data;
  String? timestamp;

  WishListModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  factory WishListModel.fromRawJson(String str) =>
      WishListModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory WishListModel.fromJson(Map<String, dynamic> json) {
    WishListData? parsedData;
    if (json["data"] != null) {
      if (json["data"] is List) {
        parsedData = WishListData(
          data: List<WishListItem>.from(
            (json["data"] as List).map((x) => WishListItem.fromJson(x)),
          ),
          total: (json["data"] as List).length,
        );
      } else if (json["data"] is Map<String, dynamic>) {
        parsedData = WishListData.fromJson(json["data"]);
      }
    }

    return WishListModel(
      success: json["success"],
      code: json["code"],
      message: json["message"],
      data: parsedData,
      timestamp: json["timestamp"],
    );
  }

  Map<String, dynamic> toJson() => {
        "success": success,
        "code": code,
        "message": message,
        "data": data?.toJson(),
        "timestamp": timestamp,
      };
}

class WishListData {
  List<WishListItem>? data;
  int? total;
  bool? hasMorePages;

  WishListData({
    this.data,
    this.total,
    this.hasMorePages,
  });

  factory WishListData.fromJson(Map<String, dynamic> json) {
    final rawList = json["data"] ??
        json["items"] ??
        json["wishlist"] ??
        json["products"];
    return WishListData(
      data: rawList == null || rawList is! List
          ? []
          : List<WishListItem>.from(
              rawList.map((x) => WishListItem.fromJson(x)),
            ),
      total: json["total"],
      hasMorePages: json["has_more_pages"],
    );
  }

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "total": total,
        "has_more_pages": hasMorePages,
      };
}

class WishListItem {
  int? id;
  String? name;
  String? slug;
  String? firstVariantSku;
  String? regularPrice;
  String? salePrice;
  int? pointsPrice;
  String? featuredImageFullUrl;
  bool? isWishlisted;

  WishListItem({
    this.id,
    this.name,
    this.slug,
    this.firstVariantSku,
    this.regularPrice,
    this.salePrice,
    this.pointsPrice,
    this.featuredImageFullUrl,
    this.isWishlisted,
  });

  factory WishListItem.fromJson(dynamic json) {
    if (json is! Map<String, dynamic>) {
      return WishListItem();
    }

    final Map<String, dynamic> itemMap =
        (json["product"] is Map<String, dynamic>)
            ? json["product"]
            : (json["item"] is Map<String, dynamic>)
                ? json["item"]
                : (json["shop_item"] is Map<String, dynamic>)
                    ? json["shop_item"]
                    : json;

    int? parsedPoints;
    final rawPoints = itemMap["points_price"] ??
        itemMap["points"] ??
        json["points_price"] ??
        json["points"];
    if (rawPoints != null) {
      parsedPoints = int.tryParse(rawPoints.toString());
    }

    return WishListItem(
      id: json["id"] is int
          ? json["id"]
          : (itemMap["id"] is int ? itemMap["id"] : null),
      name:
          itemMap["name"] ?? itemMap["title"] ?? json["name"] ?? json["title"],
      slug: itemMap["slug"] ?? json["slug"],
      firstVariantSku: itemMap["first_variant_sku"] ?? json["first_variant_sku"],
      regularPrice: itemMap["regular_price"]?.toString() ??
          itemMap["price"]?.toString() ??
          json["regular_price"]?.toString() ??
          json["price"]?.toString(),
      salePrice:
          itemMap["sale_price"]?.toString() ?? json["sale_price"]?.toString(),
      pointsPrice: parsedPoints,
      featuredImageFullUrl: itemMap["featured_image_full_url"] ??
          itemMap["image"] ??
          itemMap["imageUrl"] ??
          json["featured_image_full_url"] ??
          json["image"] ??
          json["imageUrl"],
      isWishlisted: json["is_wishlisted"] ?? itemMap["is_wishlisted"] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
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

