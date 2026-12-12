import 'dart:convert';

class SliderEventDetailModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    SliderEventDetailModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    SliderEventDetailModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        SliderEventDetailModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory SliderEventDetailModel.fromRawJson(String str) => SliderEventDetailModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory SliderEventDetailModel.fromJson(Map<String, dynamic> json) => SliderEventDetailModel(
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
    String? slug;
    String? title;
    String? description;
    String? type;
    Category? category;
    String? distanceMeters;
    DateTime? startDate;
    DateTime? endDate;
    String? locationName;
    String? latitude;
    String? longitude;
    String? coverUrl;
    List<RequiredAttendeeInfo>? requiredAttendeeInfo;
    Organization? organization;
    List<Ticket>? tickets;
    int? totalParticipant;
    int? completeParcentage;
    List<Section>? sections;
    bool? isJoined;
    List<JoinedUser>? joinedUsers;

    Data({
        this.slug,
        this.title,
        this.description,
        this.type,
        this.category,
        this.distanceMeters,
        this.startDate,
        this.endDate,
        this.locationName,
        this.latitude,
        this.longitude,
        this.coverUrl,
        this.requiredAttendeeInfo,
        this.organization,
        this.tickets,
        this.totalParticipant,
        this.completeParcentage,
        this.sections,
        this.isJoined,
        this.joinedUsers,
    });

    Data copyWith({
        String? slug,
        String? title,
        String? description,
        String? type,
        Category? category,
        String? distanceMeters,
        DateTime? startDate,
        DateTime? endDate,
        String? locationName,
        String? latitude,
        String? longitude,
        String? coverUrl,
        List<RequiredAttendeeInfo>? requiredAttendeeInfo,
        Organization? organization,
        List<Ticket>? tickets,
        int? totalParticipant,
        int? completeParcentage,
        List<Section>? sections,
        bool? isJoined,
        List<JoinedUser>? joinedUsers,
    }) => 
        Data(
            slug: slug ?? this.slug,
            title: title ?? this.title,
            description: description ?? this.description,
            type: type ?? this.type,
            category: category ?? this.category,
            distanceMeters: distanceMeters ?? this.distanceMeters,
            startDate: startDate ?? this.startDate,
            endDate: endDate ?? this.endDate,
            locationName: locationName ?? this.locationName,
            latitude: latitude ?? this.latitude,
            longitude: longitude ?? this.longitude,
            coverUrl: coverUrl ?? this.coverUrl,
            requiredAttendeeInfo: requiredAttendeeInfo ?? this.requiredAttendeeInfo,
            organization: organization ?? this.organization,
            tickets: tickets ?? this.tickets,
            totalParticipant: totalParticipant ?? this.totalParticipant,
            completeParcentage: completeParcentage ?? this.completeParcentage,
            sections: sections ?? this.sections,
            isJoined: isJoined ?? this.isJoined,
            joinedUsers: joinedUsers ?? this.joinedUsers,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        slug: json["slug"],
        title: json["title"],
        description: json["description"],
        type: json["type"],
        category: json["category"] == null ? null : Category.fromJson(json["category"]),
        distanceMeters: json["distance_meters"],
        startDate: json["start_date"] == null ? null : DateTime.parse(json["start_date"]),
        endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
        locationName: json["location_name"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        coverUrl: json["cover_url"],
        requiredAttendeeInfo: json["required_attendee_info"] == null ? [] : List<RequiredAttendeeInfo>.from(json["required_attendee_info"]!.map((x) => RequiredAttendeeInfo.fromJson(x))),
        organization: json["organization"] == null ? null : Organization.fromJson(json["organization"]),
        tickets: json["tickets"] == null ? [] : List<Ticket>.from(json["tickets"]!.map((x) => Ticket.fromJson(x))),
        totalParticipant: json["total_participant"],
        completeParcentage: json["complete_parcentage"],
        sections: json["sections"] == null ? [] : List<Section>.from(json["sections"]!.map((x) => Section.fromJson(x))),
        isJoined: json["is_joined"],
        joinedUsers: json["joined_users"] == null ? [] : List<JoinedUser>.from(json["joined_users"]!.map((x) => JoinedUser.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "slug": slug,
        "title": title,
        "description": description,
        "type": type,
        "category": category?.toJson(),
        "distance_meters": distanceMeters,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
        "location_name": locationName,
        "latitude": latitude,
        "longitude": longitude,
        "cover_url": coverUrl,
        "required_attendee_info": requiredAttendeeInfo == null ? [] : List<dynamic>.from(requiredAttendeeInfo!.map((x) => x.toJson())),
        "organization": organization?.toJson(),
        "tickets": tickets == null ? [] : List<dynamic>.from(tickets!.map((x) => x.toJson())),
        "total_participant": totalParticipant,
        "complete_parcentage": completeParcentage,
        "sections": sections == null ? [] : List<dynamic>.from(sections!.map((x) => x.toJson())),
        "is_joined": isJoined,
        "joined_users": joinedUsers == null ? [] : List<dynamic>.from(joinedUsers!.map((x) => x.toJson())),
    };
}

class Category {
    String? slug;
    String? name;

    Category({
        this.slug,
        this.name,
    });

    Category copyWith({
        String? slug,
        String? name,
    }) => 
        Category(
            slug: slug ?? this.slug,
            name: name ?? this.name,
        );

    factory Category.fromRawJson(String str) => Category.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Category.fromJson(Map<String, dynamic> json) => Category(
        slug: json["slug"],
        name: json["name"],
    );

    Map<String, dynamic> toJson() => {
        "slug": slug,
        "name": name,
    };
}

class JoinedUser {
    String? username;
    String? firstName;
    String? avatarUrl;

    JoinedUser({
        this.username,
        this.firstName,
        this.avatarUrl,
    });

    JoinedUser copyWith({
        String? username,
        String? firstName,
        String? avatarUrl,
    }) => 
        JoinedUser(
            username: username ?? this.username,
            firstName: firstName ?? this.firstName,
            avatarUrl: avatarUrl ?? this.avatarUrl,
        );

    factory JoinedUser.fromRawJson(String str) => JoinedUser.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory JoinedUser.fromJson(Map<String, dynamic> json) => JoinedUser(
        username: json["username"],
        firstName: json["first_name"],
        avatarUrl: json["avatar_url"],
    );

    Map<String, dynamic> toJson() => {
        "username": username,
        "first_name": firstName,
        "avatar_url": avatarUrl,
    };
}

class Organization {
    String? slug;
    String? name;
    String? email;

    Organization({
        this.slug,
        this.name,
        this.email,
    });

    Organization copyWith({
        String? slug,
        String? name,
        String? email,
    }) => 
        Organization(
            slug: slug ?? this.slug,
            name: name ?? this.name,
            email: email ?? this.email,
        );

    factory Organization.fromRawJson(String str) => Organization.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Organization.fromJson(Map<String, dynamic> json) => Organization(
        slug: json["slug"],
        name: json["name"],
        email: json["email"],
    );

    Map<String, dynamic> toJson() => {
        "slug": slug,
        "name": name,
        "email": email,
    };
}

class RequiredAttendeeInfo {
    String? key;
    String? type;
    String? label;
    List<String>? options;

    RequiredAttendeeInfo({
        this.key,
        this.type,
        this.label,
        this.options,
    });

    RequiredAttendeeInfo copyWith({
        String? key,
        String? type,
        String? label,
        List<String>? options,
    }) => 
        RequiredAttendeeInfo(
            key: key ?? this.key,
            type: type ?? this.type,
            label: label ?? this.label,
            options: options ?? this.options,
        );

    factory RequiredAttendeeInfo.fromRawJson(String str) => RequiredAttendeeInfo.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory RequiredAttendeeInfo.fromJson(Map<String, dynamic> json) => RequiredAttendeeInfo(
        key: json["key"],
        type: json["type"],
        label: json["label"],
        options: json["options"] == null ? [] : List<String>.from(json["options"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "key": key,
        "type": type,
        "label": label,
        "options": options == null ? [] : List<dynamic>.from(options!.map((x) => x)),
    };
}

class Section {
    String? title;
    dynamic imageUrl;
    String? description;

    Section({
        this.title,
        this.imageUrl,
        this.description,
    });

    Section copyWith({
        String? title,
        dynamic imageUrl,
        String? description,
    }) => 
        Section(
            title: title ?? this.title,
            imageUrl: imageUrl ?? this.imageUrl,
            description: description ?? this.description,
        );

    factory Section.fromRawJson(String str) => Section.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Section.fromJson(Map<String, dynamic> json) => Section(
        title: json["title"],
        imageUrl: json["image_url"],
        description: json["description"],
    );

    Map<String, dynamic> toJson() => {
        "title": title,
        "image_url": imageUrl,
        "description": description,
    };
}

class Ticket {
    int? id;
    String? name;
    String? price;
    int? quantity;
    bool? isFree;
    bool? isAccessOpen;
    bool? accessCodeEnabled;
    String? accessCode;
    int? minPerUser;
    int? maxPerUser;
    int? soldCount;

    Ticket({
        this.id,
        this.name,
        this.price,
        this.quantity,
        this.isFree,
        this.isAccessOpen,
        this.accessCodeEnabled,
        this.accessCode,
        this.minPerUser,
        this.maxPerUser,
        this.soldCount,
    });

    Ticket copyWith({
        int? id,
        String? name,
        String? price,
        int? quantity,
        bool? isFree,
        bool? isAccessOpen,
        bool? accessCodeEnabled,
        String? accessCode,
        int? minPerUser,
        int? maxPerUser,
        int? soldCount,
    }) => 
        Ticket(
            id: id ?? this.id,
            name: name ?? this.name,
            price: price ?? this.price,
            quantity: quantity ?? this.quantity,
            isFree: isFree ?? this.isFree,
            isAccessOpen: isAccessOpen ?? this.isAccessOpen,
            accessCodeEnabled: accessCodeEnabled ?? this.accessCodeEnabled,
            accessCode: accessCode ?? this.accessCode,
            minPerUser: minPerUser ?? this.minPerUser,
            maxPerUser: maxPerUser ?? this.maxPerUser,
            soldCount: soldCount ?? this.soldCount,
        );

    factory Ticket.fromRawJson(String str) => Ticket.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        id: json["id"],
        name: json["name"],
        price: json["price"],
        quantity: json["quantity"],
        isFree: json["is_free"],
        isAccessOpen: json["is_access_open"],
        accessCodeEnabled: json["access_code_enabled"],
        accessCode: json["access_code"],
        minPerUser: json["min_per_user"],
        maxPerUser: json["max_per_user"],
        soldCount: json["sold_count"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "price": price,
        "quantity": quantity,
        "is_free": isFree,
        "is_access_open": isAccessOpen,
        "access_code_enabled": accessCodeEnabled,
        "access_code": accessCode,
        "min_per_user": minPerUser,
        "max_per_user": maxPerUser,
        "sold_count": soldCount,
    };
}
