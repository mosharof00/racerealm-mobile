import 'dart:convert';

class ActivitySummaryModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    ActivitySummaryModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    ActivitySummaryModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        ActivitySummaryModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory ActivitySummaryModel.fromRawJson(String str) => ActivitySummaryModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ActivitySummaryModel.fromJson(Map<String, dynamic> json) => ActivitySummaryModel(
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
    Daily? daily;
    Daily? weekly;
    Daily? monthly;

    Data({
        this.daily,
        this.weekly,
        this.monthly,
    });

    Data copyWith({
        Daily? daily,
        Daily? weekly,
        Daily? monthly,
    }) => 
        Data(
            daily: daily ?? this.daily,
            weekly: weekly ?? this.weekly,
            monthly: monthly ?? this.monthly,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        daily: json["daily"] == null ? null : Daily.fromJson(json["daily"]),
        weekly: json["weekly"] == null ? null : Daily.fromJson(json["weekly"]),
        monthly: json["monthly"] == null ? null : Daily.fromJson(json["monthly"]),
    );

    Map<String, dynamic> toJson() => {
        "daily": daily?.toJson(),
        "weekly": weekly?.toJson(),
        "monthly": monthly?.toJson(),
    };
}

class Daily {
    String? key;
    String? title;
    int? percentage;
    String? currentDistanceKm;
    String? targetDistanceKm;
    String? durationFormatted;
    int? calories;
    int? steps;
    int? activitiesCount;
    Period? period;

    Daily({
        this.key,
        this.title,
        this.percentage,
        this.currentDistanceKm,
        this.targetDistanceKm,
        this.durationFormatted,
        this.calories,
        this.steps,
        this.activitiesCount,
        this.period,
    });

    Daily copyWith({
        String? key,
        String? title,
        int? percentage,
        String? currentDistanceKm,
        String? targetDistanceKm,
        String? durationFormatted,
        int? calories,
        int? steps,
        int? activitiesCount,
        Period? period,
    }) => 
        Daily(
            key: key ?? this.key,
            title: title ?? this.title,
            percentage: percentage ?? this.percentage,
            currentDistanceKm: currentDistanceKm ?? this.currentDistanceKm,
            targetDistanceKm: targetDistanceKm ?? this.targetDistanceKm,
            durationFormatted: durationFormatted ?? this.durationFormatted,
            calories: calories ?? this.calories,
            steps: steps ?? this.steps,
            activitiesCount: activitiesCount ?? this.activitiesCount,
            period: period ?? this.period,
        );

    factory Daily.fromRawJson(String str) => Daily.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Daily.fromJson(Map<String, dynamic> json) => Daily(
        key: json["key"],
        title: json["title"],
        percentage: json["percentage"],
        currentDistanceKm: json["current_distance_km"],
        targetDistanceKm: json["target_distance_km"],
        durationFormatted: json["duration_formatted"],
        calories: json["calories"],
        steps: json["steps"],
        activitiesCount: json["activities_count"],
        period: json["period"] == null ? null : Period.fromJson(json["period"]),
    );

    Map<String, dynamic> toJson() => {
        "key": key,
        "title": title,
        "percentage": percentage,
        "current_distance_km": currentDistanceKm,
        "target_distance_km": targetDistanceKm,
        "duration_formatted": durationFormatted,
        "calories": calories,
        "steps": steps,
        "activities_count": activitiesCount,
        "period": period?.toJson(),
    };
}

class Period {
    DateTime? start;
    DateTime? end;

    Period({
        this.start,
        this.end,
    });

    Period copyWith({
        DateTime? start,
        DateTime? end,
    }) => 
        Period(
            start: start ?? this.start,
            end: end ?? this.end,
        );

    factory Period.fromRawJson(String str) => Period.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Period.fromJson(Map<String, dynamic> json) => Period(
        start: json["start"] == null ? null : DateTime.parse(json["start"]),
        end: json["end"] == null ? null : DateTime.parse(json["end"]),
    );

    Map<String, dynamic> toJson() => {
        "start": start == null ? null : "${start!.year.toString().padLeft(4, '0')}-${start!.month.toString().padLeft(2, '0')}-${start!.day.toString().padLeft(2, '0')}",
        "end": end == null ? null : "${end!.year.toString().padLeft(4, '0')}-${end!.month.toString().padLeft(2, '0')}-${end!.day.toString().padLeft(2, '0')}",
    };
}
