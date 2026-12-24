import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';

/// One of the organizer's own events a promo code can be attached to.
final class PromoEventOption {
  const PromoEventOption({required this.slug, required this.title});

  final String slug;
  final String title;
}

/// Events a new code can still be used on: the organizer's events that have
/// not ended yet, soonest first. Ended events are left out.
List<PromoEventOption> openPromoEvents(List<Object?> events, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final open = <(DateTime?, PromoEventOption)>[];
  for (final item in events) {
    if (item is! Map) continue;
    final slug = item['slug']?.toString() ?? '';
    final title = item['title']?.toString().trim() ?? '';
    if (slug.isEmpty) continue;
    final end = DateTime.tryParse('${item['end_date'] ?? ''}')?.toLocal();
    if (end != null && DateTime(end.year, end.month, end.day).isBefore(today)) {
      continue;
    }
    final start = DateTime.tryParse('${item['start_date'] ?? ''}')?.toLocal();
    open.add((
      start,
      PromoEventOption(slug: slug, title: title.isEmpty ? slug : title),
    ));
  }
  open.sort((a, b) {
    if (a.$1 == null) return b.$1 == null ? 0 : 1;
    if (b.$1 == null) return -1;
    return a.$1!.compareTo(b.$1!);
  });
  return [for (final entry in open) entry.$2];
}

/// What is wrong with the create form, or null when it can be sent.
String? promoFormProblem({
  required String name,
  required String code,
  required bool isPercentage,
  required String discount,
  required String limit,
  required DateTime? start,
  required DateTime? end,
  required bool appliesToAll,
  required int selectedEvents,
}) {
  if (name.trim().isEmpty) return 'Enter a name for the promo code';
  final trimmedCode = code.trim();
  if (trimmedCode.isEmpty) return 'Enter the promo code';
  if (!RegExp(r'^[A-Za-z0-9_-]{3,50}$').hasMatch(trimmedCode)) {
    return 'Use 3–50 letters or numbers for the code, without spaces';
  }
  final value = num.tryParse(discount.trim()) ?? 0;
  if (value <= 0) return 'The discount must be more than 0';
  if (isPercentage && value > 100) {
    return 'A percentage discount cannot be more than 100%';
  }
  final uses = int.tryParse(limit.trim()) ?? 0;
  if (uses <= 0) return 'The usage limit must be at least 1';
  if (start != null && end != null && end.isBefore(start)) {
    return 'The end date cannot be before the start date';
  }
  if (!appliesToAll && selectedEvents == 0) return 'Choose at least one event';
  return null;
}

/// The server's first validation message, or [fallback].
String promoErrorMessage(Object error, String fallback) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return '${first.first}';
        if (first is String && first.isNotEmpty) return first;
      }
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
  }
  return fallback;
}

final class PromoCodeApi {
  PromoCodeApi._();
  static final PromoCodeApi instance = PromoCodeApi._();

  /// The organizer's own events that have not ended yet.
  Future<List<PromoEventOption>> openEvents() async {
    const perPage = 50;
    final all = <Object?>[];
    for (var page = 1; page <= 10; page++) {
      final response = await getHttp(
        Endpoints.eventList(page: page, perPage: perPage),
      );
      final data = response.data is Map ? response.data['data'] : null;
      final events = data is Map ? data['events'] : null;
      if (events is! List) break;
      all.addAll(events);
      if (events.length < perPage) break;
    }
    return openPromoEvents(all, DateTime.now());
  }

  /// Switches a code on or off. Participants cannot use an inactive code.
  Future<void> setActive(String slug, bool active) async {
    await putHttp(Endpoints.showPromoCodeDetails(slug), {
      'status': active ? 'active' : 'inactive',
    });
  }
}
