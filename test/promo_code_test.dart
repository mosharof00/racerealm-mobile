import 'package:aarongonzales01/features/organizer/promocodes/data/promo_code_api.dart';
import 'package:aarongonzales01/features/user/home/data/promo_quote_api.dart';
import 'package:aarongonzales01/features/user/home/widgets/join_event_sheets.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

String? problem({
  String name = 'Early bird',
  String code = 'EARLY10',
  bool isPercentage = true,
  String discount = '10',
  String limit = '50',
  DateTime? start,
  DateTime? end,
  bool appliesToAll = false,
  int selectedEvents = 1,
}) => promoFormProblem(
  name: name,
  code: code,
  isPercentage: isPercentage,
  discount: discount,
  limit: limit,
  start: start,
  end: end,
  appliesToAll: appliesToAll,
  selectedEvents: selectedEvents,
);

void main() {
  group('openPromoEvents', () {
    test('keeps events that have not ended, soonest first', () {
      final now = DateTime(2026, 12, 24, 15);
      final events = openPromoEvents([
        {
          'slug': 'later',
          'title': 'Later 10K',
          'start_date': '2027-02-01',
          'end_date': '2027-02-01',
        },
        {
          'slug': 'ended',
          'title': 'Ended 5K',
          'start_date': '2026-11-01',
          'end_date': '2026-11-01',
        },
        {
          'slug': 'today',
          'title': 'Today 5K',
          'start_date': '2026-12-24',
          'end_date': '2026-12-24',
        },
        {'slug': 'no-dates', 'title': ''},
        {'title': 'No slug'},
      ], now);

      expect(events.map((e) => e.slug), ['today', 'later', 'no-dates']);
      expect(events.last.title, 'no-dates');
    });
  });

  group('promoFormProblem', () {
    test('accepts a complete form', () {
      expect(problem(), isNull);
      expect(problem(appliesToAll: true, selectedEvents: 0), isNull);
      expect(problem(isPercentage: false, discount: '150'), isNull);
    });

    test('explains what is missing or wrong', () {
      expect(problem(name: ' '), 'Enter a name for the promo code');
      expect(problem(code: ''), 'Enter the promo code');
      expect(problem(code: 'two words'), contains('without spaces'));
      expect(problem(discount: '0'), 'The discount must be more than 0');
      expect(problem(discount: '101'), contains('more than 100%'));
      expect(problem(limit: ''), 'The usage limit must be at least 1');
      expect(
        problem(start: DateTime(2027, 1, 5), end: DateTime(2027, 1, 1)),
        'The end date cannot be before the start date',
      );
      expect(problem(selectedEvents: 0), 'Choose at least one event');
    });
  });

  test('promoErrorMessage prefers the first field error', () {
    DioException failure(Object data) => DioException(
      requestOptions: RequestOptions(),
      response: Response(
        requestOptions: RequestOptions(),
        statusCode: 422,
        data: data,
      ),
    );

    expect(
      promoErrorMessage(
        failure({
          'message': 'The given data was invalid.',
          'errors': {
            'event_slugs': ['You can only choose your own events.'],
          },
        }),
        'fallback',
      ),
      'You can only choose your own events.',
    );
    expect(
      promoErrorMessage(failure({'message': 'Invalid promo code.'}), 'x'),
      'Invalid promo code.',
    );
    expect(promoErrorMessage(Exception('offline'), 'fallback'), 'fallback');
  });

  test('PromoQuote reads the server price and describes it', () {
    final quote = PromoQuote.fromJson({
      'code': 'LOCAL10',
      'original_price': '30.00',
      'discount_amount': '3.00',
      'final_price': '27.00',
    });
    expect(quote.summary, '−\$3.00 · You pay \$27.00');
    expect(quote.makesFree, isFalse);

    final free = PromoQuote.fromJson({
      'code': 'RUNFREE',
      'discount_amount': '30.00',
      'final_price': '0.00',
    });
    expect(free.makesFree, isTrue);
    expect(free.summary, '−\$30.00 · Free with this code');
  });

  testWidgets('the promo sheet checks a code and returns it', (tester) async {
    PromoChoice? result;
    var closed = false;
    final checked = <String>[];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showPromoCodeSheet(
                    context,
                    ticketName: 'Half marathon entry',
                    priceLabel: '\$30.00',
                    check: (code) async {
                      checked.add(code);
                      if (code != 'LOCAL10') throw 'Invalid promo code.';
                      return const PromoQuote(
                        code: 'LOCAL10',
                        originalPrice: 30,
                        discountAmount: 3,
                        finalPrice: 27,
                      );
                    },
                  );
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Continue without a code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('promo-code-field')), 'NOPE');
    await tester.tap(find.byKey(const Key('promo-apply')));
    await tester.pumpAndSettle();
    expect(find.text('Invalid promo code.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('promo-code-field')),
      'LOCAL10',
    );
    await tester.tap(find.byKey(const Key('promo-apply')));
    await tester.pumpAndSettle();
    expect(find.text('LOCAL10: −\$3.00 · You pay \$27.00'), findsOneWidget);

    await tester.tap(find.text('Continue with LOCAL10'));
    await tester.pumpAndSettle();

    expect(closed, isTrue);
    expect(result?.quote?.code, 'LOCAL10');
    expect(checked, ['NOPE', 'LOCAL10']);
  });
}
