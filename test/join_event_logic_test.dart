import 'package:aarongonzales01/features/user/home/join_event_logic.dart';
import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

RequiredAttendeeInfo field(String key, String type, {List<String>? options}) =>
    RequiredAttendeeInfo(key: key, type: type, label: key, options: options);

final presetFields = [
  field('first_name', 'text'),
  field('last_name', 'text'),
  field('email', 'email'),
  field('phone_number', 'phone'),
  field('gender', 'select', options: ['Male', 'Female']),
  field('age', 'number'),
  field('date_of_birth', 'date'),
];

void main() {
  group('prefillAttendeeData', () {
    test('uses only real profile values and never invents missing ones', () {
      final values = prefillAttendeeData(
        presetFields,
        const AttendeeProfile(fullName: 'Maria', email: 'maria@example.com'),
      );

      expect(values, {'first_name': 'Maria', 'email': 'maria@example.com'});
      expect(missingAttendeeFields(presetFields, values).map((f) => f.key), [
        'last_name',
        'phone_number',
        'gender',
        'age',
        'date_of_birth',
      ]);
    });

    test('fills every preset question from a complete profile', () {
      final values = prefillAttendeeData(
        presetFields,
        AttendeeProfile(
          fullName: 'Ana Maria Lopez',
          email: 'ana@example.com',
          phoneNumber: '+1 868 555 0100',
          gender: 'female',
          dateOfBirth: DateTime(1990, 6, 15),
        ),
        today: DateTime(2026, 6, 14),
      );

      expect(values['first_name'], 'Ana');
      expect(values['last_name'], 'Maria Lopez');
      expect(values['gender'], 'Female');
      expect(values['date_of_birth'], '1990-06-15');
      expect(values['age'], '35'); // Birthday is tomorrow.
      expect(missingAttendeeFields(presetFields, values), isEmpty);
    });

    test(
      'custom organizer questions are always asked, not answered with their label',
      () {
        final custom = [field('custom_question_1', 'text')];

        final values = prefillAttendeeData(
          custom,
          const AttendeeProfile(fullName: 'Maria Lopez'),
        );

        expect(values, isEmpty);
        expect(missingAttendeeFields(custom, values), hasLength(1));
      },
    );

    test('a profile gender outside the organizer options must be chosen', () {
      final values = prefillAttendeeData([
        field('gender', 'select', options: ['Male', 'Female']),
      ], const AttendeeProfile(gender: 'Other'));

      expect(values, isEmpty);
    });
  });

  group('validateAttendeeValue', () {
    test('rejects empty and malformed answers', () {
      expect(validateAttendeeValue(field('email', 'email'), ''), isNotNull);
      expect(validateAttendeeValue(field('email', 'email'), 'nope'), isNotNull);
      expect(validateAttendeeValue(field('age', 'number'), '0'), isNotNull);
      expect(
        validateAttendeeValue(field('phone_number', 'phone'), 'abc'),
        isNotNull,
      );
      expect(
        validateAttendeeValue(
          field('gender', 'select', options: ['Male']),
          'X',
        ),
        isNotNull,
      );
    });

    test('accepts valid answers', () {
      expect(validateAttendeeValue(field('email', 'email'), 'a@b.co'), isNull);
      expect(validateAttendeeValue(field('age', 'number'), '34'), isNull);
      expect(
        validateAttendeeValue(
          field('phone_number', 'phone'),
          '+1 (868) 555-0100',
        ),
        isNull,
      );
      expect(
        validateAttendeeValue(
          field('gender', 'select', options: ['Male']),
          'male',
        ),
        isNull,
      );
    });
  });

  group('tickets', () {
    test('sold-out tickets are not offered', () {
      final tickets = [
        Ticket(id: 1, name: 'Early', quantity: 10, soldCount: 10),
        Ticket(id: 2, name: 'Standard', quantity: 10, soldCount: 3),
        Ticket(id: 3, name: 'Unlimited'),
      ];

      expect(availableTickets(tickets).map((t) => t.id), [2, 3]);
    });

    test('price labels', () {
      expect(ticketPriceLabel(Ticket(price: '25.00')), '\$25.00');
      expect(ticketPriceLabel(Ticket(price: '0.00')), 'Free');
      expect(ticketPriceLabel(Ticket(price: '25.00', isFree: true)), 'Free');
    });
  });

  group('JoinOutcome', () {
    test('a paid join exposes the real payment from the server', () {
      final outcome = JoinOutcome.fromResponse({
        'data': {
          'payment_required': true,
          'is_joined': false,
          'client_secret': 'pi_abc_secret_xyz',
          'payment_intent_id': 'pi_abc',
          'publishable_key': 'pk_test_1',
        },
      });

      expect(outcome.canPay, isTrue);
      expect(outcome.paymentIntentId, 'pi_abc');
    });

    test('a paid join without a server payment cannot be paid', () {
      final outcome = JoinOutcome.fromResponse({
        'data': {'payment_required': true, 'client_secret': null},
      });

      expect(outcome.paymentRequired, isTrue);
      expect(outcome.canPay, isFalse);
    });

    test('a free join needs no payment', () {
      final outcome = JoinOutcome.fromResponse({
        'data': {'payment_required': false, 'is_joined': true},
      });

      expect(outcome.isJoined, isTrue);
      expect(outcome.paymentRequired, isFalse);
    });
  });
}
