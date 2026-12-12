import 'dart:convert';

class PersonalInformationModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    PersonalInformationModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    PersonalInformationModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        PersonalInformationModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory PersonalInformationModel.fromRawJson(String str) => PersonalInformationModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory PersonalInformationModel.fromJson(Map<String, dynamic> json) => PersonalInformationModel(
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
    User? user;

    Data({
        this.user,
    });

    Data copyWith({
        User? user,
    }) => 
        Data(
            user: user ?? this.user,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
    );

    Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
    };
}

class User {
    String? username;
    String? firstName;
    String? email;
    String? role;
    dynamic organizationName;
    String? avatar;
    String? phoneNumber;
    String? location;
    String? gender;
    DateTime? dateOfBirth;
    int? dailyStepGoal;
    dynamic targetWeight;
    bool? emailNotification;
    bool? pushNotification;
    DateTime? createdAt;

    User({
        this.username,
        this.firstName,
        this.email,
        this.role,
        this.organizationName,
        this.avatar,
        this.phoneNumber,
        this.location,
        this.gender,
        this.dateOfBirth,
        this.dailyStepGoal,
        this.targetWeight,
        this.emailNotification,
        this.pushNotification,
        this.createdAt,
    });

    User copyWith({
        String? username,
        String? firstName,
        String? email,
        String? role,
        dynamic organizationName,
        String? avatar,
        String? phoneNumber,
        String? location,
        String? gender,
        DateTime? dateOfBirth,
        int? dailyStepGoal,
        dynamic targetWeight,
        bool? emailNotification,
        bool? pushNotification,
        DateTime? createdAt,
    }) => 
        User(
            username: username ?? this.username,
            firstName: firstName ?? this.firstName,
            email: email ?? this.email,
            role: role ?? this.role,
            organizationName: organizationName ?? this.organizationName,
            avatar: avatar ?? this.avatar,
            phoneNumber: phoneNumber ?? this.phoneNumber,
            location: location ?? this.location,
            gender: gender ?? this.gender,
            dateOfBirth: dateOfBirth ?? this.dateOfBirth,
            dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
            targetWeight: targetWeight ?? this.targetWeight,
            emailNotification: emailNotification ?? this.emailNotification,
            pushNotification: pushNotification ?? this.pushNotification,
            createdAt: createdAt ?? this.createdAt,
        );

    String? get phone => phoneNumber;

    factory User.fromRawJson(String str) => User.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory User.fromJson(Map<String, dynamic> json) => User(
        username: json["username"],
        firstName: json["first_name"],
        email: json["email"],
        role: json["role"],
        organizationName: json["organization_name"],
        avatar: json["avatar"],
        phoneNumber: json["phone_number"] ?? json["phone"],
        location: json["location"],
        gender: json["gender"],
        dateOfBirth: json["date_of_birth"] == null ? null : DateTime.parse(json["date_of_birth"]),
        dailyStepGoal: json["daily_step_goal"],
        targetWeight: json["target_weight"],
        emailNotification: json["email_notification"],
        pushNotification: json["push_notification"],
        createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    );

    Map<String, dynamic> toJson() => {
        "username": username,
        "first_name": firstName,
        "email": email,
        "role": role,
        "organization_name": organizationName,
        "avatar": avatar,
        "phone_number": phoneNumber,
        "location": location,
        "gender": gender,
        "date_of_birth": dateOfBirth == null ? null : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "daily_step_goal": dailyStepGoal,
        "target_weight": targetWeight,
        "email_notification": emailNotification,
        "push_notification": pushNotification,
        "created_at": createdAt?.toIso8601String(),
    };
}
