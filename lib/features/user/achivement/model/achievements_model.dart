import 'dart:convert';

class AchievementsModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    AchievementsModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    AchievementsModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        AchievementsModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory AchievementsModel.fromRawJson(String str) => AchievementsModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory AchievementsModel.fromJson(Map<String, dynamic> json) => AchievementsModel(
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
    List<Badge>? badges;
    int? badgesCount;
    int? certificatesCount;
    NextMilestone? nextMilestone;

    Data({
        this.badges,
        this.badgesCount,
        this.certificatesCount,
        this.nextMilestone,
    });

    Data copyWith({
        List<Badge>? badges,
        int? badgesCount,
        int? certificatesCount,
        NextMilestone? nextMilestone,
    }) => 
        Data(
            badges: badges ?? this.badges,
            badgesCount: badgesCount ?? this.badgesCount,
            certificatesCount: certificatesCount ?? this.certificatesCount,
            nextMilestone: nextMilestone ?? this.nextMilestone,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        badges: json["badges"] == null ? [] : List<Badge>.from(json["badges"]!.map((x) => Badge.fromJson(x))),
        badgesCount: json["badges_count"],
        certificatesCount: json["certificates_count"],
        nextMilestone: json["next_milestone"] == null ? null : NextMilestone.fromJson(json["next_milestone"]),
    );

    Map<String, dynamic> toJson() => {
        "badges": badges == null ? [] : List<dynamic>.from(badges!.map((x) => x.toJson())),
        "badges_count": badgesCount,
        "certificates_count": certificatesCount,
        "next_milestone": nextMilestone?.toJson(),
    };
}

class Badge {
    String? title;
    String? icon;
    String? description;
    DateTime? completedAt;

    Badge({
        this.title,
        this.icon,
        this.description,
        this.completedAt,
    });

    Badge copyWith({
        String? title,
        String? icon,
        String? description,
        DateTime? completedAt,
    }) => 
        Badge(
            title: title ?? this.title,
            icon: icon ?? this.icon,
            description: description ?? this.description,
            completedAt: completedAt ?? this.completedAt,
        );

    factory Badge.fromRawJson(String str) => Badge.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Badge.fromJson(Map<String, dynamic> json) => Badge(
        title: json["title"],
        icon: json["icon"],
        description: json["description"],
        completedAt: json["completed_at"] == null ? null : DateTime.parse(json["completed_at"]),
    );

    Map<String, dynamic> toJson() => {
        "title": title,
        "icon": icon,
        "description": description,
        "completed_at": completedAt?.toIso8601String(),
    };
}

class NextMilestone {
    String? title;
    String? description;
    int? currentRuns;
    int? targetRuns;
    int? currentPercentage;
    String? icon;

    NextMilestone({
        this.title,
        this.description,
        this.currentRuns,
        this.targetRuns,
        this.currentPercentage,
        this.icon,
    });

    NextMilestone copyWith({
        String? title,
        String? description,
        int? currentRuns,
        int? targetRuns,
        int? currentPercentage,
        String? icon,
    }) => 
        NextMilestone(
            title: title ?? this.title,
            description: description ?? this.description,
            currentRuns: currentRuns ?? this.currentRuns,
            targetRuns: targetRuns ?? this.targetRuns,
            currentPercentage: currentPercentage ?? this.currentPercentage,
            icon: icon ?? this.icon,
        );

    factory NextMilestone.fromRawJson(String str) => NextMilestone.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory NextMilestone.fromJson(Map<String, dynamic> json) => NextMilestone(
        title: json["title"],
        description: json["description"],
        currentRuns: json["current_runs"],
        targetRuns: json["target_runs"],
        currentPercentage: json["current_percentage"],
        icon: json["icon"],
    );

    Map<String, dynamic> toJson() => {
        "title": title,
        "description": description,
        "current_runs": currentRuns,
        "target_runs": targetRuns,
        "current_percentage": currentPercentage,
        "icon": icon,
    };
}
