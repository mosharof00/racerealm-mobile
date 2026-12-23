/// One entry of the signed-in user's notification list, as returned by
/// `GET /user/notifications`.
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? createdAt;
  final bool isRead;

  /// What the notification is about, such as `event_reminder` or
  /// `race_results`. Empty when the server sent no type.
  String get kind => data['type']?.toString() ?? '';

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      data: data is Map ? Map<String, dynamic>.from(data) : const {},
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      )?.toLocal(),
      isRead: json['is_read'] == true,
    );
  }

  AppNotification markedRead() => AppNotification(
    id: id,
    title: title,
    body: body,
    data: data,
    createdAt: createdAt,
    isRead: true,
  );
}

/// One page of notifications plus the user's total unread count.
final class NotificationPage {
  const NotificationPage({
    required this.items,
    required this.unreadCount,
    required this.currentPage,
    required this.lastPage,
  });

  final List<AppNotification> items;
  final int unreadCount;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;

  factory NotificationPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['notifications'];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};
    return NotificationPage(
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (e) => AppNotification.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList()
          : const [],
      unreadCount: _toInt(json['unread_count']),
      currentPage: _toInt(meta['current_page'], fallback: 1),
      lastPage: _toInt(meta['last_page'], fallback: 1),
    );
  }

  static int _toInt(Object? value, {int fallback = 0}) =>
      value is int ? value : int.tryParse(value?.toString() ?? '') ?? fallback;
}

/// A titled run of notifications, newest first.
typedef NotificationSection = ({String label, List<AppNotification> items});

/// Splits a newest-first list into Today, Yesterday and Earlier, using the
/// phone's local calendar day. Empty sections are left out.
List<NotificationSection> groupNotifications(
  List<AppNotification> items,
  DateTime now,
) {
  final today = <AppNotification>[];
  final yesterday = <AppNotification>[];
  final earlier = <AppNotification>[];

  for (final item in items) {
    switch (_daysAgo(item.createdAt, now)) {
      case 0:
        today.add(item);
      case 1:
        yesterday.add(item);
      default:
        earlier.add(item);
    }
  }

  return [
    if (today.isNotEmpty) (label: 'Today', items: today),
    if (yesterday.isNotEmpty) (label: 'Yesterday', items: yesterday),
    if (earlier.isNotEmpty) (label: 'Earlier', items: earlier),
  ];
}

/// Short age of a notification: "Just now", "5m ago", "3h ago",
/// "Yesterday", "4 days ago", then the date.
String notificationAge(DateTime? createdAt, DateTime now) {
  if (createdAt == null) return '';
  final days = _daysAgo(createdAt, now);
  final elapsed = now.difference(createdAt);

  if (days <= 0) {
    if (elapsed.inMinutes < 1) return 'Just now';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m ago';
    return '${elapsed.inHours}h ago';
  }
  if (days == 1) return 'Yesterday';
  if (days < 7) return '$days days ago';

  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final date = '${months[createdAt.month - 1]} ${createdAt.day}';
  return createdAt.year == now.year ? date : '$date, ${createdAt.year}';
}

int _daysAgo(DateTime? createdAt, DateTime now) {
  if (createdAt == null) return 99999;
  final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
  final today = DateTime(now.year, now.month, now.day);
  return today.difference(day).inDays;
}
