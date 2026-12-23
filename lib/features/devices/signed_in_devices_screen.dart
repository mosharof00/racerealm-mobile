import 'package:aarongonzales01/common_widgets/custom_back_button.dart';
import 'package:aarongonzales01/features/devices/signed_in_device.dart';
import 'package:aarongonzales01/helpers/session.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

const _background = Color(0xFF061115);
const _card = Color(0xFF101B20);
const _accent = Color(0xFF266FEF);
const _danger = Color(0xFFFF2D55);

/// Lists where the account is signed in and signs out one or all of them.
class SignedInDevicesScreen extends StatefulWidget {
  const SignedInDevicesScreen({super.key});

  @override
  State<SignedInDevicesScreen> createState() => _SignedInDevicesScreenState();
}

class _SignedInDevicesScreenState extends State<SignedInDevicesScreen> {
  final _api = DevicesApi.instance;
  List<SignedInDevice>? _devices;
  bool _failed = false;
  final Set<int> _busy = {};
  bool _signingOutAll = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final devices = await _api.list();
      if (mounted) setState(() => _devices = devices);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _signOut(SignedInDevice device) async {
    setState(() => _busy.add(device.id));
    try {
      await _api.signOut(device.id);
      if (!mounted) return;
      setState(() => _devices = [..._devices!]..remove(device));
      ToastUtil.showShortToast('Signed out on ${device.name}.');
    } catch (_) {
      ToastUtil.showShortToast('Could not sign out that device.');
    } finally {
      if (mounted) setState(() => _busy.remove(device.id));
    }
  }

  Future<void> _signOutAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _card,
        title: Text(
          'Sign out of all devices?',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'You will be signed out here too and need to sign in again on every device.',
          style: GoogleFonts.inter(color: Colors.white70, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out all', style: TextStyle(color: _danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _signingOutAll = true);
    try {
      await _api.signOutAll();
      Session.end();
    } catch (_) {
      if (mounted) setState(() => _signingOutAll = false);
      ToastUtil.showShortToast('Could not sign out of all devices.');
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
                  'Signed-in devices',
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

  Widget _body() {
    final devices = _devices;
    if (devices == null) {
      if (!_failed) {
        return const Center(child: CircularProgressIndicator(color: _accent));
      }
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(32.w),
        children: [
          SizedBox(height: 80.h),
          Text(
            'Couldn\'t load your devices.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 15.sp),
          ),
          Center(
            child: TextButton(onPressed: _load, child: const Text('Try again')),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      children: [
        Text(
          'These phones and browsers are signed in to your account. Sign out any you don\'t recognise, then change your password.',
          style: GoogleFonts.inter(
            color: Colors.white.withValues(alpha: 0.65),
            fontSize: 13.sp,
            height: 1.4,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            children: [
              for (var i = 0; i < devices.length; i++)
                _tile(devices[i], last: i == devices.length - 1),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        SizedBox(
          width: double.infinity,
          height: 48.h,
          child: OutlinedButton(
            onPressed: _signingOutAll ? null : _signOutAll,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _danger),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            child: _signingOutAll
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: _danger,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Sign out of all devices',
                    style: GoogleFonts.inter(
                      color: _danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _tile(SignedInDevice device, {required bool last}) {
    final lower = device.name.toLowerCase();
    final icon = lower.contains('ios') || lower.contains('iphone')
        ? Icons.phone_iphone_rounded
        : lower.contains('android')
        ? Icons.phone_android_rounded
        : Icons.devices_other_rounded;
    final active = device.isCurrent
        ? 'This device'
        : lastActiveLabel(device.lastActiveAt, DateTime.now());

    return Container(
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
              ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Icon(icon, color: device.isCurrent ? _accent : Colors.white70),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  active,
                  style: GoogleFonts.inter(
                    color: device.isCurrent
                        ? _accent
                        : Colors.white.withValues(alpha: 0.5),
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          if (!device.isCurrent)
            _busy.contains(device.id)
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(
                    onPressed: () => _signOut(device),
                    child: Text(
                      'Sign out',
                      style: GoogleFonts.inter(color: _danger, fontSize: 13.sp),
                    ),
                  ),
        ],
      ),
    );
  }
}
