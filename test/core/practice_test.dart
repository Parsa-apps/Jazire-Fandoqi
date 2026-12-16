import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/ai_system.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/learning/practice.dart';
import 'package:jazireh_fandoghi/core/learning/today_path.dart';

void main() {
  setUp(GameData.resetForTesting);

  void answer(String skill, bool correct) => GameData.recordAnswer(
      skill: skill, correct: correct, firstSubmission: true);

  test('age baseline, skill isolation, challenge and recovery', () {
    GameData.childAge = 5;
    for (var i = 0; i < 10; i++) {
      answer('alphabet', true);
    }
    expect(AI.optionsFor('alphabet'), 4);
    expect(AI.optionsFor('counting'), 3);
    answer('counting', false);
    answer('counting', false);
    expect(AI.optionsFor('counting'), 2);
    expect(AI.masteryOf('counting'), lessThan(0.5));
    GameData.markTodayStation('literacy');
    expect(TodayPath.forChild().route, '/mini/counting');
    GameData.markTodayStation('math');
    expect(TodayPath.forChild().station, 'drawing');
  });

  test('a retry counts as practice without changing first submission', () {
    answer('math', false);
    GameData.recordAnswer(skill: 'math', correct: true);
    expect(GameData.skills['math'], 2);
    expect(GameData.practiceFor('math').questions, 1);
    expect(GameData.practiceFor('math').correct, 0);
  });

  test('new and legacy profiles never inherit the previous child history', () {
    answer('math', true);
    final first = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(GameData.practiceFor('math').questions, 0);
    answer('math', false);
    GameData.importChildProgress(first);
    expect(GameData.practiceFor('math').correct, 1);
    GameData.importChildProgress(first..remove('practice1'));
    expect(GameData.practiceFor('math').questions, 0);
    expect(GameData.skills['math'], 1);
  });

  test('only ten recent results survive and invalid data is ignored', () {
    var sample = Practice.empty.add(false);
    for (var i = 0; i < 10; i++) {
      sample = sample.add(true);
    }
    expect(sample.questions, 10);
    expect(sample.correct, 10);
    expect(Practice.restore('123').questions, 0);
    expect(Practice.restore('11111111111').questions, 0);
  });
}
