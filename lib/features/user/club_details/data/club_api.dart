import 'package:aarongonzales01/features/user/social/model/get_feed_list_model.dart';
import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';

/// Where the signed-in user stands with a club.
enum Membership {
  none,
  pending,
  member,
  owner;

  static Membership from({
    required bool joined,
    required bool pending,
    bool owner = false,
  }) => owner
      ? Membership.owner
      : joined
      ? Membership.member
      : pending
      ? Membership.pending
      : Membership.none;

  bool get canTakePart => this == member || this == owner;
}

final class ClubLink {
  const ClubLink({required this.url, this.icon});

  final String url;
  final String? icon;
}

/// A club as a participant sees it.
final class ClubDetail {
  const ClubDetail({
    required this.slug,
    required this.name,
    required this.description,
    required this.avatarUrl,
    required this.coverUrl,
    required this.location,
    required this.members,
    required this.posts,
    required this.challenges,
    required this.topic,
    required this.links,
    required this.shareLink,
    required this.membership,
  });

  final String slug;
  final String name;
  final String description;
  final String? avatarUrl;
  final String? coverUrl;
  final String? location;
  final int members;
  final int posts;
  final int challenges;
  final String? topic;
  final List<ClubLink> links;
  final String? shareLink;
  final Membership membership;

  factory ClubDetail.fromJson(Map<String, dynamic> json) {
    final topic = json['topic'];
    final links = json['social_links'];
    return ClubDetail(
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      avatarUrl: _text(json['avatar_url']),
      coverUrl: _text(json['cover_url']),
      location: _text(json['location']),
      members: _int(json['total_members']),
      posts: _int(json['total_posts']),
      challenges: _int(json['total_challenges']),
      topic: topic is Map ? _text(topic['name']) : null,
      links: [
        if (links is List)
          for (final link in links.whereType<Map>())
            if (_text(link['url']) != null)
              ClubLink(url: link['url'].toString(), icon: _text(link['icon'])),
      ],
      shareLink: _text(json['share_link']),
      membership: Membership.from(
        joined: json['is_joined'] == true,
        pending: json['is_pending'] == true,
        owner: json['is_owner'] == true,
      ),
    );
  }

  ClubDetail withMembership(Membership membership, {int? members}) =>
      ClubDetail(
        slug: slug,
        name: name,
        description: description,
        avatarUrl: avatarUrl,
        coverUrl: coverUrl,
        location: location,
        members: members ?? this.members,
        posts: posts,
        challenges: challenges,
        topic: topic,
        links: links,
        shareLink: shareLink,
        membership: membership,
      );
}

/// A club challenge.
final class ClubChallenge {
  const ClubChallenge({
    required this.slug,
    required this.title,
    required this.goalType,
    required this.goalValue,
    required this.thumbnailUrl,
    required this.startsAt,
    required this.endsAt,
    required this.participants,
    required this.isJoined,
  });

  final String slug;
  final String title;
  final String goalType;
  final double goalValue;
  final String? thumbnailUrl;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int participants;
  final bool isJoined;

  factory ClubChallenge.fromJson(Map<String, dynamic> json) => ClubChallenge(
    slug: json['slug']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    goalType: json['goal_type']?.toString() ?? '',
    goalValue: double.tryParse('${json['goal_value'] ?? ''}') ?? 0,
    thumbnailUrl: _text(json['thumbnail_url']),
    startsAt: DateTime.tryParse('${json['start_date'] ?? ''}')?.toLocal(),
    endsAt: DateTime.tryParse('${json['end_date'] ?? ''}')?.toLocal(),
    participants: _int(json['total_participants']),
    isJoined: json['is_joined'] == true,
  );

  ClubChallenge copyWith({bool? isJoined, int? participants}) => ClubChallenge(
    slug: slug,
    title: title,
    goalType: goalType,
    goalValue: goalValue,
    thumbnailUrl: thumbnailUrl,
    startsAt: startsAt,
    endsAt: endsAt,
    participants: participants ?? this.participants,
    isJoined: isJoined ?? this.isJoined,
  );

  /// "10,000 steps", "100 km", "2 km swim". Distances are stored in meters.
  String get goalLabel {
    String number(double value) {
      final rounded = value == value.roundToDouble()
          ? value.toInt().toString()
          : value.toStringAsFixed(1);
      return rounded.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
    }

    return switch (goalType) {
      'steps' => '${number(goalValue)} steps',
      'distance' => '${number(goalValue / 1000)} km',
      'swimming' => '${number(goalValue / 1000)} km swim',
      _ => number(goalValue),
    };
  }

  /// "Starts in 3 days", "5 days left", "Last day", "Ended".
  String timeLabel(DateTime now) {
    final start = startsAt;
    final end = endsAt;
    if (start != null && start.isAfter(now)) {
      final days = _daysBetween(now, start);
      return days <= 0
          ? 'Starts today'
          : 'Starts in $days ${days == 1 ? 'day' : 'days'}';
    }
    if (end == null) return 'Ongoing';
    if (end.isBefore(now)) return 'Ended';
    final days = _daysBetween(now, end);
    return days <= 0 ? 'Last day' : '$days ${days == 1 ? 'day' : 'days'} left';
  }

  bool hasEnded(DateTime now) => endsAt != null && endsAt!.isBefore(now);

  static int _daysBetween(DateTime from, DateTime to) => DateTime(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime(from.year, from.month, from.day)).inDays;
}

/// One page of a club's posts.
final class ClubPostPage {
  const ClubPostPage(this.posts, {required this.hasMore});

  final List<Post> posts;
  final bool hasMore;
}

final class ClubApi {
  ClubApi._();
  static final ClubApi instance = ClubApi._();

  Future<ClubDetail> club(String slug) async => ClubDetail.fromJson(
    _data(await getHttp(Endpoints.participantClub(slug))),
  );

  /// Sends a join request, or cancels it, or leaves; the server decides
  /// from the current state.
  Future<Membership> toggleMembership(String slug) async {
    final data = _data(await postHttp(Endpoints.joinClub(slug)));
    return Membership.from(
      joined: data['is_joined'] == true,
      pending: data['is_pending'] == true,
    );
  }

  Future<List<ClubChallenge>> challenges(String slug) async {
    final data = _data(
      await getHttp(Endpoints.participantClubChallenges(slug)),
    );
    final rows = data['challenges'];
    return [
      if (rows is List)
        for (final row in rows.whereType<Map>())
          ClubChallenge.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  Future<void> joinChallenge(String slug) =>
      postHttp(Endpoints.joinChallenge(slug));

  Future<void> leaveChallenge(String slug) =>
      postHttp(Endpoints.leaveChallenge(slug));

  Future<ClubPostPage> posts(String clubSlug, {int page = 1}) async {
    final response = await getHttp(
      Endpoints.socialFeedList(clubSlug: clubSlug, perPage: 10, page: page),
    );
    final model = GetFeedListModel.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
    final pagination = model.data?.pagination;
    return ClubPostPage(
      model.data?.posts ?? const [],
      hasMore: (pagination?.currentPage ?? 1) < (pagination?.lastPage ?? 1),
    );
  }

  Future<void> setPinned(String postSlug, {required bool pinned}) => pinned
      ? postHttp(Endpoints.pinPost(postSlug))
      : deleteHttp(Endpoints.pinPost(postSlug));

  Map<String, dynamic> _data(Response response) {
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    return data is Map ? Map<String, dynamic>.from(data) : {};
  }
}

String? _text(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _int(Object? value) =>
    value is int ? value : int.tryParse('${value ?? ''}') ?? 0;
