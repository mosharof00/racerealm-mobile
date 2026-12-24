import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';

double _money(Object? value) => double.tryParse('${value ?? ''}') ?? 0;

/// The price of one ticket after a promo code, as the server worked it out.
final class PromoQuote {
  const PromoQuote({
    required this.code,
    required this.originalPrice,
    required this.discountAmount,
    required this.finalPrice,
  });

  factory PromoQuote.fromJson(Map<dynamic, dynamic> json) => PromoQuote(
    code: json['code']?.toString() ?? '',
    originalPrice: _money(json['original_price']),
    discountAmount: _money(json['discount_amount']),
    finalPrice: _money(json['final_price']),
  );

  final String code;
  final double originalPrice;
  final double discountAmount;
  final double finalPrice;

  bool get makesFree => finalPrice <= 0;

  /// "−$3.00 · You pay $27.00", or "Free with this code".
  String get summary {
    final off = '−\$${discountAmount.toStringAsFixed(2)}';
    if (makesFree) return '$off · Free with this code';
    return '$off · You pay \$${finalPrice.toStringAsFixed(2)}';
  }
}

final class PromoQuoteApi {
  PromoQuoteApi._();
  static final PromoQuoteApi instance = PromoQuoteApi._();

  /// Checks [code] for the event's ticket. Nothing is used up until the
  /// registration completes. Throws the server's error when it does not apply.
  Future<PromoQuote> check({
    required String code,
    required String eventSlug,
    int? ticketId,
  }) async {
    final response = await postHttp(Endpoints.validatePromoCode(), {
      'code': code.trim(),
      'event_slug': eventSlug,
      'ticket_id': ?ticketId,
    });
    final data = response.data is Map ? response.data['data'] : null;
    return PromoQuote.fromJson(data is Map ? data : const {});
  }
}
