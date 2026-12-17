import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/listening_mark.dart';

void main() {
  setUp(GameData.resetForTesting);
  tearDown(GameData.resetForTesting);
  const story = '/story/story_bear_friendship';
  const position = Duration(milliseconds: 7123);
  test('Checkpoints follow the child and only the recorded page', () {
    final first = ListeningSession(story, page: 1);
    first.update(position);
    final data = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    first.update(const Duration(seconds: 15));
    first.flush();
    expect(ListeningMark.current, isNull);
    GameData.importChildProgress(data);
    expect(ListeningSession(story, page: 1).start(null), position);
    expect(ListeningSession(story).start(null), Duration.zero);
    GameData.importChildProgress({});
    expect(ListeningMark.current, isNull);
  });
  test('Pause saves a short listen and finishing removes it', () {
    final poem = ListeningSession('/poem/rain');
    const short = Duration(milliseconds: 2345);
    poem.update(short);
    expect(ListeningMark.current, isNull);
    poem.flush();
    expect(ListeningMark.current?.position, short);
    ListeningSession('/surah/fatiha').finish();
    expect(ListeningMark.current?.position, short);
    poem.finish();
    poem.flush();
    expect(ListeningMark.current, isNull);
  });
  test('A changed recording never resumes beyond its end', () {
    final session = ListeningSession('/surah/ikhlas');
    session.update(position);
    expect(ListeningMark.current?.position, position);
    expect(session.start(const Duration(seconds: 6)), Duration.zero);
    expect(ListeningMark.current, isNull);
  });
  test('Restored data cannot navigate to arbitrary routes', () {
    for (final value in [
      '',
      '/settings|0|2010',
      '/poem/missing|0|2000',
      '/surah/ikhlas|1|5000',
      '$story|3|1100',
      '$story|0|-1',
      '$story|0|99999999'
    ]) {
      expect(ListeningMark.parse(value), isNull, reason: value);
    }
  });
}
