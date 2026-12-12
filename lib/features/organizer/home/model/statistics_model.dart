import 'dart:convert';

class StatisticsModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;

  StatisticsModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
  });

  StatisticsModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
  }) => StatisticsModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
  );

  factory StatisticsModel.fromRawJson(String str) =>
      StatisticsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StatisticsModel.fromJson(Map<String, dynamic> json) =>
      StatisticsModel(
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
  int? totalEvents;
  int? totalParticipants;
  String? totalRevenue;
  String? totalSell;
  int? totalClubs;
  int? totalPosts;
  int? totalMembers;
  int? totalPendingMembers;

  Data({
    this.totalEvents,
    this.totalParticipants,
    this.totalRevenue,
    this.totalSell,
    this.totalClubs,
    this.totalPosts,
    this.totalMembers,
    this.totalPendingMembers,
  });

  Data copyWith({
    int? totalEvents,
    int? totalParticipants,
    String? totalRevenue,
    String? totalSell,
    int? totalClubs,
    int? totalPosts,
    int? totalMembers,
    int? totalPendingMembers,
  }) => Data(
    totalEvents: totalEvents ?? this.totalEvents,
    totalParticipants: totalParticipants ?? this.totalParticipants,
    totalRevenue: totalRevenue ?? this.totalRevenue,
    totalSell: totalSell ?? this.totalSell,
    totalClubs: totalClubs ?? this.totalClubs,
    totalPosts: totalPosts ?? this.totalPosts,
    totalMembers: totalMembers ?? this.totalMembers,
    totalPendingMembers: totalPendingMembers ?? this.totalPendingMembers,
  );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    totalEvents: json["total_events"],
    totalParticipants: json["total_participants"],
    totalRevenue: json["total_revenue"]?.toString(),
    totalSell: json["total_sell"]?.toString(),
    totalClubs: json["total_clubs"],
    totalPosts: json["total_posts"],
    totalMembers: json["total_members"],
    totalPendingMembers: json["total_pending_members"],
  );

  Map<String, dynamic> toJson() => {
    "total_events": totalEvents,
    "total_participants": totalParticipants,
    "total_revenue": totalRevenue,
    "total_sell": totalSell,
    "total_clubs": totalClubs,
    "total_posts": totalPosts,
    "total_members": totalMembers,
    "total_pending_members": totalPendingMembers,
  };
}
