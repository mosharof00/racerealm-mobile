import 'package:aarongonzales01/features/organizer/events/event_form_values.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('distances convert between kilometres and meters', () {
    expect(kmToMeters('10'), 10000);
    expect(kmToMeters(' 21,0975 '), 21098);
    expect(kmToMeters('42.195'), 42195);
    expect(kmToMeters(''), isNull);
    expect(kmToMeters('0'), isNull);
    expect(kmToMeters('-5'), isNull);
    expect(kmToMeters('ten'), isNull);

    expect(metersToKm(10000), '10');
    expect(metersToKm('42195'), '42.195');
    expect(metersToKm('21098'), '21.098');
    expect(metersToKm('5500.00'), '5.5');
    expect(metersToKm(null), '');
    expect(metersToKm('0'), '');
  });

  test('a pin reads from the server only when it is a real place', () {
    expect(
      EventPin.tryParse('36.3302', '-119.2921'),
      const EventPin(36.3302, -119.2921),
    );
    expect(EventPin.tryParse(null, '10'), isNull);
    expect(EventPin.tryParse('', ''), isNull);
    expect(EventPin.tryParse('95', '10'), isNull);
    expect(const EventPin(36.3302, -119.2921).label, '36.33020, -119.29210');
    expect(
      directionsUrl(const EventPin(36.3302, -119.2921)).toString(),
      'https://www.google.com/maps/dir/?api=1&destination=36.3302%2C-119.2921',
    );
  });

  test('the basic info step names the first thing to fix', () {
    expect(eventFormProblem(title: 'Harbor 10K', distanceKm: ''), isNull);
    expect(
      eventFormProblem(title: ' ', distanceKm: ''),
      'Give the event a title.',
    );
    expect(
      eventFormProblem(title: 'Harbor 10K', distanceKm: 'far'),
      contains('kilometres'),
    );
  });

  test('only place values the organizer gave are sent', () {
    final empty = <String, dynamic>{};
    addEventPlaceFields(
      empty,
      location: ' Visalia ',
      pin: null,
      distanceKm: '',
    );
    expect(empty, {'location': 'Visalia'});

    final full = <String, dynamic>{};
    addEventPlaceFields(
      full,
      location: 'Visalia',
      pin: const EventPin(36.3302, -119.2921),
      distanceKm: '10',
    );
    expect(full['latitude'], '36.3302000');
    expect(full['longitude'], '-119.2921000');
    expect(full['distance_meters'], '10000');
  });

  test('each ticket must be complete before moving on', () {
    expect(ticketProblem([]), 'Add at least one ticket.');
    expect(ticketProblem([TicketDraft()]), 'Give Ticket 1 a name.');
    expect(
      ticketProblem([TicketDraft(name: 'VIP')]),
      'Enter a price for "VIP", or make it free.',
    );
    expect(ticketProblem([TicketDraft(name: 'Open', free: true)]), isNull);
    expect(
      ticketProblem([TicketDraft(name: 'Open', free: true, quantity: '0')]),
      contains('how many "Open"'),
    );
    expect(
      ticketProblem([
        TicketDraft(name: 'Open', free: true, minPerUser: '3', maxPerUser: '2'),
      ]),
      contains('most per person'),
    );
    expect(
      ticketProblem([
        TicketDraft(name: 'Open', free: true),
        TicketDraft(name: 'Club', free: true, codeOn: true, accessCode: 'abc'),
      ]),
      contains('"Club"'),
    );
  });

  test('tickets are sent as a list, keeping their server ids', () {
    final form = <String, dynamic>{};
    addTicketFields(form, [
      TicketDraft(id: 7, name: ' General ', free: true, quantity: '200'),
      TicketDraft(
        name: 'VIP',
        price: '39,50',
        quantity: '20',
        open: false,
        codeOn: true,
        accessCode: ' VIP2027 ',
      ),
    ]);
    expect(form, {
      'tickets[0][id]': '7',
      'tickets[0][name]': 'General',
      'tickets[0][is_free]': 'true',
      'tickets[0][quantity]': '200',
      'tickets[0][min_per_user]': '1',
      'tickets[0][max_per_user]': '10',
      'tickets[0][is_access_open]': 'true',
      'tickets[0][access_code_enabled]': 'false',
      'tickets[1][name]': 'VIP',
      'tickets[1][is_free]': 'false',
      'tickets[1][price]': '39.5',
      'tickets[1][quantity]': '20',
      'tickets[1][min_per_user]': '1',
      'tickets[1][max_per_user]': '10',
      'tickets[1][is_access_open]': 'false',
      'tickets[1][access_code_enabled]': 'true',
      'tickets[1][access_code]': 'VIP2027',
    });
  });
}
