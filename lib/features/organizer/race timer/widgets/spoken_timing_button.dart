import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../offline/spoken_timing_command.dart';

class SpokenTimingButton extends StatefulWidget {
  const SpokenTimingButton({
    super.key,
    required this.enabled,
    required this.submitBib,
  });

  final bool enabled;
  final Future<bool> Function(String bib, {required bool finish}) submitBib;

  @override
  State<SpokenTimingButton> createState() => _SpokenTimingButtonState();
}

class _SpokenTimingButtonState extends State<SpokenTimingButton>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('racerealm/timing_speech');

  int _attempt = 0;
  bool _listening = false;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(SpokenTimingButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_listening) setState(_cancel);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancel();
    super.dispose();
  }

  void _cancel() {
    if (!_listening) return;
    _attempt++;
    _listening = false;
    unawaited(_stopMicrophone());
  }

  Future<void> _stopMicrophone() async {
    try {
      await _channel.invokeMethod<void>('cancel');
    } on PlatformException {
      // Native listeners also have a timeout.
    } on MissingPluginException {
      // Voice input is optional on platforms without the native recognizer.
    }
  }

  Future<void> _listen() async {
    final attempt = ++_attempt;
    setState(() {
      _listening = true;
      _message = null;
    });
    try {
      final transcripts = await _channel.invokeListMethod<String>('listen');
      if (!mounted || attempt != _attempt || !widget.enabled) return;
      if (ModalRoute.of(context)?.isCurrent == false) return;

      final command = recognizeTimingCommand(transcripts ?? const []);
      if (command == null) {
        _message = 'Command unclear. Say each digit, then “enter” or “tap”.';
        return;
      }

      setState(() {
        _listening = false;
        _saving = true;
      });
      final accepted = await widget.submitBib(
        command.bib,
        finish: command.finish,
      );
      if (!mounted) return;
      if (accepted) {
        _message = command.finish
            ? 'Recorded bib ${command.bib}'
            : 'Queued bib ${command.bib}';
      }
    } on PlatformException catch (error) {
      if (!mounted || attempt != _attempt) return;
      _message = switch (error.code) {
        'unavailable' =>
          'On-device English recognition is unavailable. Use the keypad.',
        'permission' =>
          'Allow microphone and speech access in Settings to use voice timing.',
        'no_match' => 'No clear command heard. Try again or use the keypad.',
        _ => 'Voice input stopped. Try again or use the keypad.',
      };
    } on MissingPluginException {
      if (mounted && attempt == _attempt) {
        _message = 'Voice timing is unavailable on this device.';
      }
    } finally {
      if (mounted && attempt == _attempt) {
        setState(() {
          _listening = false;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OutlinedButton.icon(
        onPressed: !widget.enabled || _saving
            ? null
            : _listening
            ? () => setState(_cancel)
            : _listen,
        icon: Icon(_listening ? Icons.mic_off_outlined : Icons.mic_none),
        label: Text(_listening ? 'Cancel listening' : 'Speak bib'),
      ),
      if (_listening || _message != null)
        Semantics(
          liveRegion: true,
          child: Text(
            _listening ? 'Say each digit, then “enter” or “tap”.' : _message!,
          ),
        ),
    ],
  );
}
