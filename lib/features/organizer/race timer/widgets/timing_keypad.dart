import 'package:flutter/material.dart';

import '../offline/timing_controller.dart';
import '../offline/timing_session.dart';
import 'spoken_timing_button.dart';

class TimingKeypad extends StatefulWidget {
  const TimingKeypad({super.key, required this.timing});

  final TimingController timing;

  @override
  State<TimingKeypad> createState() => _TimingKeypadState();
}

class _TimingKeypadState extends State<TimingKeypad> {
  String _bib = '';
  bool _submitting = false;

  Future<void> _submit({required bool finish}) async {
    if (_submitting) return;
    final bib = _bib;
    if (finish && bib.isEmpty) {
      await widget.timing.recordQueued(all: false);
      return;
    }
    setState(() {
      _submitting = true;
      _bib = '';
    });
    final saved = await widget.timing.submitBib(bib, finish: finish);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (!saved && _bib.isEmpty) _bib = bib;
    });
  }

  @override
  Widget build(BuildContext context) {
    final timing = widget.timing;
    final textStyle = Theme.of(context).textTheme;
    final runners = {
      for (final runner in timing.session.runners) runner.id: runner,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _bib.isEmpty ? 'Enter bib' : _bib,
                style: textStyle.titleLarge,
              ),
            ),
            IconButton(
              onPressed: timing.canRecord && _bib.isNotEmpty
                  ? () => setState(
                      () => _bib = _bib.substring(0, _bib.length - 1),
                    )
                  : null,
              tooltip: 'Delete last digit',
              icon: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SpokenTimingButton(
          enabled: timing.canRecord,
          submitBib: timing.submitBib,
        ),
        GridView.count(
          crossAxisCount: 3,
          mainAxisExtent: 46,
          mainAxisSpacing: 4,
          crossAxisSpacing: 8,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final digit in '123456789'.split('')) _number(digit),
            TextButton(
              onPressed: timing.canRecord && _bib.isNotEmpty
                  ? () => setState(() => _bib = '')
                  : null,
              child: const Text('Clear'),
            ),
            _number('0'),
            FilledButton.tonal(
              onPressed: timing.canRecord && !_submitting && _bib.isNotEmpty
                  ? () => _submit(finish: false)
                  : null,
              child: const Text('Enter'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF268442),
          ),
          onPressed:
              timing.canRecord &&
                  !_submitting &&
                  (_bib.isNotEmpty || timing.queue.isNotEmpty)
              ? () => _submit(finish: true)
              : null,
          child: Text(
            _bib.isEmpty ? 'Record next finish' : 'Record bib finish',
          ),
        ),
        if (timing.queue.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Queued bibs (${timing.queue.length})',
            style: textStyle.titleMedium,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final id in timing.queue)
                InputChip(
                  label: Text(runners[id]!.bib),
                  deleteButtonTooltipMessage: 'Remove bib ${runners[id]!.bib}',
                  onDeleted: timing.canRecord
                      ? () => timing.removeQueued(id)
                      : null,
                ),
            ],
          ),
        ],
        if (timing.queue.length > 1)
          OutlinedButton(
            onPressed: timing.canRecord && !_submitting && _bib.isEmpty
                ? () => timing.recordQueued(all: true)
                : null,
            child: const Text('Record same time'),
          ),
        if (timing.captures.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Recent finishes', style: textStyle.titleMedium),
          for (final capture in timing.captures.reversed.take(5))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(runners[capture.attendeeId]?.name ?? 'No Bib'),
              subtitle: switch (runners[capture.attendeeId]) {
                final runner? => Text('Bib ${runner.bib}'),
                null => null,
              },
              trailing: Text(formatRaceTime(capture.elapsedMs)),
            ),
        ],
      ],
    );
  }

  Widget _number(String digit) => OutlinedButton(
    key: ValueKey('timing-digit-$digit'),
    onPressed: widget.timing.canRecord && _bib.length < 20
        ? () => setState(() => _bib += digit)
        : null,
    child: Text(digit),
  );
}
