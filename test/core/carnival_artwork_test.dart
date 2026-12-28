import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all ten carnival games have distinct bundled artwork', () {
    final path = 'assets/illustrations/carnival';
    final names = <String>[
      'first-letter', 'word-builder', 'counting', 'visual-math',
      'big-small', 'shape-match', 'color-mix', 'number-order',
      'odd-one', 'sort-basket',
    ];
    final manifest = File('pubspec.yaml').readAsStringSync();
    expect(manifest, contains('$path/'));
    final screen = File('lib/features/games/mini_games/games_carnival_screen.dart')
        .readAsStringSync();
    for (final name in names) {
      expect(screen, contains("route: '/mini/$name'"));
      final bytes = File('$path/$name.webp').readAsBytesSync();
      expect(bytes.length, greaterThan(2000));
      expect(String.fromCharCodes(bytes.take(4)), 'RIFF');
      expect(String.fromCharCodes(bytes.skip(8).take(4)), 'WEBP');
    }
    expect(Directory(path).listSync().length, names.length);
  });
}
