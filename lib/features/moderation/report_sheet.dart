import 'package:aarongonzales01/features/moderation/moderation_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

const _sheet = Color(0xFF131E30);
const _field = Color(0xFF1A2540);
const _accent = Color(0xFF2196F3);

/// Asks why the user is reporting something and sends it with [onSubmit].
/// Pops `true` once the report is sent.
class ReportSheet extends StatefulWidget {
  const ReportSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onSubmit,
  });

  final String title;
  final String subtitle;
  final Future<void> Function(String reason, String? details) onSubmit;

  /// Shows the sheet; true when a report was sent.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Future<void> Function(String reason, String? details) onSubmit,
  }) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          ReportSheet(title: title, subtitle: subtitle, onSubmit: onSubmit),
    );
    return sent == true;
  }

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  bool get _canSend =>
      !_sending &&
      _reason != null &&
      (!_reason!.needsDetails || _details.text.trim().isNotEmpty);

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_reason!.key, _details.text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = moderationErrorMessage(
          error,
          'Could not send the report. Check your connection and try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = GoogleFonts.inter(color: Colors.white, fontSize: 14.sp);
    final muted = GoogleFonts.inter(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 13.sp,
      height: 1.4,
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Material(
        color: _sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: text.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: _sending
                            ? null
                            : () => Navigator.of(context).pop(false),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  Text(widget.subtitle, style: muted),
                  SizedBox(height: 12.h),
                  RadioGroup<ReportReason>(
                    groupValue: _reason,
                    onChanged: (reason) => setState(() => _reason = reason),
                    child: Column(
                      children: [
                        for (final reason in ReportReason.all)
                          RadioListTile<ReportReason>(
                            value: reason,
                            enabled: !_sending,
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            activeColor: _accent,
                            title: Text(reason.label, style: text),
                          ),
                      ],
                    ),
                  ),
                  if (_reason != null) ...[
                    SizedBox(height: 8.h),
                    TextField(
                      controller: _details,
                      enabled: !_sending,
                      maxLines: 3,
                      maxLength: 1000,
                      onChanged: (_) => setState(() {}),
                      style: text,
                      decoration: InputDecoration(
                        hintText: _reason!.needsDetails
                            ? 'Tell us what is wrong'
                            : 'Add details (optional)',
                        hintStyle: muted,
                        counterStyle: muted.copyWith(fontSize: 11.sp),
                        filled: true,
                        fillColor: _field,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      _error!,
                      style: muted.copyWith(color: const Color(0xFFFF6B6B)),
                    ),
                  ],
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: _canSend ? _send : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        disabledBackgroundColor: _accent.withValues(
                          alpha: 0.35,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        elevation: 0,
                      ),
                      child: _sending
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Send report',
                              style: text.copyWith(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
