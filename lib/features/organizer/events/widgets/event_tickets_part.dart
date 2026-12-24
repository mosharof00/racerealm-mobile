import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/common_widgets/custom_textfield_widget.dart';
import 'package:aarongonzales01/features/organizer/events/event_form_values.dart';
import 'package:aarongonzales01/features/organizer/events/widgets/create_event_helper_widgets.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The tickets step: one card per ticket, with room for up to
/// [maxEventTickets] (early bird, club members, VIP...).
class EventTicketsPart extends StatelessWidget {
  const EventTicketsPart({
    super.key,
    required this.tickets,
    required this.onChanged,
  });

  /// Edited in place; [onChanged] asks the form to rebuild.
  final List<TicketDraft> tickets;
  final VoidCallback onChanged;

  void _add() {
    tickets.add(TicketDraft());
    onChanged();
  }

  void _remove(TicketDraft ticket) {
    if (ticket.sold > 0) {
      ToastUtil.showShortToast(
        'Runners already hold this ticket. Switch "Ticket open" off to stop sales instead.',
      );
      return;
    }
    tickets.remove(ticket);
    ticket.dispose();
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          for (final (index, ticket) in tickets.indexed)
            _TicketCard(
              key: ObjectKey(ticket),
              number: index + 1,
              ticket: ticket,
              onChanged: onChanged,
              onRemove: tickets.length > 1 ? () => _remove(ticket) : null,
            ),
          if (tickets.length < maxEventTickets)
            Center(
              child: OutlinedButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: const Text('Add ticket'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColor.c2196F3,
                  side: const BorderSide(color: AppColor.c2196F3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                ),
              ),
            ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    super.key,
    required this.number,
    required this.ticket,
    required this.onChanged,
    required this.onRemove,
  });

  final int number;
  final TicketDraft ticket;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  Widget _switch(String label, bool value, ValueChanged<bool> onSet) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      buildLabel(label),
      Switch(
        value: value,
        onChanged: (v) {
          onSet(v);
          onChanged();
        },
        activeThumbColor: Colors.white,
        activeTrackColor: AppColor.c2196F3,
        inactiveTrackColor: AppColor.c707171,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final hint = TextStyle(color: Colors.white54, fontSize: 12.sp);
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1B2A),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.sold > 0
                      ? 'Ticket $number · ${ticket.sold} sold'
                      : 'Ticket $number',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15.sp,
                  ),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Remove ticket $number',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, color: Colors.white54),
                ),
            ],
          ),
          buildLabel('Ticket name'),
          CustomTextfieldWidget(
            hintText: number == 1 ? 'General Entry' : 'e.g. Early bird',
            controller: ticket.name,
          ),
          SizedBox(height: 8.h),
          _switch('Free', ticket.free, (v) => ticket.free = v),
          if (!ticket.free) ...[
            buildLabel('Ticket price'),
            CustomTextfieldWidget(
              hintText: '25',
              controller: ticket.price,
              prefixText: '\$ ',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            SizedBox(height: 12.h),
          ],
          buildLabel('Total quantity'),
          buildNumericField(ticket.quantity),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel('Min per person'),
                    buildNumericField(ticket.minPerUser),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildLabel('Max per person'),
                    buildNumericField(ticket.maxPerUser),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          _switch('Ticket open', ticket.open, (v) => ticket.open = v),
          if (!ticket.open)
            Text('Closed: runners see it but cannot join.', style: hint),
          _switch('Access code', ticket.codeOn, (v) => ticket.codeOn = v),
          if (ticket.codeOn) ...[
            CustomTextfieldWidget(
              hintText: 'Code runners enter to join',
              controller: ticket.accessCode,
            ),
            SizedBox(height: 4.h),
            Text(
              "Share this code with the people you invite. Without it they can't join.",
              style: hint,
            ),
          ],
        ],
      ),
    );
  }
}
