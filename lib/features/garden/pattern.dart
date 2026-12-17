import 'dart:math';
import '../../core/learning/practice.dart';

enum Butterfly {
  sun('نارنجی خال‌دار'),
  ocean('آبی راه‌راه'),
  berry('صورتی قلبی'),
  mint('سبز لوزی‌دار');

  final String label;
  const Butterfly(this.label);
}

/// Two complete rows teach the repeating unit; the third row is the puzzle.
class PatternPuzzle {
  final List<Butterfly> unit, options;
  final int gap;
  Butterfly get answer => unit[gap];
  PatternPuzzle._(this.unit, this.options, this.gap);

  factory PatternPuzzle.generate(Random random, Practice history, int age) {
    final palette = Butterfly.values.toList()..shuffle(random);
    final support = history.needsSupport;
    final fluent = history.encoded.endsWith('111');
    final width = support
        ? 2
        : fluent && age >= 6
            ? 4
            : fluent || age >= 6
                ? 3
                : 2;
    final a = palette[0], b = palette[1], c = palette[2];
    final units = switch (width) {
      2 => [
          [a, b]
        ],
      3 => [
          [a, a, b],
          [a, b, b],
          [a, b, c],
          [a, b, a]
        ],
      _ => [
          [a, b, b, a],
          [a, a, b, c],
          [a, b, c, b],
          [a, b, b, c],
          [a, b, c, palette[3]]
        ],
    };
    final unit = units[random.nextInt(units.length)];
    final gap = width == 2 ? 1 : random.nextInt(width);
    final options = palette.take(width).toList()..shuffle(random);
    return PatternPuzzle._(unit, options, gap);
  }
}
