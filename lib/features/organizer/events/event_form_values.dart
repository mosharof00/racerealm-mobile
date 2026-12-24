/// Values on the organizer's create and edit event forms that need care
/// before they reach the server: the map pin, the race distance and the
/// tickets.
library;

import 'package:flutter/widgets.dart';

/// Where the event takes place on the map.
final class EventPin {
  const EventPin(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// A pin from the server's strings; null when either is missing or out of
  /// range.
  static EventPin? tryParse(Object? latitude, Object? longitude) {
    final lat = double.tryParse('${latitude ?? ''}'.trim());
    final lng = double.tryParse('${longitude ?? ''}'.trim());
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return EventPin(lat, lng);
  }

  /// "36.33020, -119.29210"
  String get label =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  @override
  bool operator ==(Object other) =>
      other is EventPin &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Google Maps directions to [pin]; opens the Maps app when installed.
Uri directionsUrl(EventPin pin) => Uri.https('www.google.com', '/maps/dir/', {
  'api': '1',
  'destination': '${pin.latitude},${pin.longitude}',
});

/// Common race distances, in kilometres as the form shows them.
const raceDistancePresets = <String, String>{
  '5K': '5',
  '10K': '10',
  'Half': '21.0975',
  'Marathon': '42.195',
};

/// "10", "21,1" or "42.195" km as whole meters; null when blank or not a
/// positive number.
int? kmToMeters(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value <= 0 || value.isInfinite) return null;
  return (value * 1000).round();
}

/// 10000 → "10", 21097 → "21.097"; empty when unknown.
String metersToKm(Object? meters) {
  final value = double.tryParse('${meters ?? ''}'.trim());
  if (value == null || value <= 0) return '';
  final km = value / 1000;
  return km == km.roundToDouble()
      ? km.toInt().toString()
      : km
            .toStringAsFixed(3)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
}

/// The first thing the organizer must fix on the basic info step, or null.
String? eventFormProblem({required String title, required String distanceKm}) {
  if (title.trim().isEmpty) return 'Give the event a title.';
  if (distanceKm.trim().isNotEmpty && kmToMeters(distanceKm) == null) {
    return 'Enter the distance in kilometres, for example 10 or 21.1.';
  }
  return null;
}

/// Adds the location and distance fields to an event request. Nothing is
/// sent for a value the organizer did not give, so the server never stores a
/// made-up place or distance.
void addEventPlaceFields(
  Map<String, dynamic> form, {
  required String location,
  required EventPin? pin,
  required String distanceKm,
}) {
  form['location'] = location.trim();
  if (pin != null) {
    form['latitude'] = pin.latitude.toStringAsFixed(7);
    form['longitude'] = pin.longitude.toStringAsFixed(7);
  }
  final meters = kmToMeters(distanceKm);
  if (meters != null) form['distance_meters'] = '$meters';
}

/// Most tickets one event can have.
const maxEventTickets = 10;

/// One ticket on the form while the organizer edits it.
final class TicketDraft {
  TicketDraft({
    this.id,
    String name = '',
    String price = '',
    String quantity = '100',
    String minPerUser = '1',
    String maxPerUser = '10',
    this.free = false,
    this.open = true,
    this.codeOn = false,
    String accessCode = '',
    this.sold = 0,
  }) : name = TextEditingController(text: name),
       price = TextEditingController(text: price),
       quantity = TextEditingController(text: quantity),
       minPerUser = TextEditingController(text: minPerUser),
       maxPerUser = TextEditingController(text: maxPerUser),
       accessCode = TextEditingController(text: accessCode);

  /// The server's id; null for a ticket added on this form.
  final int? id;

  /// Tickets already sold; a sold ticket cannot be removed, only closed.
  final int sold;

  final TextEditingController name;
  final TextEditingController price;
  final TextEditingController quantity;
  final TextEditingController minPerUser;
  final TextEditingController maxPerUser;
  final TextEditingController accessCode;
  bool free;
  bool open;
  bool codeOn;

  void dispose() {
    for (final controller in [
      name,
      price,
      quantity,
      minPerUser,
      maxPerUser,
      accessCode,
    ]) {
      controller.dispose();
    }
  }
}

double? _price(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// The first thing the organizer must fix on the tickets step, or null.
String? ticketProblem(List<TicketDraft> tickets) {
  if (tickets.isEmpty) return 'Add at least one ticket.';
  for (final (index, ticket) in tickets.indexed) {
    final name = ticket.name.text.trim();
    final label = name.isEmpty ? 'Ticket ${index + 1}' : '"$name"';
    if (name.isEmpty) return 'Give $label a name.';
    if (!ticket.free) {
      final price = _price(ticket.price.text);
      if (price == null || price <= 0) {
        return 'Enter a price for $label, or make it free.';
      }
    }
    final quantity = int.tryParse(ticket.quantity.text.trim());
    if (quantity == null || quantity < 1) {
      return 'Enter how many $label tickets are available.';
    }
    final min = int.tryParse(ticket.minPerUser.text.trim()) ?? 1;
    final max = int.tryParse(ticket.maxPerUser.text.trim()) ?? 10;
    if (min < 1 || max < min) {
      return 'For $label, the most per person must be at least the least.';
    }
    if (ticket.codeOn && ticket.accessCode.text.trim().length < 4) {
      return 'Enter an access code of at least 4 characters for $label, '
          'or switch it off.';
    }
  }
  return null;
}

/// Adds every ticket to an event request as tickets[i][...].
void addTicketFields(Map<String, dynamic> form, List<TicketDraft> tickets) {
  for (final (i, ticket) in tickets.indexed) {
    final key = 'tickets[$i]';
    if (ticket.id != null) form['$key[id]'] = '${ticket.id}';
    form['$key[name]'] = ticket.name.text.trim();
    form['$key[is_free]'] = ticket.free ? 'true' : 'false';
    if (!ticket.free) {
      form['$key[price]'] = '${_price(ticket.price.text) ?? 0}';
    }
    form['$key[quantity]'] = ticket.quantity.text.trim();
    form['$key[min_per_user]'] =
        '${int.tryParse(ticket.minPerUser.text.trim()) ?? 1}';
    form['$key[max_per_user]'] =
        '${int.tryParse(ticket.maxPerUser.text.trim()) ?? 10}';
    form['$key[is_access_open]'] = ticket.open ? 'true' : 'false';
    form['$key[access_code_enabled]'] = ticket.codeOn ? 'true' : 'false';
    if (ticket.codeOn)
      form['$key[access_code]'] = ticket.accessCode.text.trim();
  }
}
