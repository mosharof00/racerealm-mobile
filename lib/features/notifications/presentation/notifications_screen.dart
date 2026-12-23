import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/notifications/data/app_notification.dart';
import 'package:aarongonzales01/features/notifications/data/notifications_api.dart';
import 'package:aarongonzales01/helpers/push_notifications.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

const _background = Color(0xFF061115);
const _card = Color(0xFF101B20);
const _accent = Color(0xFF266FEF);

/// The signed-in user's notifications, for participants and organizers.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _api = NotificationsApi.instance;
  final _scroll = ScrollController();

  List<AppNotification> _items = [];
  int _unread = 0;
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMoreNearEnd);
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _items = [];
      _page = 0;
      _hasMore = true;
      _failed = false;
    });
    await _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final page = await _api.fetch(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _items = [..._items, ...page.items];
        _page = page.currentPage;
        _hasMore = page.hasMore;
        _setUnread(page.unreadCount);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _loadMoreNearEnd() {
    if (_scroll.position.extentAfter < 300) _loadNextPage();
  }

  void _setUnread(int count) {
    _unread = count < 0 ? 0 : count;
    PushNotifications.unreadCount.value = _unread;
  }

  Future<void> _open(AppNotification item) async {
    if (item.isRead) return;
    _replace(item, item.markedRead(), unreadDelta: -1);
    try {
      await _api.markRead(item.id);
    } catch (_) {
      _replace(item.markedRead(), item, unreadDelta: 1);
    }
  }

  Future<void> _markAllRead() async {
    final before = _items;
    final unreadBefore = _unread;
    setState(() {
      _items = [for (final item in _items) item.markedRead()];
      _setUnread(0);
    });
    try {
      await _api.markAllRead();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = before;
        _setUnread(unreadBefore);
      });
      ToastUtil.showShortToast('Could not mark notifications as read.');
    }
  }

  Future<void> _delete(AppNotification item) async {
    final index = _items.indexOf(item);
    setState(() {
      _items = [..._items]..remove(item);
      if (!item.isRead) _setUnread(_unread - 1);
    });
    try {
      await _api.delete(item.id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _items = [..._items]..insert(index.clamp(0, _items.length), item);
        if (!item.isRead) _setUnread(_unread + 1);
      });
      ToastUtil.showShortToast('Could not delete the notification.');
    }
  }

  void _replace(
    AppNotification from,
    AppNotification to, {
    int unreadDelta = 0,
  }) {
    if (!mounted) return;
    setState(() {
      _items = [for (final item in _items) item.id == from.id ? to : item];
      _setUnread(_unread + unreadDelta);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: SafeArea(child: _header()),
      ),
      body: RefreshIndicator(
        color: _accent,
        backgroundColor: _card,
        onRefresh: _reload,
        child: _body(),
      ),
    );
  }

  Widget _header() {
    final subtitle = _page == 0
        ? ''
        : _unread == 0
        ? 'All caught up'
        : '$_unread new notification${_unread == 1 ? '' : 's'}';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Row(
        children: [
          const CustomBackButton(),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Notifications',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      color: _accent.withValues(alpha: 0.85),
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_unread > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                'Mark all read',
                style: GoogleFonts.inter(
                  color: _accent,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body() {
    if (_items.isEmpty) {
      if (_loading || (_page == 0 && !_failed)) {
        return const Center(child: CircularProgressIndicator(color: _accent));
      }
      return _message(
        icon: _failed
            ? Icons.wifi_off_rounded
            : Icons.notifications_none_rounded,
        title: _failed
            ? 'Couldn\'t load notifications'
            : 'No notifications yet',
        detail: _failed
            ? 'Check your connection and try again.'
            : 'Registrations, reminders, results and orders will show up here.',
        action: _failed ? _reload : null,
      );
    }

    final sections = groupNotifications(_items, DateTime.now());
    return ListView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      children: [
        for (final section in sections) ...[
          Text(
            section.label,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(16.r),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < section.items.length; i++)
                  _tile(section.items[i], last: i == section.items.length - 1),
              ],
            ),
          ),
          SizedBox(height: 24.h),
        ],
        if (_hasMore)
          Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Center(
              child: _failed
                  ? TextButton(
                      onPressed: () {
                        setState(() => _failed = false);
                        _loadNextPage();
                      },
                      child: const Text('Load more'),
                    )
                  : const CircularProgressIndicator(color: _accent),
            ),
          ),
      ],
    );
  }

  Widget _tile(AppNotification item, {required bool last}) {
    final style = _NotificationStyle.of(item.kind);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _delete(item),
      background: Container(
        color: const Color(0xFFFF2D55),
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: InkWell(
        onTap: () => _open(item),
        child: Container(
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(style.icon, color: style.color, size: 22.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.title.isNotEmpty)
                      Text(
                        item.title,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: item.isRead
                              ? FontWeight.w600
                              : FontWeight.w700,
                        ),
                      ),
                    if (item.body.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        item.body,
                        style: GoogleFonts.inter(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 13.sp,
                          height: 1.35,
                        ),
                      ),
                    ],
                    SizedBox(height: 6.h),
                    Text(
                      notificationAge(item.createdAt, DateTime.now()),
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (!item.isRead) ...[
                SizedBox(width: 12.w),
                Padding(
                  padding: EdgeInsets.only(top: 6.h),
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: _accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _message({
    required IconData icon,
    required String title,
    required String detail,
    VoidCallback? action,
  }) {
    // A scrollable child keeps pull-to-refresh working on an empty list.
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 120.h),
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.35), size: 56.sp),
        SizedBox(height: 16.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          detail,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 13.sp,
            height: 1.4,
          ),
        ),
        if (action != null) ...[
          SizedBox(height: 20.h),
          Center(
            child: TextButton(
              onPressed: action,
              child: const Text('Try again'),
            ),
          ),
        ],
      ],
    );
  }
}

final class _NotificationStyle {
  const _NotificationStyle(this.icon, this.color);

  final IconData icon;
  final Color color;

  static _NotificationStyle of(String kind) => switch (kind) {
    'event_registration' || 'new_registration' => const _NotificationStyle(
      Icons.how_to_reg_rounded,
      Color(0xFF266FEF),
    ),
    'event_reminder' => const _NotificationStyle(
      Icons.alarm_rounded,
      Color(0xFFFF9800),
    ),
    'race_results' => const _NotificationStyle(
      Icons.emoji_events_rounded,
      Color(0xFFFFC107),
    ),
    'certificate_issued' => const _NotificationStyle(
      Icons.workspace_premium_rounded,
      Color(0xFF9C27B0),
    ),
    'shop_order' => const _NotificationStyle(
      Icons.shopping_bag_rounded,
      Color(0xFF26A69A),
    ),
    'withdrawal_update' => const _NotificationStyle(
      Icons.account_balance_wallet_rounded,
      Color(0xFF4CAF50),
    ),
    'organizer_broadcast' => const _NotificationStyle(
      Icons.campaign_rounded,
      Color(0xFF266FEF),
    ),
    _ => const _NotificationStyle(
      Icons.notifications_rounded,
      Color(0xFF266FEF),
    ),
  };
}
