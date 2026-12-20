import 'dart:async';

import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../offline/timing_controller.dart';
import '../offline/timing_session.dart';
import '../offline/timing_plan.dart';
import '../widgets/racer_grid_card.dart';
import '../widgets/timing_keypad.dart';
import 'race_results_screen.dart';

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

  void _showStartCode() {
    final session = widget.session;
    final code = timingCode(session.runKey, session.officialStartMs!);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Race start code'),
        content: SelectableText(code, style: const TextStyle(fontSize: 24)),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Copy code'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _end() async {
    final follower = widget.session.isFollower;
    final label = follower ? 'Finish this phone' : 'End race';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          follower ? 'Finish timing on this phone?' : 'End this race?',
        ),
        content: Text(
          follower
              ? 'This phone will stop recording and notify the lead after it syncs.'
              : 'The race ends online after every timing phone has synced.',
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      if (follower) {
        await _timing.finishStation();
      } else {
        await _timing.end();
      }
    }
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
              if (_timing.needsSync)
                TextButton(
                  onPressed: _timing.ending ? null : _timing.sync,
                  child: const Text('Sync now'),
                ),
            ],
          ),
          if (_timing.syncMessage case final message?) Text(message),
          if (_timing.localMessage case final message?) Text(message),
          if (_timing.duplicates > 0)
            Text(
              '${_timing.duplicates} duplicate finishes saved for review. First synced times are official.',
            ),
          if (_timing.ended)
            Text(
              widget.session.isFollower
                  ? 'Timing phone finished and synced'
                  : 'Race ended',
            ),
          if (_timing.resultsReviewAvailable)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RaceResultsScreen(slug: widget.session.eventSlug),
                  ),
                ),
                child: const Text('Review results'),
              ),
            ),
          if (!_timing.ended && _timing.stopRequestedAtMs != null)
            Text(
              widget.session.isFollower
                  ? 'Timing stopped on this phone. Waiting to sync.'
                  : 'Timing stopped. Waiting for the server to confirm the race ended.',
            ),
          if (!_timing.ended &&
              !widget.session.isFollower &&
              widget.session.prepared &&
              widget.session.deviceCount! > 1)
            Row(
              children: [
                if (_timing.otherPhonesReady case final ready?)
                  Expanded(
                    child: Text(
                      '$ready of ${widget.session.deviceCount! - 1} other phones synced',
                    ),
                  ),
                TextButton(
                  onPressed: _showStartCode,
                  child: const Text('Start code'),
                ),
              ],
            ),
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
                  child: Text(
                    widget.session.isFollower
                        ? 'Finish this phone'
                        : 'End race',
                  ),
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
                            for (final capture in _timing.captures.where(
                              (item) => _timing.assignmentConflicts.contains(
                                item.operationId,
                              ),
                            ))
                              ListTile(
                                title: Text(
                                  'No Bib · ${formatRaceTime(capture.elapsedMs)}',
                                ),
                                subtitle: const Text(
                                  'Choose another runner for this finish.',
                                ),
                                trailing: TextButton(
                                  onPressed: _timing.canAssign
                                      ? () => _timing.clearAssignment(
                                          capture.operationId,
                                        )
                                      : null,
                                  child: const Text('Clear assignment'),
                                ),
                              ),
                            for (final capture in unassigned)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'No Bib · ${formatRaceTime(capture.elapsedMs)}',
                                ),
                                trailing: TextButton(
                                  onPressed: _timing.canAssign
                                      ? () => _assign(
                                          capture,
                                          assigned.keys.toSet(),
                                        )
                                      : null,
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
                                    : formatRaceTime(
                                        finish.officialElapsedMs ??
                                            finish.elapsedMs,
                                      ),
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
