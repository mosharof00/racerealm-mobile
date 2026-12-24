import 'package:aarongonzales01/features/user/profile/presentation/rank_wise_event_leaderboard_participant_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('race results show the distance in kilometres', () {
    expect(raceDistanceLabel('5000'), '5 km');
    expect(raceDistanceLabel(21097), '21.1 km');
    expect(raceDistanceLabel(null), '');
  });
}
