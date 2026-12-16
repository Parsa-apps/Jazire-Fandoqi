/// A rolling window of first submissions. Retries still earn practice credit.
class Practice {
  const Practice._(this._answers);
  static const empty = Practice._('');
  static const capacity = 10;
  final String _answers;

  static Practice restore(String? value) {
    if (value == null ||
        value.length > capacity ||
        value.contains(RegExp('[^01]'))) return empty;
    return Practice._(value);
  }

  String get encoded => _answers;
  int get questions => _answers.length;
  int get correct => '1'.allMatches(_answers).length;
  bool get needsSupport =>
      _answers.endsWith('00') || (questions >= 4 && correct * 2 < questions);

  Practice add(bool success) {
    final next = _answers + (success ? '1' : '0');
    return Practice._(next.length > capacity ? next.substring(1) : next);
  }

  int options(int ageDefault) {
    if (needsSupport) return 2;
    if (_answers.endsWith('111')) return (ageDefault + 1).clamp(2, 4);
    return ageDefault;
  }
}
