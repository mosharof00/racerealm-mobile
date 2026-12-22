typedef SpokenTimingCommand = ({String bib, bool finish});

const _spokenDigits = {
  'zero': '0',
  'one': '1',
  'two': '2',
  'three': '3',
  'four': '4',
  'five': '5',
  'six': '6',
  'seven': '7',
  'eight': '8',
  'nine': '9',
};

final _digits = RegExp(r'^[0-9]+$');

SpokenTimingCommand? _parseCommand(String transcript) {
  final words = transcript
      .trim()
      .toLowerCase()
      .replaceFirst(RegExp(r'[.!?]+$'), '')
      .split(RegExp(r'\s+'));
  if (words.length < 2 || !{'enter', 'tap'}.contains(words.last)) return null;

  final bib = StringBuffer();
  for (final word in words.take(words.length - 1)) {
    final number =
        _spokenDigits[word] ?? (_digits.hasMatch(word) ? word : null);
    if (number == null) return null;
    bib.write(number);
    if (bib.length > 20) return null;
  }
  return (bib: bib.toString(), finish: words.last == 'tap');
}

SpokenTimingCommand? recognizeTimingCommand(List<String> transcripts) {
  if (transcripts.isEmpty) return null;
  final preferred = _parseCommand(transcripts.first);
  if (preferred == null) return null;

  for (final transcript in transcripts.skip(1)) {
    final alternative = _parseCommand(transcript);
    if (alternative != null && alternative != preferred) return null;
  }
  return preferred;
}
