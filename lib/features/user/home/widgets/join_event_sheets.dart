import 'package:aarongonzales01/features/user/home/data/promo_quote_api.dart';
import 'package:aarongonzales01/features/user/home/join_event_logic.dart';
import 'package:aarongonzales01/features/user/home/model/slider_event_details_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

const _sheetBackground = Color(0xFF13222E);
const _fieldBackground = Color(0xFF061115);
const _primary = Color(0xFF2490FF);
const _border = Color(0x33FFFFFF);
const _muted = Color(0xFFD5D6D6);

Future<T?> _showDarkSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: _sheetBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 20.h,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
      ),
      child: SafeArea(top: false, child: child),
    ),
  );
}

Widget _sheetTitle(String title, [String? subtitle]) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (subtitle != null) ...[
        SizedBox(height: 6.h),
        Text(
          subtitle,
          style: TextStyle(color: _muted, fontSize: 13.sp),
        ),
      ],
      SizedBox(height: 16.h),
    ],
  );
}

Widget _primaryButton(String label, VoidCallback onPressed) {
  return SizedBox(
    width: double.infinity,
    height: 50.h,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: _primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        elevation: 0,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

InputDecoration _fieldDecoration(String hint) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12.r),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white38),
    filled: true,
    fillColor: _fieldBackground,
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    enabledBorder: border(_border),
    focusedBorder: border(_primary),
    errorBorder: border(Colors.redAccent),
    focusedErrorBorder: border(Colors.redAccent),
  );
}

/// Lets the participant choose between several tickets.
Future<Ticket?> showTicketPicker(BuildContext context, List<Ticket> tickets) {
  return _showDarkSheet<Ticket>(
    context,
    Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sheetTitle('Choose a ticket'),
        for (final ticket in tickets)
          Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Material(
              color: _fieldBackground,
              borderRadius: BorderRadius.circular(12.r),
              child: InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: () => Navigator.of(context).pop(ticket),
                child: Padding(
                  padding: EdgeInsets.all(14.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          ticket.name ?? 'Ticket',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (ticket.accessCodeEnabled ?? false)
                        Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: Icon(
                            Icons.lock_outline,
                            color: _muted,
                            size: 16.sp,
                          ),
                        ),
                      Text(
                        ticketPriceLabel(ticket),
                        style: TextStyle(
                          color: _primary,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Asks for a ticket's access code. The code is checked by the server.
Future<String?> showAccessCodeSheet(BuildContext context, String ticketName) {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  return _showDarkSheet<String>(
    context,
    Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sheetTitle(
            'Access code',
            '$ticketName needs an access code from the organizer.',
          ),
          TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(color: Colors.white),
            decoration: _fieldDecoration('Enter access code'),
            validator: (v) =>
                (v ?? '').trim().isEmpty ? 'Enter the access code' : null,
          ),
          SizedBox(height: 16.h),
          Builder(
            builder: (context) => _primaryButton('Continue', () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(controller.text.trim());
              }
            }),
          ),
        ],
      ),
    ),
  ).whenComplete(controller.dispose);
}

/// What the participant chose on the promo code sheet.
final class PromoChoice {
  const PromoChoice([this.quote]);

  /// The checked code, or null to pay the full price.
  final PromoQuote? quote;
}

/// Offers an optional promo code for a paid ticket. [check] asks the server
/// and throws a readable message when the code does not apply. Returns null
/// if the participant closed the sheet.
Future<PromoChoice?> showPromoCodeSheet(
  BuildContext context, {
  required String ticketName,
  required String priceLabel,
  required Future<PromoQuote> Function(String code) check,
}) {
  return _showDarkSheet<PromoChoice>(
    context,
    _PromoCodeForm(
      ticketName: ticketName,
      priceLabel: priceLabel,
      check: check,
    ),
  );
}

class _PromoCodeForm extends StatefulWidget {
  const _PromoCodeForm({
    required this.ticketName,
    required this.priceLabel,
    required this.check,
  });

  final String ticketName;
  final String priceLabel;
  final Future<PromoQuote> Function(String code) check;

  @override
  State<_PromoCodeForm> createState() => _PromoCodeFormState();
}

class _PromoCodeFormState extends State<_PromoCodeForm> {
  final _controller = TextEditingController();
  PromoQuote? _quote;
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a promo code');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _checking = true;
      _error = null;
      _quote = null;
    });
    try {
      final quote = await widget.check(code);
      if (mounted) setState(() => _quote = quote);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sheetTitle(
          'Have a promo code?',
          '${widget.ticketName} · ${widget.priceLabel}',
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('promo-code-field'),
                controller: _controller,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Colors.white),
                decoration: _fieldDecoration(
                  'Enter promo code',
                ).copyWith(errorText: _error, errorMaxLines: 3),
                onChanged: (_) {
                  if (_quote != null || _error != null) {
                    setState(() {
                      _quote = null;
                      _error = null;
                    });
                  }
                },
                onSubmitted: (_) => _apply(),
              ),
            ),
            SizedBox(width: 10.w),
            SizedBox(
              height: 50.h,
              child: OutlinedButton(
                key: const Key('promo-apply'),
                onPressed: _checking ? null : _apply,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: _primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: _checking
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _primary,
                        ),
                      )
                    : const Text('Apply', style: TextStyle(color: _primary)),
              ),
            ),
          ],
        ),
        if (quote != null) ...[
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.greenAccent, size: 18.sp),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  '${quote.code}: ${quote.summary}',
                  key: const Key('promo-summary'),
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: 18.h),
        _primaryButton(
          quote == null
              ? 'Continue without a code'
              : 'Continue with ${quote.code}',
          () => Navigator.of(context).pop(PromoChoice(quote)),
        ),
      ],
    );
  }
}

/// Collects the organizer's required details. Known profile values are
/// pre-filled and editable. Returns all answers, or null if dismissed.
Future<Map<String, String>?> showAttendeeDetailsSheet(
  BuildContext context, {
  required List<RequiredAttendeeInfo> fields,
  required Map<String, String> prefilled,
}) {
  return _showDarkSheet<Map<String, String>>(
    context,
    _AttendeeDetailsForm(fields: fields, prefilled: prefilled),
  );
}

class _AttendeeDetailsForm extends StatefulWidget {
  const _AttendeeDetailsForm({required this.fields, required this.prefilled});

  final List<RequiredAttendeeInfo> fields;
  final Map<String, String> prefilled;

  @override
  State<_AttendeeDetailsForm> createState() => _AttendeeDetailsFormState();
}

class _AttendeeDetailsFormState extends State<_AttendeeDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final field in widget.fields)
      field.key!: TextEditingController(
        text: widget.prefilled[field.key] ?? '',
      ),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text) ?? DateTime(1995);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Widget _field(RequiredAttendeeInfo field) {
    final controller = _controllers[field.key]!;
    final label = field.label ?? field.key!;
    String? validator(String? v) => validateAttendeeValue(field, v);

    if (field.type == 'select' && (field.options?.isNotEmpty ?? false)) {
      return DropdownButtonFormField<String>(
        initialValue: matchOption(controller.text, field.options),
        dropdownColor: _sheetBackground,
        style: const TextStyle(color: Colors.white),
        decoration: _fieldDecoration(label),
        items: [
          for (final option in field.options!)
            DropdownMenuItem(value: option, child: Text(option)),
        ],
        onChanged: (v) => controller.text = v ?? '',
        validator: validator,
      );
    }

    return TextFormField(
      controller: controller,
      readOnly: field.type == 'date',
      onTap: field.type == 'date' ? () => _pickDate(controller) : null,
      keyboardType: switch (field.type) {
        'email' => TextInputType.emailAddress,
        'phone' => TextInputType.phone,
        'number' => TextInputType.number,
        _ => TextInputType.text,
      },
      style: const TextStyle(color: Colors.white),
      decoration: _fieldDecoration(label).copyWith(
        suffixIcon: field.type == 'date'
            ? const Icon(Icons.calendar_today_outlined, color: _muted)
            : null,
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sheetTitle(
              'Your details',
              'The organizer needs these details to register you.',
            ),
            for (final field in widget.fields) ...[
              Text(
                field.label ?? field.key!,
                style: TextStyle(color: _muted, fontSize: 13.sp),
              ),
              SizedBox(height: 6.h),
              _field(field),
              SizedBox(height: 14.h),
            ],
            _primaryButton('Continue', () {
              if (!_formKey.currentState!.validate()) return;
              Navigator.of(context).pop({
                for (final entry in _controllers.entries)
                  entry.key: entry.value.text.trim(),
              });
            }),
          ],
        ),
      ),
    );
  }
}
