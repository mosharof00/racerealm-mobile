import 'dart:convert';

class GetUserInfoModel {
  bool? success;
  int? code;
  String? message;
  Data? data;
  String? timestamp;
  String? createdAt;

  GetUserInfoModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.timestamp,
    this.createdAt,
  });

  GetUserInfoModel copyWith({
    bool? success,
    int? code,
    String? message,
    Data? data,
    String? timestamp,
    String? createdAt,
  }) => GetUserInfoModel(
    success: success ?? this.success,
    code: code ?? this.code,
    message: message ?? this.message,
    data: data ?? this.data,
    timestamp: timestamp ?? this.timestamp,
    createdAt: createdAt ?? this.createdAt,
  );

  factory GetUserInfoModel.fromRawJson(String str) =>
      GetUserInfoModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GetUserInfoModel.fromJson(Map<String, dynamic> json) =>
      GetUserInfoModel(
        success: json["success"],
        code: json["code"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        timestamp: json["timestamp"],
        createdAt: json["created_at"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "code": code,
    "message": message,
    "data": data?.toJson(),
    "timestamp": timestamp,
    "created_at": createdAt,
  };
}

class Data {
  User? user;
  String? createdAt;

  Data({this.user, this.createdAt});

  Data copyWith({User? user, String? createdAt}) =>
      Data(user: user ?? this.user, createdAt: createdAt ?? this.createdAt);

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) =>
      Data(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        createdAt: json["created_at"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
    "user": user?.toJson(),
    "created_at": createdAt,
  };
}

class User {
  String? username;
  String? firstName;
  String? email;
  String? phone;
  String? role;
  String? avatar;
  String? location;
  String? gender;
  DateTime? dateOfBirth;
  String? organizationName;
  String? createdAt;

  User({
    this.username,
    this.firstName,
    this.email,
    this.phone,
    this.role,
    this.avatar,
    this.location,
    this.gender,
    this.dateOfBirth,
    this.organizationName,
    this.createdAt,
  });

  User copyWith({
    String? username,
    String? firstName,
    String? email,
    String? phone,
    String? role,
    String? avatar,
    String? location,
    String? gender,
    DateTime? dateOfBirth,
    String? organizationName,
    String? createdAt,
  }) => User(
    username: username ?? this.username,
    firstName: firstName ?? this.firstName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    role: role ?? this.role,
    avatar: avatar ?? this.avatar,
    location: location ?? this.location,
    gender: gender ?? this.gender,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    organizationName: organizationName ?? this.organizationName,
    createdAt: createdAt ?? this.createdAt,
  );

  factory User.fromRawJson(String str) => User.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory User.fromJson(Map<String, dynamic> json) => User(
    username: json["username"],
    firstName: json["first_name"],
    email: json["email"],
    phone: json["phone"] as String? ?? json["phone_number"] as String?,
    role: json["role"],
    avatar: json["avatar"],
    location: json["location"],
    gender: json["gender"],
    dateOfBirth: json["date_of_birth"] == null
        ? null
        : DateTime.parse(json["date_of_birth"]),
    organizationName:
        json["organization_name"] as String? ?? json["organization"] as String?,
    createdAt: json["created_at"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "username": username,
    "first_name": firstName,
    "email": email,
    "phone": phone,
    "role": role,
    "avatar": avatar,
    "location": location,
    "gender": gender,
    "date_of_birth": dateOfBirth == null
        ? null
        : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
    "organization_name": organizationName,
    "created_at": createdAt,
  };
}
