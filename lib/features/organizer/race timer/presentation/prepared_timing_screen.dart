import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:flutter/material.dart';

import '../offline/timing_journal.dart';
import '../offline/timing_plan.dart';
import '../offline/timing_plan_api.dart';

class PreparedTimingScreen extends StatefulWidget {
  const PreparedTimingScreen({super.key, required this.plan});

  final TimingPlan plan;

  @override
  State<PreparedTimingScreen> createState() => _PreparedTimingScreenState();
}

class _PreparedTimingScreenState extends State<PreparedTimingScreen> {
  late TimingPlan _plan = widget.plan;
  final _code = TextEditingController();
  String? _message;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final latest = await downloadTimingPlan(_plan.owner, _plan.eventSlug);
      if (mounted) setState(() => _plan = latest);
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = timingRequestMessage(
            error,
            'Connect to refresh the timing plan.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open() async {
    final tapTime = DateTime.now().millisecondsSinceEpoch;
    if (_busy || currentTimingOwner() != _plan.owner) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final journal = TimingJournal.instance;
      final sessions = await journal.recoverableSessions(_plan.owner);
      final existing = sessions
          .where((session) => session.runKey == _plan.runKey)
          .firstOrNull;
      final saved =
          existing ??
          await journal.openPrepared(
            _plan.open(_code.text, localNowMs: tapTime),
          );
      if (mounted && currentTimingOwner() == _plan.owner) {
        NavigationService.navigateToReplacement(
          Routes.allRecersRecordScreen,
          arguments: saved,
        );
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = timingRequestMessage(
            error,
            'Could not open the saved timing plan.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: ThemeData(colorScheme: const ColorScheme.dark()),
    child: Scaffold(
      backgroundColor: const Color(0xFF061115),
      appBar: ProfileAppBar(
        title: 'Prepared Race',
        onBackTap: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              _plan.eventTitle,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              '${_plan.runners.length} runners saved · ${_plan.isLead ? 'Lead phone' : 'Timing phone'}',
            ),
            const SizedBox(height: 8),
            Text(
              '${_plan.joinedDevices} of ${_plan.deviceCount} timing phones joined',
            ),
            const SizedBox(height: 16),
            Text(
              _plan.isLead
                  ? 'Before leaving coverage, refresh after the other phones download the plan. Share the start code when you start the race.'
                  : 'Enter the start code from the lead phone at the race. Use automatic date and time on both phones.',
            ),
            if (!_plan.isLead && _plan.officialStartMs == null) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _code,
                enabled: !_busy,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Start code'),
              ),
            ],
            if (_message case final message?) ...[
              const SizedBox(height: 12),
              Text(message),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _busy ? null : _open,
              child: Text(
                _plan.isLead ? 'Start prepared race' : 'Join prepared race',
              ),
            ),
            OutlinedButton(
              onPressed: _busy ? null : _refresh,
              child: const Text('Refresh plan online'),
            ),
          ],
        ),
      ),
    ),
  );
}
