import 'dart:convert';

class MyEventModel {
    bool? success;
    int? code;
    String? message;
    Data? data;
    String? timestamp;

    MyEventModel({
        this.success,
        this.code,
        this.message,
        this.data,
        this.timestamp,
    });

    MyEventModel copyWith({
        bool? success,
        int? code,
        String? message,
        Data? data,
        String? timestamp,
    }) => 
        MyEventModel(
            success: success ?? this.success,
            code: code ?? this.code,
            message: message ?? this.message,
            data: data ?? this.data,
            timestamp: timestamp ?? this.timestamp,
        );

    factory MyEventModel.fromRawJson(String str) => MyEventModel.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory MyEventModel.fromJson(Map<String, dynamic> json) => MyEventModel(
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

    Data({
        this.events,
    });

    Data copyWith({
        List<Event>? events,
    }) => 
        Data(
            events: events ?? this.events,
        );

    factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Data.fromJson(Map<String, dynamic> json) {
      final List<Event> eventList = [];
      if (json["events"] is List) {
        for (var x in (json["events"] as List)) {
          if (x is Map<String, dynamic>) {
            eventList.add(Event.fromJson(x));
          } else if (x is Map) {
            eventList.add(Event.fromJson(Map<String, dynamic>.from(x)));
          }
        }
      }
      return Data(events: eventList);
    }

    Map<String, dynamic> toJson() => {
        "events": events == null ? [] : List<dynamic>.from(events!.map((x) => x.toJson())),
    };
}

class Event {
    String? slug;
    String? title;
    String? location;
    String? coverUrl;
    String? ticketPrice;
    String? status;
    DateTime? startDate;
    DateTime? endDate;
    int? totalParticipant;
    int? completeParcentage;

    Event({
        this.slug,
        this.title,
        this.location,
        this.coverUrl,
        this.ticketPrice,
        this.status,
        this.startDate,
        this.endDate,
        this.totalParticipant,
        this.completeParcentage,
    });

    Event copyWith({
        String? slug,
        String? title,
        String? location,
        String? coverUrl,
        String? ticketPrice,
        String? status,
        DateTime? startDate,
        DateTime? endDate,
        int? totalParticipant,
        int? completeParcentage,
    }) => 
        Event(
            slug: slug ?? this.slug,
            title: title ?? this.title,
            location: location ?? this.location,
            coverUrl: coverUrl ?? this.coverUrl,
            ticketPrice: ticketPrice ?? this.ticketPrice,
            status: status ?? this.status,
            startDate: startDate ?? this.startDate,
            endDate: endDate ?? this.endDate,
            totalParticipant: totalParticipant ?? this.totalParticipant,
            completeParcentage: completeParcentage ?? this.completeParcentage,
        );

    factory Event.fromRawJson(String str) => Event.fromJson(json.decode(str));

    String toRawJson() => json.encode(toJson());

    factory Event.fromJson(Map<String, dynamic> json) => Event(
        slug: json["slug"],
        title: json["title"],
        location: json["location"],
        coverUrl: json["cover_url"],
        ticketPrice: json["ticket_price"]?.toString(),
        status: json["status"],
        startDate: json["start_date"] == null
            ? null
            : DateTime.tryParse(json["start_date"].toString()),
        endDate: json["end_date"] == null
            ? null
            : DateTime.tryParse(json["end_date"].toString()),
        totalParticipant: json["total_participant"] == null
            ? null
            : int.tryParse(json["total_participant"].toString()),
        completeParcentage: json["complete_parcentage"] == null
            ? null
            : int.tryParse(json["complete_parcentage"].toString()),
    );

    Map<String, dynamic> toJson() => {
        "slug": slug,
        "title": title,
        "location": location,
        "cover_url": coverUrl,
        "ticket_price": ticketPrice,
        "status": status,
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
        "total_participant": totalParticipant,
        "complete_parcentage": completeParcentage,
    };
}
