import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../model/race_results.dart';
import '../offline/timing_plan_api.dart';
import '../offline/timing_session.dart';

class RaceResultsScreen extends StatefulWidget {
  const RaceResultsScreen({super.key, required this.slug});

  final String slug;

  @override
  State<RaceResultsScreen> createState() => _RaceResultsScreenState();
}

class _RaceResultsScreenState extends State<RaceResultsScreen> {
  RaceResults? _results;
  Map<String, Object>? _pending;
  bool _busy = false;
  String? _error;
  final _search = TextEditingController();
  String _query = '';

  bool get _editable =>
      _results?.published == false && !_busy && _error == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final results = await RaceResults.load(widget.slug);
      if (mounted) {
        setState(() {
          _results = results;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = timingRequestMessage(
            error,
            'Could not load race results. Reconnect and retry.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(Map<String, Object> changes) async {
    if (!_editable) return;
    final results = _results!;
    _pending = {
      ...changes,
      'run_key': results.runKey,
      'revision': results.revision,
      'operation_id': const Uuid().v4(),
    };
    await _retry();
  }

  Future<void> _retry() async {
    if (_busy || _pending == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await RaceResults.save(widget.slug, _pending!);
    } catch (error) {
      if (!mounted) return;
      final status = error is DioException ? error.response?.statusCode : null;
      final unconfirmed =
          status == null || status >= 500 || status == 408 || status == 429;
      if (!unconfirmed) _pending = null;
      setState(() {
        _busy = false;
        _error = timingRequestMessage(
          error,
          unconfirmed
              ? 'Could not confirm this change. Reconnect and retry.'
              : 'Could not save this change. Reload results.',
        );
      });
      return;
    }
    if (mounted) {
      _pending = null;
      await _load();
    }
  }

  Future<void> _reason(String title, Map<String, Object> action) async {
    final change = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => _ResultEditDialog(title: title, action: action),
    );
    if (mounted && change != null) await _save(change);
  }

  Future<void> _correct(RaceStanding runner) async {
    final change = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => _ResultEditDialog(
        title: 'Correct ${runner.label}',
        action: {'action': 'correct', 'attendee_id': runner.id},
        runner: runner,
      ),
    );
    if (mounted && change != null) await _save(change);
  }

  Future<void> _assign(ReviewCapture capture) async {
    final available = _results!.standings
        .where((runner) => runner.canAssign)
        .toList(growable: false);
    final runner = await showDialog<RaceStanding>(
      context: context,
      builder: (_) => _SelectResultsRunner(runners: available),
    );
    if (mounted && runner != null) {
      await _reason('Assign finish to ${runner.label}', {
        'action': 'assign',
        'capture_id': capture.id,
        'attendee_id': runner.id,
      });
    }
  }

  Future<void> _publish() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Publish final results?'),
        content: const Text(
          'The final standings will appear on the event leaderboard. Publishing locks these results.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Publish'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _save({'action': 'publish'});
  }

  Widget _standings(RaceResults results) {
    final rows = results.standings
        .where((runner) => runner.label.toLowerCase().contains(_query))
        .toList(growable: false);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _search,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            decoration: const InputDecoration(
              labelText: 'Find bib or runner',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? const Center(child: Text('No matching runners'))
              : ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final runner = rows[index];
                    return ListTile(
                      leading: Text(
                        runner.rank == null ? '—' : '#${runner.rank}',
                      ),
                      title: Text(runner.label),
                      subtitle: Text(
                        _resultLabel(runner.status, runner.elapsedMs),
                      ),
                      trailing: _editable
                          ? IconButton(
                              tooltip: 'Correct ${runner.label}',
                              onPressed: () => _correct(runner),
                              icon: const Icon(Icons.edit_outlined),
                            )
                          : null,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _captures(RaceResults results) {
    if (results.captures.isEmpty) {
      return const Center(child: Text('All finishes reviewed'));
    }
    final byId = {for (final runner in results.standings) runner.id: runner};
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: results.captures.length,
      itemBuilder: (context, index) {
        final capture = results.captures[index];
        final runner = byId[capture.originalAttendeeId];
        final original = capture.originalElapsedMs;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  capture.duplicate
                      ? 'Duplicate · ${runner?.label ?? 'Runner unavailable'}'
                      : 'No Bib',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Captured ${formatRaceTime(capture.elapsedMs, exact: true)}',
                ),
                if (capture.duplicate && runner?.elapsedMs != null)
                  Text(
                    'Current result ${formatRaceTime(runner!.elapsedMs!, exact: true)}',
                  )
                else if (original != null)
                  Text(
                    'First capture ${formatRaceTime(original, exact: true)}',
                  ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: !_editable
                          ? null
                          : () => _reason(
                              capture.duplicate
                                  ? 'Keep the current result'
                                  : 'Dismiss unassigned finish',
                              {'action': 'dismiss', 'capture_id': capture.id},
                            ),
                      child: Text(
                        capture.duplicate ? 'Keep current' : 'Dismiss',
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed:
                          !_editable || (capture.duplicate && runner == null)
                          ? null
                          : () => capture.duplicate
                                ? _reason('Use the duplicate time', {
                                    'action': 'use_capture',
                                    'capture_id': capture.id,
                                  })
                                : _assign(capture),
                      child: Text(
                        capture.duplicate ? 'Use this time' : 'Assign',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _history(RaceResults results) {
    if (results.history.isEmpty) {
      return const Center(child: Text('No changes recorded'));
    }
    return ListView.builder(
      itemCount: results.history.length,
      itemBuilder: (context, index) {
        final edit = results.history[index];
        final before = edit['before'] as Map<String, dynamic>;
        final after = edit['after'] as Map<String, dynamic>;
        final old = edit['action'] == 'correct'
            ? before
            : before['result'] as Map<String, dynamic>?;
        final updated = edit['action'] == 'correct'
            ? after
            : after['result'] as Map<String, dynamic>?;
        final label = switch (edit['action']) {
          'assign' => 'Assigned No Bib finish',
          'dismiss' => 'Resolved finish without changing the result',
          'use_capture' => 'Used duplicate time',
          'correct' => 'Corrected result',
          _ => 'Published results',
        };
        final metadata = [
          if (updated?['name'] != null) '${updated!['name']}',
          if (old?['race_status'] != null && updated?['race_status'] != null)
            '${_resultLabel(old!['race_status'] as String, old['recorded_time_ms'] as int?)} → ${_resultLabel(updated!['race_status'] as String, updated['recorded_time_ms'] as int?)}',
          if (edit['reason'] != null) '${edit['reason']}',
          if (edit['actor'] != null) '${edit['actor']}',
          if (DateTime.tryParse('${edit['created_at']}') case final date?)
            '${MaterialLocalizations.of(context).formatMediumDate(date.toLocal())} · ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date.toLocal()))}',
        ];
        return ListTile(
          title: Text(label),
          subtitle: Text(metadata.join('\n')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return DefaultTabController(
      length: 3,
      child: Theme(
        data: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2196F3),
            brightness: Brightness.dark,
          ),
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF061115),
          appBar: ProfileAppBar(
            title: 'Race results',
            onBackTap: () => Navigator.pop(context),
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (_busy) const LinearProgressIndicator(),
                if (_error case final error?)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(error),
                        TextButton(
                          onPressed: _busy
                              ? null
                              : (_pending == null ? _load : _retry),
                          child: Text(
                            _pending == null ? 'Reload results' : 'Retry save',
                          ),
                        ),
                      ],
                    ),
                  ),
                if (results != null) ...[
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(results.published ? 'Published' : 'Draft results'),
                        if (!results.published)
                          FilledButton(
                            onPressed: _editable && results.captures.isEmpty
                                ? _publish
                                : null,
                            child: const Text('Publish results'),
                          ),
                      ],
                    ),
                  ),
                  TabBar(
                    tabs: [
                      const Tab(text: 'Standings'),
                      Tab(text: 'Finish review (${results.captures.length})'),
                      const Tab(text: 'History'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _standings(results),
                        _captures(results),
                        _history(results),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _resultLabel(String status, int? time) => switch (status) {
  'finished' when time != null => formatRaceTime(time, exact: true),
  'dnf' => 'Did not finish',
  'dns' => 'Did not start',
  _ => 'No finish time',
};

class _SelectResultsRunner extends StatefulWidget {
  const _SelectResultsRunner({required this.runners});

  final List<RaceStanding> runners;

  @override
  State<_SelectResultsRunner> createState() => _SelectResultsRunnerState();
}

class _SelectResultsRunnerState extends State<_SelectResultsRunner> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final runners = widget.runners
        .where((runner) => runner.label.toLowerCase().contains(_search))
        .toList(growable: false);
    return AlertDialog(
      title: const Text('Assign No Bib finish'),
      content: SizedBox(
        width: 340,
        height: 280,
        child: Column(
          children: [
            TextField(
              onChanged: (text) =>
                  setState(() => _search = text.trim().toLowerCase()),
              decoration: const InputDecoration(
                labelText: 'Find bib or runner',
              ),
            ),
            Expanded(
              child: runners.isEmpty
                  ? const Center(child: Text('No eligible runners match'))
                  : ListView.builder(
                      itemCount: runners.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(runners[index].label),
                        onTap: () => Navigator.pop(context, runners[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _ResultEditDialog extends StatefulWidget {
  const _ResultEditDialog({
    required this.title,
    required this.action,
    this.runner,
  });

  final String title;
  final Map<String, Object> action;
  final RaceStanding? runner;

  @override
  State<_ResultEditDialog> createState() => _ResultEditDialogState();
}

class _ResultEditDialogState extends State<_ResultEditDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  late final _time = TextEditingController(
    text: widget.runner?.elapsedMs == null
        ? ''
        : formatRaceTime(widget.runner!.elapsedMs!, exact: true),
  );
  late String _status = switch (widget.runner?.status) {
    'dnf' => 'dnf',
    'dns' => 'dns',
    _ => 'finished',
  };

  int? _elapsedMs(String value) {
    final match = RegExp(
      r'^(\d{1,7}):([0-5]\d):([0-5]\d)(?:\.(\d{1,3}))?$',
    ).firstMatch(value.trim());
    if (match == null) return null;
    final seconds =
        int.parse(match[1]!) * 3600 +
        int.parse(match[2]!) * 60 +
        int.parse(match[3]!);
    final elapsed =
        seconds * 1000 + int.parse((match[4] ?? '').padRight(3, '0'));
    return elapsed <= 2147483647999 ? elapsed : null;
  }

  @override
  void dispose() {
    _time.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.runner != null) ...[
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Result status'),
                items: const [
                  DropdownMenuItem(value: 'finished', child: Text('Finished')),
                  DropdownMenuItem(value: 'dnf', child: Text('Did not finish')),
                  DropdownMenuItem(value: 'dns', child: Text('Did not start')),
                ],
                onChanged: (status) => setState(() => _status = status!),
              ),
              if (_status == 'finished')
                TextFormField(
                  controller: _time,
                  decoration: const InputDecoration(
                    labelText: 'Time (HH:MM:SS.mmm)',
                  ),
                  validator: (value) => _elapsedMs(value ?? '') == null
                      ? 'Enter a valid race time'
                      : null,
                ),
            ],
            TextFormField(
              controller: _reason,
              maxLength: 300,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Reason'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a reason'
                  : null,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_form.currentState!.validate()) return;
          Navigator.pop(context, <String, Object>{
            ...widget.action,
            'reason': _reason.text.trim(),
            if (widget.runner != null) ...{
              'race_status': _status,
              if (_status == 'finished') 'elapsed_ms': _elapsedMs(_time.text)!,
            },
          });
        },
        child: const Text('Save'),
      ),
    ],
  );
}
