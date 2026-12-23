import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/common_widgets/profile_avatar.dart';
import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

const _background = Color(0xFF061115);
const _card = Color(0xFF101B20);
const _accent = Color(0xFF266FEF);

/// People the user blocked, with a way to unblock each.
class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  final _api = ModerationApi.instance;
  List<BlockedUser>? _users;
  bool _failed = false;
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final users = await _api.blockedUsers();
      if (mounted) setState(() => _users = users);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _unblock(BlockedUser user) async {
    setState(() => _busy.add(user.username));
    try {
      await _api.unblock(user.username);
      if (!mounted) return;
      setState(() => _users = [..._users!]..remove(user));
      ToastUtil.showShortToast('You unblocked ${user.name}.');
    } catch (error) {
      ToastUtil.showShortToast(
        moderationErrorMessage(error, 'Could not unblock ${user.name}.'),
      );
    } finally {
      if (mounted) setState(() => _busy.remove(user.username));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              children: [
                const CustomBackButton(),
                SizedBox(width: 16.w),
                Text(
                  'Blocked users',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: _accent,
        backgroundColor: _card,
        onRefresh: _load,
        child: _body(),
      ),
    );
  }

  Widget _message(String text, {Widget? action}) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.all(32.w),
    children: [
      SizedBox(height: 80.h),
      Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          color: Colors.white.withValues(alpha: 0.7),
          fontSize: 15.sp,
          height: 1.4,
        ),
      ),
      if (action != null) Center(child: action),
    ],
  );

  Widget _body() {
    final users = _users;
    if (users == null) {
      if (!_failed) {
        return const Center(child: CircularProgressIndicator(color: _accent));
      }
      return _message(
        'Couldn\'t load the people you blocked.',
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (users.isEmpty) {
      return _message(
        'You haven\'t blocked anyone. When you block someone, you stop seeing each other\'s posts and comments.',
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      children: [
        Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            children: [
              for (var i = 0; i < users.length; i++)
                _tile(users[i], last: i == users.length - 1),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(BlockedUser user, {required bool last}) {
    return Container(
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
              ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          ProfileAvatar(imageUrl: user.avatar, radius: 20),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (user.username.isNotEmpty)
                  Text(
                    '@${user.username}',
                    style: GoogleFonts.inter(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 12.sp,
                    ),
                  ),
              ],
            ),
          ),
          _busy.contains(user.username)
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : TextButton(
                  onPressed: () => _unblock(user),
                  child: Text(
                    'Unblock',
                    style: GoogleFonts.inter(color: _accent, fontSize: 13.sp),
                  ),
                ),
        ],
      ),
    );
  }
}
