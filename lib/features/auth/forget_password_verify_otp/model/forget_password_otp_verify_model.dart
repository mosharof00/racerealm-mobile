import 'dart:convert';

class ForgetPasswordOtpVerifyModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    ForgetPasswordOtpVerifyModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    ForgetPasswordOtpVerifyModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        ForgetPasswordOtpVerifyModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory ForgetPasswordOtpVerifyModel.fromRawJson(String str) => ForgetPasswordOtpVerifyModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory ForgetPasswordOtpVerifyModel.fromJson(Map<String, dynamic> json) => ForgetPasswordOtpVerifyModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null
            ? (json["reset_token"] != null || json["token"] != null
                ? Data(resetToken: (json["reset_token"] ?? json["token"])?.toString())
                : null)
            : (json["data"] is Map<String, dynamic>
                ? Data.fromJson(json["data"])
                : (json["data"] is String
                    ? Data(resetToken: json["data"].toString())
                    : null)),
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
    String? resetToken;

    Data({
        this.resetToken,
    });

    Data copyWith({
        String? resetToken,
    }) => 
        Data(
            resetToken: resetToken ?? this.resetToken,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        resetToken: json["reset_token"]?.toString() ??
            json["token"]?.toString() ??
            json["resetToken"]?.toString(),
    );

    Map<String, dynamic> toJson() => {
        "reset_token": resetToken,
    };
}


class User {
    String? username;
    String? firstName;
    String? email;
    dynamic role;
    String? avatar;

    User({
        this.username,
        this.firstName,
        this.email,
        this.role,
        this.avatar,
    });

    User copyWith({
        String? username,
        String? firstName,
        String? email,
        dynamic role,
        String? avatar,
    }) => 
        User(
            username: username ?? this.username,
            firstName: firstName ?? this.firstName,
            email: email ?? this.email,
            role: role ?? this.role,
            avatar: avatar ?? this.avatar,
        );

    factory User.fromRawJson(String str) => User.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory User.fromJson(Map<String, dynamic> json) => User(
        username: json["username"],
        firstName: json["first_name"],
        email: json["email"],
        role: json["role"],
        avatar: json["avatar"],
    );

    Map<String, dynamic> toJson() => {
        "username": username,
        "first_name": firstName,
        "email": email,
        "role": role,
        "avatar": avatar,
    };
}
