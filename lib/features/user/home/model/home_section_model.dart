import 'dart:convert';

class HomeSectionModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  HomeSectionModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  HomeSectionModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => HomeSectionModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory HomeSectionModel.fromRawJson(String str) =>
      HomeSectionModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory HomeSectionModel.fromJson(Map<String, dynamic> json) =>
      HomeSectionModel(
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
  List<FeaturedEvent>? featuredEvents;
  List<UpcomingEvent>? upcomingEvents;
  List<Shop>? shops;
  List<FeaturedEvent>? nextAdventures;
  List<SuggestedForYou>? suggestedForYou;

  Data({
    this.featuredEvents,
    this.upcomingEvents,
    this.shops,
    this.nextAdventures,
    this.suggestedForYou,
  });

  Data copyWith({
    List<FeaturedEvent>? featuredEvents,
    List<UpcomingEvent>? upcomingEvents,
    List<Shop>? shops,
    List<FeaturedEvent>? nextAdventures,
    List<SuggestedForYou>? suggestedForYou,
  }) => Data(
    featuredEvents: featuredEvents ?? this.featuredEvents,
    upcomingEvents: upcomingEvents ?? this.upcomingEvents,
    shops: shops ?? this.shops,
    nextAdventures: nextAdventures ?? this.nextAdventures,
    suggestedForYou: suggestedForYou ?? this.suggestedForYou,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    featuredEvents: json["featured_events"] == null
        ? []
        : List<FeaturedEvent>.from(
            json["featured_events"]!.map((x) => FeaturedEvent.fromJson(x)),
          ),
    upcomingEvents: json["upcoming_events"] == null
        ? []
        : List<UpcomingEvent>.from(
            json["upcoming_events"]!.map((x) => UpcomingEvent.fromJson(x)),
          ),
    shops: json["shops"] == null
        ? []
        : List<Shop>.from(json["shops"]!.map((x) => Shop.fromJson(x))),
    nextAdventures: json["next_adventures"] == null
        ? []
        : List<FeaturedEvent>.from(
            json["next_adventures"]!.map((x) => FeaturedEvent.fromJson(x)),
          ),
    suggestedForYou: json["suggested_for_you"] == null
        ? []
        : List<SuggestedForYou>.from(
            json["suggested_for_you"]!.map((x) => SuggestedForYou.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "featured_events": featuredEvents == null
        ? []
        : List<dynamic>.from(featuredEvents!.map((x) => x.toJson())),
    "upcoming_events": upcomingEvents == null
        ? []
        : List<dynamic>.from(upcomingEvents!.map((x) => x.toJson())),
    "shops": shops == null
        ? []
        : List<dynamic>.from(shops!.map((x) => x.toJson())),
    "next_adventures": nextAdventures == null
        ? []
        : List<dynamic>.from(nextAdventures!.map((x) => x.toJson())),
    "suggested_for_you": suggestedForYou == null
        ? []
        : List<dynamic>.from(suggestedForYou!.map((x) => x.toJson())),
  };
}

class FeaturedEvent {
  String? slug;
  String? title;
  String? coverUrl;
  String? locationName;
  String? price;
  bool? isJoined;
  Tag? tag;

  FeaturedEvent({
    this.slug,
    this.title,
    this.coverUrl,
    this.locationName,
    this.price,
    this.isJoined,
    this.tag,
  });

  FeaturedEvent copyWith({
    String? slug,
    String? title,
    String? coverUrl,
    String? locationName,
    String? price,
    bool? isJoined,
    Tag? tag,
  }) => FeaturedEvent(
    slug: slug ?? this.slug,
    title: title ?? this.title,
    coverUrl: coverUrl ?? this.coverUrl,
    locationName: locationName ?? this.locationName,
    price: price ?? this.price,
    isJoined: isJoined ?? this.isJoined,
    tag: tag ?? this.tag,
  );

  factory FeaturedEvent.fromRawJson(String str) =>
      FeaturedEvent.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory FeaturedEvent.fromJson(Map<String, dynamic> json) => FeaturedEvent(
    slug: json["slug"],
    title: json["title"],
    coverUrl: json["cover_url"],
    locationName: json["location_name"],
    price: json["price"],
    isJoined: json["is_joined"],
    tag: tagValues.map[json["tag"]],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "title": title,
    "cover_url": coverUrl,
    "location_name": locationName,
    "price": price,
    "is_joined": isJoined,
    "tag": tagValues.reverse[tag],
  };
}

enum Tag { NEW, POPULAR }

final tagValues = EnumValues({"New": Tag.NEW, "Popular": Tag.POPULAR});

class Shop {
  String? name;
  String? slug;
  String? firstVariantSku;
  String? regularPrice;
  String? salePrice;
  String? finalPrice;
  int? pointsPrice;
  String? featuredImageFullUrl;

  Shop({
    this.name,
    this.slug,
    this.firstVariantSku,
    this.regularPrice,
    this.salePrice,
    this.finalPrice,
    this.pointsPrice,
    this.featuredImageFullUrl,
  });

  Shop copyWith({
    String? name,
    String? slug,
    String? firstVariantSku,
    String? regularPrice,
    String? salePrice,
    String? finalPrice,
    int? pointsPrice,
    String? featuredImageFullUrl,
  }) => Shop(
    name: name ?? this.name,
    slug: slug ?? this.slug,
    firstVariantSku: firstVariantSku ?? this.firstVariantSku,
    regularPrice: regularPrice ?? this.regularPrice,
    salePrice: salePrice ?? this.salePrice,
    finalPrice: finalPrice ?? this.finalPrice,
    pointsPrice: pointsPrice ?? this.pointsPrice,
    featuredImageFullUrl: featuredImageFullUrl ?? this.featuredImageFullUrl,
  );

  factory Shop.fromRawJson(String str) => Shop.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Shop.fromJson(Map<String, dynamic> json) => Shop(
    name: json["name"],
    slug: json["slug"],
    firstVariantSku: json["first_variant_sku"],
    regularPrice: json["regular_price"],
    salePrice: json["sale_price"],
    finalPrice: json["final_price"],
    pointsPrice: json["points_price"],
    featuredImageFullUrl: json["featured_image_full_url"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "slug": slug,
    "first_variant_sku": firstVariantSku,
    "regular_price": regularPrice,
    "sale_price": salePrice,
    "final_price": finalPrice,
    "points_price": pointsPrice,
    "featured_image_full_url": featuredImageFullUrl,
  };
}

class SuggestedForYou {
  String? slug;
  String? title;
  String? coverUrl;
  int? progressPercentage;
  bool? isJoined;

  SuggestedForYou({
    this.slug,
    this.title,
    this.coverUrl,
    this.progressPercentage,
    this.isJoined,
  });

  SuggestedForYou copyWith({
    String? slug,
    String? title,
    String? coverUrl,
    int? progressPercentage,
    bool? isJoined,
  }) => SuggestedForYou(
    slug: slug ?? this.slug,
    title: title ?? this.title,
    coverUrl: coverUrl ?? this.coverUrl,
    progressPercentage: progressPercentage ?? this.progressPercentage,
    isJoined: isJoined ?? this.isJoined,
  );

  factory SuggestedForYou.fromRawJson(String str) =>
      SuggestedForYou.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SuggestedForYou.fromJson(Map<String, dynamic> json) =>
      SuggestedForYou(
        slug: json["slug"],
        title: json["title"],
        coverUrl: json["cover_url"],
        progressPercentage: json["progress_percentage"],
        isJoined: json["is_joined"],
      );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "title": title,
    "cover_url": coverUrl,
    "progress_percentage": progressPercentage,
    "is_joined": isJoined,
  };
}

class UpcomingEvent {
  String? slug;
  String? title;
  String? coverUrl;
  DateTime? startDate;
  int? points;
  String? locationName;
  bool? isJoined;

  UpcomingEvent({
    this.slug,
    this.title,
    this.coverUrl,
    this.startDate,
    this.points,
    this.locationName,
    this.isJoined,
  });

  UpcomingEvent copyWith({
    String? slug,
    String? title,
    String? coverUrl,
    DateTime? startDate,
    int? points,
    String? locationName,
    bool? isJoined,
  }) => UpcomingEvent(
    slug: slug ?? this.slug,
    title: title ?? this.title,
    coverUrl: coverUrl ?? this.coverUrl,
    startDate: startDate ?? this.startDate,
    points: points ?? this.points,
    locationName: locationName ?? this.locationName,
    isJoined: isJoined ?? this.isJoined,
  );

  factory UpcomingEvent.fromRawJson(String str) =>
      UpcomingEvent.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UpcomingEvent.fromJson(Map<String, dynamic> json) => UpcomingEvent(
    slug: json["slug"],
    title: json["title"],
    coverUrl: json["cover_url"],
    startDate: json["start_date"] == null
        ? null
        : DateTime.parse(json["start_date"]),
    points: json["points"],
    locationName: json["location_name"],
    isJoined: json["is_joined"],
  );

  Map<String, dynamic> toJson() => {
    "slug": slug,
    "title": title,
    "cover_url": coverUrl,
    "start_date": startDate?.toIso8601String(),
    "points": points,
    "location_name": locationName,
    "is_joined": isJoined,
  };
}

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
