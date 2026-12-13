import 'dart:async';

import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:flutter/material.dart';

import '../offline/timing_controller.dart';
import '../offline/timing_session.dart';
import '../widgets/racer_grid_card.dart';
import '../widgets/timing_keypad.dart';

class OfflineRaceScreen extends StatefulWidget {
  const OfflineRaceScreen({super.key, required this.session});

  final TimingSession session;

  @override
  State<OfflineRaceScreen> createState() => _OfflineRaceScreenState();
}

class _OfflineRaceScreenState extends State<OfflineRaceScreen>
    with WidgetsBindingObserver {
  late final TimingController _timing;
  String _query = '';
  bool _showKeypad = false;

  @override
  void initState() {
    super.initState();
    _timing = TimingController(widget.session);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_timing.open());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_timing.sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timing.dispose();
    super.dispose();
  }

  Future<void> _assign(TimingCapture capture, Set<int> finished) async {
    final available = widget.session.runners
        .where((runner) => !finished.contains(runner.id))
        .toList();
    final runner = await showDialog<TimingRunner>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Assign finish to a runner'),
        children: [
          for (final runner in available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, runner),
              child: Text(_label(runner)),
            ),
          if (available.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Text('Every runner already has a finish.'),
            ),
        ],
      ),
    );
    if (mounted && runner != null) {
      await _timing.assign(capture.operationId, runner.id);
    }
  }

  Future<void> _end() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End this race?'),
        content: const Text(
          'The race will end online after saved finishes sync.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End race'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _timing.end();
  }

  String _label(TimingRunner runner) =>
      runner.bib.isEmpty ? runner.name : '${runner.bib} · ${runner.name}';

  Widget _buildHeader(BuildContext context) {
    final textStyle = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.session.eventTitle, style: textStyle.titleMedium),
          Text(
            formatRaceTime(_timing.elapsedMs),
            style: textStyle.headlineLarge,
          ),
          Row(
            children: [
              Expanded(child: Text('Pending sync: ${_timing.pending}')),
              if (_timing.pending > 0)
                TextButton(
                  onPressed: _timing.ending ? null : _timing.sync,
                  child: const Text('Sync now'),
                ),
            ],
          ),
          if (_timing.syncMessage case final message?) Text(message),
          if (_timing.localMessage case final message?) Text(message),
          if (_timing.ended) const Text('Race ended'),
          if (!_timing.ended) ...[
            Row(
              children: [
                FilledButton(
                  onPressed: _timing.canRecord
                      ? () => _timing.record(null)
                      : null,
                  child: const Text('No Bib'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: _timing.canRecord ? _end : null,
                  child: const Text('End race'),
                ),
              ],
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Bib grid')),
                ButtonSegment(value: true, label: Text('Keypad')),
              ],
              selected: {_showKeypad},
              onSelectionChanged: (value) =>
                  setState(() => _showKeypad = value.single),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2196F3),
        brightness: Brightness.dark,
      ),
    ),
    child: Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: 'Race Control',
        onBackTap: () => Navigator.pop(context),
      ),
      body: ListenableBuilder(
        listenable: _timing,
        builder: (context, _) {
          if (_timing.clock == null) {
            final message = _timing.localMessage;
            return Center(
              child: message == null
                  ? const CircularProgressIndicator()
                  : TextButton(onPressed: _timing.open, child: Text(message)),
            );
          }

          final assigned = {
            for (final capture in _timing.captures)
              if (capture.attendeeId != null) capture.attendeeId!: capture,
          };
          final unassigned = _timing.captures.where(
            (capture) => capture.attendeeId == null,
          );
          final runners = widget.session.runners
              .where((runner) => _label(runner).toLowerCase().contains(_query))
              .toList();
          return SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: CustomScrollView(
                    key: ValueKey(_showKeypad),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList.list(
                          children: [
                            for (final capture in unassigned)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'No Bib · ${formatRaceTime(capture.elapsedMs)}',
                                ),
                                trailing: TextButton(
                                  onPressed: _timing.ending
                                      ? null
                                      : () => _assign(
                                          capture,
                                          assigned.keys.toSet(),
                                        ),
                                  child: const Text('Assign'),
                                ),
                              ),
                            const SizedBox(height: 8),
                            if (!_showKeypad || _timing.ended)
                              TextField(
                                onChanged: (text) => setState(
                                  () => _query = text.trim().toLowerCase(),
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Find bib or runner',
                                  prefixIcon: Icon(Icons.search),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (_showKeypad && !_timing.ended)
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverToBoxAdapter(
                            child: TimingKeypad(timing: _timing),
                          ),
                        ),
                      if (!_showKeypad || _timing.ended)
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid.builder(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 130,
                                  mainAxisExtent: 78,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                ),
                            itemCount: runners.length,
                            itemBuilder: (context, index) {
                              final runner = runners[index];
                              final finish = assigned[runner.id];
                              return RacerGridCard(
                                key: ValueKey('race-runner-${runner.id}'),
                                bib: runner.bib.isEmpty ? '—' : runner.bib,
                                name: finish == null
                                    ? runner.name
                                    : formatRaceTime(finish.elapsedMs),
                                status: finish == null
                                    ? RacerStatus.notRecorded
                                    : RacerStatus.finished,
                                onTap: finish == null && _timing.canRecord
                                    ? () => _timing.record(runner.id)
                                    : null,
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
