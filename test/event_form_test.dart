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

  test('the form names the first thing to fix', () {
    String? problem({
      String title = 'Harbor 10K',
      String distance = '',
      bool codeOn = false,
      String code = '',
    }) => eventFormProblem(
      title: title,
      distanceKm: distance,
      accessCodeOn: codeOn,
      accessCode: code,
    );

    expect(problem(), isNull);
    expect(problem(title: ' '), 'Give the event a title.');
    expect(problem(distance: 'far'), contains('kilometres'));
    expect(problem(codeOn: true, code: 'abc'), contains('access code'));
    expect(problem(codeOn: true, code: 'HARBOR10'), isNull);
  });

  test('only values the organizer gave are sent', () {
    final empty = <String, dynamic>{};
    addEventPlaceFields(
      empty,
      location: ' Visalia ',
      pin: null,
      distanceKm: '',
      accessCodeOn: false,
      accessCode: 'ignored',
    );
    expect(empty, {'location': 'Visalia', 'has_access_code': 'false'});

    final full = <String, dynamic>{};
    addEventPlaceFields(
      full,
      location: 'Visalia',
      pin: const EventPin(36.3302, -119.2921),
      distanceKm: '10',
      accessCodeOn: true,
      accessCode: ' HARBOR10 ',
    );
    expect(full['latitude'], '36.3302000');
    expect(full['longitude'], '-119.2921000');
    expect(full['distance_meters'], '10000');
    expect(full['has_access_code'], 'true');
    expect(full['access_code'], 'HARBOR10');
  });
}
