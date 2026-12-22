import 'dart:async';

import 'package:aarongonzales01/features/organizer/race timer/offline/spoken_timing_command.dart';
import 'package:aarongonzales01/features/organizer/race timer/widgets/spoken_timing_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('recognizes digits without losing leading zeros', () {
    expect(recognizeTimingCommand([' 123 ENTER. ']), (
      bib: '123',
      finish: false,
    ));
    expect(recognizeTimingCommand(['zero one 23 tap!']), (
      bib: '0123',
      finish: true,
    ));
    expect(recognizeTimingCommand(['one two three tap', '123 tap']), (
      bib: '123',
      finish: true,
    ));
  });

  test('ignores incomplete, extra, and conflicting speech', () {
    for (final transcripts in [
      <String>[],
      ['123'],
      ['tap'],
      ['one too three tap'],
      ['please 123 tap'],
      ['123 tap then enter'],
      ['123 tap 123 tap'],
      ['123456789012345678901 tap'],
      ['no match', '123 tap'],
      ['123 tap', '124 tap'],
      ['123 tap', '123 enter'],
    ]) {
      expect(
        recognizeTimingCommand(transcripts),
        isNull,
        reason: '$transcripts',
      );
    }
  });

  const channel = MethodChannel('racerealm/timing_speech');
  late TestDefaultBinaryMessenger messenger;
  setUp(() {
    messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  Widget screen(List<SpokenTimingCommand> commands, {bool enabled = true}) =>
      MaterialApp(
        home: Scaffold(
          body: SpokenTimingButton(
            enabled: enabled,
            submitBib: (bib, {required finish}) async {
              commands.add((bib: bib, finish: finish));
              return true;
            },
          ),
        ),
      );

  testWidgets('submits one finalized command with no confirmation', (
    tester,
  ) async {
    final commands = <SpokenTimingCommand>[];
    var queue = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'listen');
      return [queue ? '123 enter' : 'one two three tap'];
    });
    await tester.pumpWidget(screen(commands));

    await tester.tap(find.text('Speak bib'));
    await tester.pumpAndSettle();
    expect(commands, [(bib: '123', finish: false)]);
    expect(find.text('Queued bib 123'), findsOneWidget);

    queue = false;
    await tester.tap(find.text('Speak bib'));
    await tester.pumpAndSettle();
    expect(commands.last, (bib: '123', finish: true));
    expect(commands, hasLength(2));
    expect(find.text('Recorded bib 123'), findsOneWidget);
  });

  testWidgets('voice input never submits on ambiguity or permission denial', (
    tester,
  ) async {
    final commands = <SpokenTimingCommand>[];
    var denied = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (denied) throw PlatformException(code: 'permission');
      return ['123 tap', '128 tap'];
    });
    await tester.pumpWidget(screen(commands));
    await tester.tap(find.text('Speak bib'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Command unclear'), findsOneWidget);
    denied = true;
    await tester.tap(find.text('Speak bib'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Allow microphone'), findsOneWidget);
    expect(commands, isEmpty);
  });

  testWidgets('ending timing cancels a pending voice command', (tester) async {
    final commands = <SpokenTimingCommand>[];
    final speech = Completer<List<String>>();
    var cancelled = false;
    messenger.setMockMethodCallHandler(channel, (call) {
      if (call.method == 'listen') return speech.future;
      expect(call.method, 'cancel');
      cancelled = true;
      return Future.value();
    });
    await tester.pumpWidget(screen(commands));
    await tester.tap(find.text('Speak bib'));
    await tester.pump();
    expect(find.text('Cancel listening'), findsOneWidget);

    await tester.pumpWidget(screen(commands, enabled: false));
    expect(cancelled, isTrue);
    speech.complete(['123 tap']);
    await tester.pumpAndSettle();
    expect(commands, isEmpty);
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
  });
}
