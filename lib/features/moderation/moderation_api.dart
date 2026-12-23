import 'package:aarongonzales01/networks/dio/dio.dart';
import 'package:aarongonzales01/networks/endpoints.dart';
import 'package:dio/dio.dart';

/// Why someone reports a post or comment. Keys match the backend's list.
final class ReportReason {
  const ReportReason(this.key, this.label);

  final String key;
  final String label;

  static const all = [
    ReportReason('spam', 'Spam'),
    ReportReason('harassment', 'Harassment or bullying'),
    ReportReason('hate', 'Hate speech'),
    ReportReason('violence', 'Violence or threats'),
    ReportReason('nudity', 'Nudity or sexual content'),
    ReportReason('false_information', 'False information'),
    ReportReason('other', 'Something else'),
  ];

  /// "Something else" needs a few words so a reviewer knows what to look at.
  bool get needsDetails => key == 'other';
}

/// Someone the signed-in user blocked.
final class BlockedUser {
  const BlockedUser({required this.username, required this.name, this.avatar});

  final String username;
  final String name;
  final String? avatar;

  factory BlockedUser.fromJson(Map<String, dynamic> json) => BlockedUser(
    username: json['username']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    avatar: json['avatar']?.toString(),
  );
}

final class ModerationApi {
  ModerationApi._();
  static final ModerationApi instance = ModerationApi._();

  Future<void> reportPost(String slug, String reason, String? details) =>
      postHttp(Endpoints.reportPost(slug), _report(reason, details));

  Future<void> reportComment(int commentId, String reason, String? details) =>
      postHttp(Endpoints.reportComment(commentId), _report(reason, details));

  Future<void> hidePost(String slug) => postHttp(Endpoints.hidePost(slug), {});

  Future<void> unhidePost(String slug) => deleteHttp(Endpoints.hidePost(slug));

  Future<void> block(String username) =>
      postHttp(Endpoints.blockUser(username), {});

  Future<void> unblock(String username) =>
      deleteHttp(Endpoints.blockUser(username));

  Future<List<BlockedUser>> blockedUsers() async {
    final response = await getHttp(Endpoints.blockedUsers());
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    final rows = data is Map ? data['users'] : null;
    return [
      if (rows is List)
        for (final row in rows.whereType<Map>())
          BlockedUser.fromJson(Map<String, dynamic>.from(row)),
    ];
  }

  Map<String, dynamic> _report(String reason, String? details) => {
    'reason': reason,
    if (details != null && details.trim().isNotEmpty) 'details': details.trim(),
  };
}

/// The server's message for a failed request, or [fallback].
String moderationErrorMessage(Object error, String fallback) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      final message = (data['message'] as String).trim();
      if (message.isNotEmpty) return message;
    }
  }
  return fallback;
}
