import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:intl/intl.dart';

/// Pure join-flow rules, kept free of widgets so they can be unit tested.

/// The participant's own profile values used to pre-fill attendee details.
class AttendeeProfile {
  const AttendeeProfile({
    this.fullName,
    this.email,
    this.phoneNumber,
    this.gender,
    this.dateOfBirth,
  });

  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final String? gender;
  final DateTime? dateOfBirth;
}

bool isTicketSoldOut(Ticket ticket) {
  final quantity = ticket.quantity;
  return quantity != null && (ticket.soldCount ?? 0) >= quantity;
}

/// Tickets a participant can pick, sold-out ones excluded.
List<Ticket> availableTickets(List<Ticket>? tickets) =>
    (tickets ?? const <Ticket>[])
        .where((t) => t.id != null && !isTicketSoldOut(t))
        .toList();

String ticketPriceLabel(Ticket ticket) {
  final price = double.tryParse(ticket.price ?? '') ?? 0;
  if ((ticket.isFree ?? false) || price <= 0) return 'Free';
  return '\$${price.toStringAsFixed(2)}';
}

/// Values the app already knows for each required question. Questions it
/// cannot answer from the profile (custom questions, empty profile fields)
/// are left out, so the participant is asked for them. Nothing is invented.
Map<String, String> prefillAttendeeData(
  List<RequiredAttendeeInfo> fields,
  AttendeeProfile profile, {
  DateTime? today,
}) {
  final names = (profile.fullName ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  final dob = profile.dateOfBirth;

  final known = <String, String?>{
    'first_name': names.isNotEmpty ? names.first : null,
    'last_name': names.length > 1 ? names.sublist(1).join(' ') : null,
    'email': profile.email,
    'phone_number': profile.phoneNumber,
    'date_of_birth': dob == null ? null : DateFormat('yyyy-MM-dd').format(dob),
    'age': dob == null ? null : ageOn(dob, today ?? DateTime.now()).toString(),
  };

  final values = <String, String>{};
  for (final field in fields) {
    final key = field.key;
    if (key == null || key.isEmpty) continue;

    String? value = key == 'gender'
        ? matchOption(profile.gender, field.options)
        : known[key];
    if (key == 'age' && (int.tryParse(value ?? '') ?? 0) <= 0) value = null;

    if (value != null && value.trim().isNotEmpty) values[key] = value.trim();
  }
  return values;
}

/// Required questions that still need an answer from the participant.
List<RequiredAttendeeInfo> missingAttendeeFields(
  List<RequiredAttendeeInfo> fields,
  Map<String, String> values,
) => fields
    .where((f) => (f.key ?? '').isNotEmpty)
    .where((f) => (values[f.key] ?? '').trim().isEmpty)
    .toList();

/// Returns the option matching [value] ignoring case, or null.
String? matchOption(String? value, List<String>? options) {
  if (value == null || value.trim().isEmpty) return null;
  if (options == null || options.isEmpty) return value.trim();
  for (final option in options) {
    if (option.toLowerCase() == value.trim().toLowerCase()) return option;
  }
  return null;
}

int ageOn(DateTime dateOfBirth, DateTime today) {
  var age = today.year - dateOfBirth.year;
  final hadBirthday =
      today.month > dateOfBirth.month ||
      (today.month == dateOfBirth.month && today.day >= dateOfBirth.day);
  if (!hadBirthday) age--;
  return age;
}

/// Validates one answer. Returns an error message, or null when valid.
String? validateAttendeeValue(RequiredAttendeeInfo field, String? raw) {
  final value = raw?.trim() ?? '';
  final label = field.label ?? field.key ?? 'This field';
  if (value.isEmpty) return '$label is required';

  switch (field.type) {
    case 'email':
      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
          ? null
          : 'Enter a valid email address';
    case 'phone':
      return RegExp(r'^\+?[0-9 ()-]{6,20}$').hasMatch(value)
          ? null
          : 'Enter a valid phone number';
    case 'number':
      final number = int.tryParse(value);
      return number != null && number > 0 && number < 130
          ? null
          : 'Enter a valid number';
    case 'select':
      return matchOption(value, field.options) == null
          ? 'Choose one of the options'
          : null;
    default:
      return null;
  }
}

/// What the server asked the app to do after a join request.
class JoinOutcome {
  const JoinOutcome({
    required this.isJoined,
    required this.paymentRequired,
    this.clientSecret,
    this.paymentIntentId,
    this.publishableKey,
  });

  final bool isJoined;
  final bool paymentRequired;
  final String? clientSecret;
  final String? paymentIntentId;
  final String? publishableKey;

  /// A paid join is only usable when the server returned a real payment.
  bool get canPay =>
      paymentRequired &&
      (clientSecret ?? '').isNotEmpty &&
      (paymentIntentId ?? '').startsWith('pi_');

  factory JoinOutcome.fromResponse(Map<String, dynamic> response) {
    final data = response['data'];
    final map = data is Map ? data : const {};
    String? text(String key) {
      final value = map[key];
      return value == null || value.toString().isEmpty
          ? null
          : value.toString();
    }

    return JoinOutcome(
      isJoined: map['is_joined'] == true,
      paymentRequired: map['payment_required'] == true,
      clientSecret: text('client_secret'),
      paymentIntentId: text('payment_intent_id'),
      publishableKey: text('publishable_key'),
    );
  }
}
