import 'dart:convert';

class UserEventLeaderboardModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    UserEventLeaderboardModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    UserEventLeaderboardModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        UserEventLeaderboardModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory UserEventLeaderboardModel.fromRawJson(String str) => UserEventLeaderboardModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory UserEventLeaderboardModel.fromJson(Map<String, dynamic> json) => UserEventLeaderboardModel(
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
    List<Event>? events;
    Pagination? pagination;

    Data({
        this.events,
        this.pagination,
    });

    Data copyWith({
        List<Event>? events,
        Pagination? pagination,
    }) => 
        Data(
            events: events ?? this.events,
            pagination: pagination ?? this.pagination,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        events: json["events"] == null ? [] : List<Event>.from(json["events"]!.map((x) => Event.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "events": events == null ? [] : List<dynamic>.from(events!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Event {
    String? slug;
    String? title;
    int? totalParticipants;

    Event({
        this.slug,
        this.title,
        this.totalParticipants,
    });

    Event copyWith({
        String? slug,
        String? title,
        int? totalParticipants,
    }) => 
        Event(
            slug: slug ?? this.slug,
            title: title ?? this.title,
            totalParticipants: totalParticipants ?? this.totalParticipants,
        );

    factory Event.fromRawJson(String str) => Event.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Event.fromJson(Map<String, dynamic> json) => Event(
        slug: json["slug"],
        title: json["title"],
        totalParticipants: json["total_participants"],
    );

    Map<String, dynamic> toJson() => {
        "slug": slug,
        "title": title,
        "total_participants": totalParticipants,
    };
}

class Pagination {
    int? currentPage;
    int? lastPage;
    int? perPage;
    int? total;

    Pagination({
        this.currentPage,
        this.lastPage,
        this.perPage,
        this.total,
    });

    Pagination copyWith({
        int? currentPage,
        int? lastPage,
        int? perPage,
        int? total,
    }) => 
        Pagination(
            currentPage: currentPage ?? this.currentPage,
            lastPage: lastPage ?? this.lastPage,
            perPage: perPage ?? this.perPage,
            total: total ?? this.total,
        );

    factory Pagination.fromRawJson(String str) => Pagination.fromJson(json.decode(str));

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
