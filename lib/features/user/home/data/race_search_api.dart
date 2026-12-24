import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';

/// One race in the search results.
final class RaceSummary {
  const RaceSummary({
    required this.slug,
    required this.title,
    required this.location,
    required this.coverUrl,
    required this.startsAt,
    required this.type,
    required this.category,
    required this.distanceMeters,
    required this.price,
    required this.isFree,
    required this.participants,
  });

  final String slug;
  final String title;
  final String? location;
  final String? coverUrl;
  final DateTime? startsAt;
  final String type;
  final String? category;
  final double? distanceMeters;
  final double price;
  final bool isFree;
  final int participants;

  factory RaceSummary.fromJson(Map<String, dynamic> json) {
    String? text(Object? value) {
      final s = value?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    return RaceSummary(
      slug: json['slug']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      location: text(json['location']),
      coverUrl: text(json['cover_url']),
      startsAt: DateTime.tryParse('${json['start_date'] ?? ''}')?.toLocal(),
      type: json['type']?.toString() ?? 'physical',
      category: text(json['category']),
      distanceMeters: double.tryParse('${json['distance_meters'] ?? ''}'),
      price: double.tryParse('${json['ticket_price'] ?? ''}') ?? 0,
      isFree: json['is_free'] != false,
      participants: int.tryParse('${json['total_participant'] ?? ''}') ?? 0,
    );
  }

  /// "Virtual" for online races, else "Physical" or "Hybrid".
  String get typeLabel => switch (type) {
    'online' => 'Virtual',
    'hybrid' => 'Hybrid',
    _ => 'Physical',
  };

  /// "Free", "$25" or "$12.50".
  String get priceLabel {
    if (isFree || price <= 0) return 'Free';
    return price == price.roundToDouble()
        ? '\$${price.toInt()}'
        : '\$${price.toStringAsFixed(2)}';
  }

  /// "5 km", "21.1 km", "800 m"; null when the organizer gave none.
  String? get distanceLabel {
    final meters = distanceMeters;
    if (meters == null || meters <= 0) return null;
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    return km == km.roundToDouble()
        ? '${km.toInt()} km'
        : '${km.toStringAsFixed(1)} km';
  }
}

/// One page of search results.
final class RacePage {
  const RacePage(this.races, {required this.hasMore, required this.total});

  final List<RaceSummary> races;
  final bool hasMore;
  final int total;
}

final class RaceSearchApi {
  RaceSearchApi._();
  static final RaceSearchApi instance = RaceSearchApi._();

  /// Public, published races that have not ended, soonest first.
  Future<RacePage> search({
    String query = '',
    String? type,
    String? category,
    int page = 1,
  }) async {
    final response = await getHttp(
      Endpoints.discoverEvents(
        query: query,
        type: type,
        category: category,
        page: page,
      ),
    );
    final data = (response.data as Map)['data'] as Map;
    final rows = data['events'] as List? ?? const [];
    final pagination = data['pagination'] as Map? ?? const {};
    final current = int.tryParse('${pagination['current_page'] ?? 1}') ?? 1;
    final last = int.tryParse('${pagination['last_page'] ?? 1}') ?? 1;
    return RacePage(
      [
        for (final row in rows.whereType<Map>())
          RaceSummary.fromJson(Map<String, dynamic>.from(row)),
      ],
      hasMore: current < last,
      total: int.tryParse('${pagination['total'] ?? 0}') ?? 0,
    );
  }

  /// Leaves an event the runner joined (the server refuses paid entries).
  Future<void> leave(String slug) => postHttp(Endpoints.leaveEvent(slug));
}
