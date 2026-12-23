import 'package:aarongonzales01/features/notifications/data/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification at(String id, DateTime createdAt, {bool read = false}) =>
    AppNotification(
      id: id,
      title: 'Title $id',
      body: 'Body',
      data: const {},
      createdAt: createdAt,
      isRead: read,
    );

void main() {
  final now = DateTime(2026, 12, 23, 10, 30);

  test('parses the server list, unread count and paging', () {
    final page = NotificationPage.fromJson({
      'notifications': [
        {
          'id': 'a1',
          'title': 'Race Results Published',
          'body': 'You placed #3.',
          'data': {'type': 'race_results', 'event_slug': 'city-10k'},
          'is_read': false,
          'created_at': '2026-12-23T08:00:00+00:00',
        },
        {'id': 'b2', 'title': null, 'body': 'Order shipped', 'data': []},
      ],
      'unread_count': 4,
      'meta': {'current_page': 1, 'last_page': 3},
    });

    expect(page.items, hasLength(2));
    expect(page.items.first.kind, 'race_results');
    expect(page.items.first.isRead, isFalse);
    expect(page.items.first.createdAt, isNotNull);
    expect(page.items.last.title, '');
    expect(page.items.last.data, isEmpty);
    expect(page.items.last.createdAt, isNull);
    expect(page.unreadCount, 4);
    expect(page.hasMore, isTrue);
  });

  test('an empty or unexpected response is an empty last page', () {
    final page = NotificationPage.fromJson(const {});

    expect(page.items, isEmpty);
    expect(page.unreadCount, 0);
    expect(page.hasMore, isFalse);
  });

  test('groups by local calendar day into Today, Yesterday and Earlier', () {
    final sections = groupNotifications([
      at('1', DateTime(2026, 12, 23, 0, 5)),
      at('2', DateTime(2026, 12, 22, 23, 59)),
      at('3', DateTime(2026, 12, 22, 0, 1)),
      at('4', DateTime(2026, 12, 21, 23, 59)),
      at('5', DateTime(2025, 1, 1)),
    ], now);

    expect(sections.map((s) => s.label), ['Today', 'Yesterday', 'Earlier']);
    expect(sections[0].items.map((n) => n.id), ['1']);
    expect(sections[1].items.map((n) => n.id), ['2', '3']);
    expect(sections[2].items.map((n) => n.id), ['4', '5']);
  });

  test('leaves out empty sections', () {
    final sections = groupNotifications([at('1', DateTime(2026, 12, 10))], now);

    expect(sections.map((s) => s.label), ['Earlier']);
    expect(groupNotifications(const [], now), isEmpty);
  });

  test('labels the age of a notification', () {
    expect(
      notificationAge(now.subtract(const Duration(seconds: 20)), now),
      'Just now',
    );
    expect(
      notificationAge(now.subtract(const Duration(minutes: 5)), now),
      '5m ago',
    );
    expect(
      notificationAge(now.subtract(const Duration(hours: 3)), now),
      '3h ago',
    );
    expect(notificationAge(DateTime(2026, 12, 22, 23, 0), now), 'Yesterday');
    expect(notificationAge(DateTime(2026, 12, 19), now), '4 days ago');
    expect(notificationAge(DateTime(2026, 11, 2), now), 'Nov 2');
    expect(notificationAge(DateTime(2025, 11, 2), now), 'Nov 2, 2025');
    expect(notificationAge(null, now), '');
  });

  test('marking read keeps everything else', () {
    final item = at('1', now);
    final read = item.markedRead();

    expect(read.isRead, isTrue);
    expect(read.id, item.id);
    expect(read.title, item.title);
    expect(read.createdAt, item.createdAt);
  });
}
