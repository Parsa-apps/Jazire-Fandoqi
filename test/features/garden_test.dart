import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/learning/practice.dart';
import 'package:jazireh_fandoghi/features/garden/garden.dart';
import 'package:jazireh_fandoghi/features/garden/paint.dart';
import 'package:jazireh_fandoghi/features/garden/pattern.dart';

void main() {
  setUp(() {
    GameData.resetForTesting();
    GameData.soundEnabled = false;
  });
  test('generated patterns always have one matching option and distinct motifs',
      () {
    final random = Random(87);
    for (final age in [3, 6, 12]) {
      for (final history in ['', '111', '00', '00111']) {
        for (int i = 0; i < 100; i++) {
          final puzzle =
              PatternPuzzle.generate(random, Practice.restore(history), age);
          expect(puzzle.unit.toSet().length, greaterThan(1));
          expect(puzzle.options.toSet(), hasLength(puzzle.options.length));
          expect(puzzle.options, contains(puzzle.answer));
          expect(puzzle.answer, puzzle.unit[puzzle.gap]);
        }
      }
    }
  });
  test('age sets the initial width and practice adjusts difficulty', () {
    int width(String h, int age) =>
        PatternPuzzle.generate(Random(1), Practice.restore(h), age).unit.length;
    expect(width('', 4), 2);
    expect(width('111', 4), 3);
    expect(width('', 7), 3);
    expect(width('111', 7), 4);
    expect(width('1100', 7), 2);
  });
  testWidgets(
      'a retry counts as one question, daily star once, sibling starts fresh',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GameData.childAge = 7;
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    for (var game = 0; game < 2; game++) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(const MaterialApp(
          home: MediaQuery(
              data: MediaQueryData(
                  size: Size(320, 568),
                  disableAnimations: true,
                  textScaler: TextScaler.linear(1.35)),
              child: GardenGame())));
      for (var i = 1; i <= 5; i++) {
        final answer = tester
            .widget<Wings>(find.descendant(
                of: find.byKey(const ValueKey('guide-tile')),
                matching: find.byType(Wings)))
            .kind;
        if (i == 1) {
          final wrong = Butterfly.values.firstWhere((b) =>
              b != answer && find.byKey(ValueKey(b)).evaluate().isNotEmpty);
          await tap(find.byKey(ValueKey(wrong)));
          expect(find.text('بالای جای خالی را نگاه کن.'), findsOneWidget);
        }
        await tap(find.byKey(ValueKey(answer)));
        await tap(find.text(i == 5 ? 'تماشای باغ من' : 'معمای بعدی'));
      }
      expect(find.text('پنج معما را حل کردی!'), findsOneWidget);
      expect(GameData.stars, 1);
      expect(GameData.practiceFor('patterns').encoded, '01111' * (game + 1));
    }
    final profile = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(GameData.isTodayStationDone('garden'), isFalse);
    expect(GameData.practiceFor('patterns').questions, 0);
    GameData.importChildProgress(profile);
    expect(GameData.isTodayStationDone('garden'), isTrue);
    expect(GameData.practiceFor('patterns').correct, 8);
  });
}
