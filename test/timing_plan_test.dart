import 'package:aarongonzales01/features/organizer/race timer/offline/timing_plan.dart';
import 'package:flutter_test/flutter_test.dart';

const run = '15a0e1c3-09e1-4ed7-b14f-911d26ac50ad';
const before = 1797475200000;

TimingPlan plan(String device, int offset, {int joined = 2}) => TimingPlan(
  owner: 'organizer',
  deviceId: device,
  data: {
    'run_key': run,
    'event_slug': 'sample-5k',
    'event_title': 'Sample 5K',
    'lead_device_id': 'lead',
    'device_count': 2,
    'joined_devices': joined,
    'prepared_at_ms': before,
    'roster': [
      {'id': 1, 'bib_number': '101', 'name': 'Runner'},
    ],
  },
  clockOffsetMs: offset,
  calibratedAtMs: before - offset + 1000,
);

void main() {
  test(
    'the same start code aligns clocks even when their wall times differ',
    () {
      final leader = plan('lead', 1500);
      final follower = plan('follower', -3000);
      final start = leader.open(null, localNowMs: before + 8000);
      final code = timingCode(run, start.officialStartMs!);
      final joined = follower.open(code, localNowMs: before + 16000);

      expect(joined.runKey, start.runKey);
      expect(joined.officialStartMs, start.officialStartMs);
      expect(8000 - (start.startedAtMs - before), 0);
      expect(before + 16000 - joined.startedAtMs, 3500);
      expect(joined.runners.single.bib, '101');
      expect(
        parseTimingCode(run, code.replaceAll('-', '').toLowerCase()),
        start.officialStartMs,
      );
    },
  );

  test(
    'a mistyped code, another race, or a stale clock cannot start timing',
    () {
      final follower = plan('follower', 0);
      final code = timingCode(run, before + 8000);
      final changed = code.endsWith('A') ? 'B' : 'A';
      expect(
        () => parseTimingCode(
          run,
          '${code.substring(0, code.length - 1)}$changed',
        ),
        throwsFormatException,
      );
      expect(
        () => parseTimingCode('different-race', code),
        throwsFormatException,
      );
      expect(
        () => follower.open(
          code,
          localNowMs: before + const Duration(days: 3).inMilliseconds,
        ),
        throwsFormatException,
      );
      expect(
        () => plan('lead', 0, joined: 1).open(null, localNowMs: before + 8000),
        throwsFormatException,
      );
    },
  );
}
