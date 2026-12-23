import 'package:aarongonzales01/features/user/club_details/data/club_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('membership comes from the club flags', () {
    expect(Membership.from(joined: false, pending: false), Membership.none);
    expect(Membership.from(joined: false, pending: true), Membership.pending);
    expect(Membership.from(joined: true, pending: false), Membership.member);
    expect(
      Membership.from(joined: true, pending: false, owner: true),
      Membership.owner,
    );
    expect(Membership.none.canTakePart, isFalse);
    expect(Membership.pending.canTakePart, isFalse);
    expect(Membership.member.canTakePart, isTrue);
    expect(Membership.owner.canTakePart, isTrue);
  });

  test('reads a club', () {
    final club = ClubDetail.fromJson({
      'slug': 'local-runners',
      'name': 'Local Runners',
      'description': 'Weekly long runs.',
      'avatar_url': ' ',
      'cover_url': 'https://example.com/cover.jpg',
      'location': 'Visalia',
      'total_members': '12',
      'total_posts': 4,
      'total_challenges': 2,
      'topic': {'name': 'Running'},
      'social_links': [
        {'url': 'https://instagram.com/x', 'icon': 'https://example.com/i.png'},
        {'url': ''},
      ],
      'share_link': 'https://racerealm.com/app/club/share/local-runners',
      'is_joined': false,
      'is_pending': true,
      'is_owner': false,
    });

    expect(club.avatarUrl, isNull);
    expect(club.members, 12);
    expect(club.topic, 'Running');
    expect(club.links.single.url, 'https://instagram.com/x');
    expect(club.membership, Membership.pending);

    final joined = club.withMembership(Membership.member, members: 13);
    expect(joined.membership, Membership.member);
    expect(joined.members, 13);
    expect(joined.name, 'Local Runners');
  });

  ClubChallenge challenge({
    String type = 'distance',
    double value = 100000,
    DateTime? start,
    DateTime? end,
  }) => ClubChallenge(
    slug: 'c',
    title: 'C',
    goalType: type,
    goalValue: value,
    thumbnailUrl: null,
    startsAt: start,
    endsAt: end,
    participants: 0,
    isJoined: false,
  );

  test('goals read in the units people use', () {
    expect(challenge().goalLabel, '100 km');
    expect(challenge(value: 21097.5).goalLabel, '21.1 km');
    expect(challenge(type: 'swimming', value: 2000).goalLabel, '2 km swim');
    expect(
      challenge(type: 'steps', value: 1000000).goalLabel,
      '1,000,000 steps',
    );
    expect(challenge(type: 'calories', value: 5000).goalLabel, '5,000');
  });

  test('time left counts calendar days', () {
    final now = DateTime(2026, 12, 23, 18);
    expect(
      challenge(start: DateTime(2026, 12, 26, 8)).timeLabel(now),
      'Starts in 3 days',
    );
    expect(
      challenge(start: DateTime(2026, 12, 24, 1)).timeLabel(now),
      'Starts in 1 day',
    );
    expect(
      challenge(start: DateTime(2026, 12, 23, 20)).timeLabel(now),
      'Starts today',
    );
    expect(
      challenge(end: DateTime(2026, 12, 28, 23)).timeLabel(now),
      '5 days left',
    );
    expect(
      challenge(end: DateTime(2026, 12, 23, 23)).timeLabel(now),
      'Last day',
    );
    expect(challenge(end: DateTime(2026, 12, 22)).timeLabel(now), 'Ended');
    expect(challenge().timeLabel(now), 'Ongoing');

    expect(challenge(end: DateTime(2026, 12, 22)).hasEnded(now), isTrue);
    expect(challenge(end: DateTime(2026, 12, 24)).hasEnded(now), isFalse);
    expect(challenge().hasEnded(now), isFalse);
  });
}
