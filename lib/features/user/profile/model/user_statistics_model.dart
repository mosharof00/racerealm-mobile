import 'dart:convert';

class UserStatisticsModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    UserStatisticsModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    UserStatisticsModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        UserStatisticsModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory UserStatisticsModel.fromRawJson(String str) => UserStatisticsModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory UserStatisticsModel.fromJson(Map<String, dynamic> json) => UserStatisticsModel(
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
    String? totalMiles;
    int? totalEvents;
    int? totalPosts;
    int? pointsBalance;

    Data({
        this.totalMiles,
        this.totalEvents,
        this.totalPosts,
        this.pointsBalance,
    });

    Data copyWith({
        String? totalMiles,
        int? totalEvents,
        int? totalPosts,
        int? pointsBalance,
    }) => 
        Data(
            totalMiles: totalMiles ?? this.totalMiles,
            totalEvents: totalEvents ?? this.totalEvents,
            totalPosts: totalPosts ?? this.totalPosts,
            pointsBalance: pointsBalance ?? this.pointsBalance,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        totalMiles: json["total_miles"]?.toString(),
        totalEvents: json["total_events"] is int
            ? json["total_events"]
            : int.tryParse(json["total_events"]?.toString() ?? ''),
        totalPosts: json["total_posts"] is int
            ? json["total_posts"]
            : int.tryParse(json["total_posts"]?.toString() ?? ''),
        pointsBalance: json["points_balance"] is int
            ? json["points_balance"]
            : int.tryParse(json["points_balance"]?.toString() ?? ''),
    );

    Map<String, dynamic> toJson() => {
        "total_miles": totalMiles,
        "total_events": totalEvents,
        "total_posts": totalPosts,
        "points_balance": pointsBalance,
    };
}
