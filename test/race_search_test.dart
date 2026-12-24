import 'package:aarongonzales01/features/user/home/data/race_search_api.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a race reads from the search results', () {
    final race = RaceSummary.fromJson({
      'slug': 'harbor-10k',
      'title': 'Harbor 10K',
      'location': ' ',
      'start_date': '2027-01-10T08:00:00Z',
      'type': 'online',
      'category': 'Running',
      'distance_meters': '21097',
      'ticket_price': '12.5',
      'is_free': false,
      'total_participant': 4,
    });
    expect(race.location, isNull);
    expect(race.typeLabel, 'Virtual');
    expect(race.distanceLabel, '21.1 km');
    expect(race.priceLabel, '\$12.50');
    expect(race.participants, 4);
  });

  test('labels cover free races and short or missing distances', () {
    RaceSummary race(Map<String, dynamic> extra) =>
        RaceSummary.fromJson({'slug': 's', 'title': 't', ...extra});
    expect(race({'ticket_price': '25', 'is_free': true}).priceLabel, 'Free');
    expect(race({'ticket_price': '25', 'is_free': false}).priceLabel, '\$25');
    expect(race({'distance_meters': '800'}).distanceLabel, '800 m');
    expect(race({'distance_meters': '5000'}).distanceLabel, '5 km');
    expect(race({}).distanceLabel, isNull);
    expect(race({'type': 'physical'}).typeLabel, 'Physical');
  });

  test('the search asks only for what is set', () {
    expect(
      Endpoints.discoverEvents(),
      '/v1/events?scope=discover&per_page=15&page=1',
    );
    expect(
      Endpoints.discoverEvents(
        query: ' harbor run ',
        type: 'online',
        category: 'running',
        page: 2,
      ),
      '/v1/events?scope=discover&per_page=15&page=2&query=harbor+run&type=online&category=running',
    );
  });
}
