import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/fandoghi_coach.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/features/games/mini_games/counting_board.dart';
import 'package:jazireh_fandoghi/features/games/mini_games/counting_fun_game.dart';
import 'package:jazireh_fandoghi/features/games/mini_games/mini_game_models.dart';
import 'package:jazireh_fandoghi/features/games/mini_games/mini_game_scaffold.dart';

void main() {
  setUp(GameData.resetForTesting);
  tearDown(() {
    FandoghiCoach.clear();
    FandoghiCoach.disablePersistentPresence();
  });

  testWidgets('a repeated touch cannot count an object twice', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CountingBoard(objects: ['🍏', '🍏', '🍏'])),
    ));
    for (final index in [2, 2, 0]) {
      await tester.tap(find.byKey(ValueKey('count-$index')));
      await tester.pump();
    }
    expect(find.text('تا اینجا ۲ تا شمردی'), findsOneWidget);
    expect(GameData.practiceFor('counting').questions, 0);
    await tester.tap(find.byKey(const ValueKey('count-1')));
    await tester.pump();
    expect(find.textContaining('همه را شمردی'), findsOneWidget);
  });

  testWidgets('math credit is earned on completion before leaving the game',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: MiniGameScaffold(
        spec: CountingFunGame.spec,
        sceneBuilder: (round) => CountingBoard(objects: round.scene.split(' ')),
        roundFactory: () => [
          MiniGameRound(
              prompt: 'چند تا؟',
              scene: List.filled(9, '🍏').join(' '),
              options: const [
                MiniGameOption('۹', correct: true),
                MiniGameOption('۸')
              ],
              hint: 'بشمار'),
        ],
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(GameData.isTodayStationDone('math'), isFalse);
    await tester.tap(find.text('۹'));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 700));
    expect(GameData.isTodayStationDone('math'), isTrue);
    expect(GameData.practiceFor('counting').correct, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
  });
}
