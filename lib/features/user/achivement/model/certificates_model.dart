import 'dart:convert';

class CertificatesModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    CertificatesModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    CertificatesModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        CertificatesModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory CertificatesModel.fromRawJson(String str) => CertificatesModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory CertificatesModel.fromJson(Map<String, dynamic> json) => CertificatesModel(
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
    List<Certificate>? certificates;
    int? total;
    Meta? meta;

    Data({
        this.certificates,
        this.total,
        this.meta,
    });

    Data copyWith({
        List<Certificate>? certificates,
        int? total,
        Meta? meta,
    }) => 
        Data(
            certificates: certificates ?? this.certificates,
            total: total ?? this.total,
            meta: meta ?? this.meta,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        certificates: json["certificates"] == null ? [] : List<Certificate>.from(json["certificates"]!.map((x) => Certificate.fromJson(x))),
        total: json["total"],
        meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
    );

    Map<String, dynamic> toJson() => {
        "certificates": certificates == null ? [] : List<dynamic>.from(certificates!.map((x) => x.toJson())),
        "total": total,
        "meta": meta?.toJson(),
    };
}

class Certificate {
    String? id;
    String? title;
    String? fileUrl;
    DateTime? issuedAt;

    Certificate({
        this.id,
        this.title,
        this.fileUrl,
        this.issuedAt,
    });

    Certificate copyWith({
        String? id,
        String? title,
        String? fileUrl,
        DateTime? issuedAt,
    }) => 
        Certificate(
            id: id ?? this.id,
            title: title ?? this.title,
            fileUrl: fileUrl ?? this.fileUrl,
            issuedAt: issuedAt ?? this.issuedAt,
        );

    factory Certificate.fromRawJson(String str) => Certificate.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
        id: json["id"],
        title: json["title"],
        fileUrl: json["file_url"],
        issuedAt: json["issued_at"] == null ? null : DateTime.parse(json["issued_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "file_url": fileUrl,
        "issued_at": issuedAt?.toIso8601String(),
    };
}

class Meta {
    int? currentPage;
    int? perPage;
    int? lastPage;
    int? total;

    Meta({
        this.currentPage,
        this.perPage,
        this.lastPage,
        this.total,
    });

    Meta copyWith({
        int? currentPage,
        int? perPage,
        int? lastPage,
        int? total,
    }) => 
        Meta(
            currentPage: currentPage ?? this.currentPage,
            perPage: perPage ?? this.perPage,
            lastPage: lastPage ?? this.lastPage,
            total: total ?? this.total,
        );

    factory Meta.fromRawJson(String str) => Meta.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Meta.fromJson(Map<String, dynamic> json) => Meta(
        currentPage: json["current_page"],
        perPage: json["per_page"],
        lastPage: json["last_page"],
        total: json["total"],
    );

    Map<String, dynamic> toJson() => {
        "current_page": currentPage,
        "per_page": perPage,
        "last_page": lastPage,
        "total": total,
    };
}
