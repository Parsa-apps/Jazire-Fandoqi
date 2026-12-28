import 'package:flutter_test/flutter_test.dart';

import 'package:jazireh_fandoghi/core/ai_system.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/data/datasources/hive_player_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    GameData.resetForTesting();
  });

  test('daily gift cannot be repeated even from different dialogs', () async {
    await HivePlayerStore.writeSnapshot(GameData.exportChildProgress());
    await GameData.reload();
    expect(GameData.claimDailyGift(rewardCoins: 75, rewardStars: 15), isTrue);
    for (var i = 0; i < 20; i++) {
      expect(GameData.claimDailyGift(rewardCoins: 99, rewardStars: 19), isFalse);
    }
    expect(GameData.coins, 75);
    expect(GameData.stars, 15);
    expect(GameData.canClaimDailyGift, isFalse);
    await GameData.save();
  });

  test('daily gift survives snapshot save and reload', () async {
    await HivePlayerStore.writeSnapshot(GameData.exportChildProgress());
    await GameData.reload();
    expect(GameData.persistenceAvailable, isTrue);
    expect(GameData.claimDailyGift(rewardCoins: 75, rewardStars: 15), isTrue);
    await GameData.save();
    await GameData.reload();
    expect(GameData.canClaimDailyGift, isFalse);
    expect(GameData.claimDailyGift(rewardCoins: 75, rewardStars: 15), isFalse);
    expect(GameData.coins, 75);
    expect(GameData.stars, 15);
  });

  test('daily gift belongs to child and resets only for a later day', () async {
    await HivePlayerStore.writeSnapshot(GameData.exportChildProgress());
    await GameData.reload();
    expect(GameData.claimDailyGift(rewardCoins: 75, rewardStars: 15), isTrue);
    final claimed = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(GameData.canClaimDailyGift, isTrue);
    GameData.importChildProgress(claimed);
    expect(GameData.canClaimDailyGift, isFalse);
    GameData.importChildProgress({...claimed, 'dailyGiftDay': '2999-01-01'});
    expect(GameData.canClaimDailyGift, isFalse);
    GameData.importChildProgress({...claimed, 'dailyGiftDay': '2000-01-01'});
    expect(GameData.claimDailyGift(rewardCoins: 50, rewardStars: 10), isTrue);
    expect(GameData.coins, 125);
    expect(GameData.stars, 25);
    await GameData.save();
  });

  test('invalid gift does not consume eligibility or grant currency', () async {
    await HivePlayerStore.writeSnapshot(GameData.exportChildProgress());
    await GameData.reload();
    expect(GameData.claimDailyGift(rewardCoins: 100, rewardStars: 10), isFalse);
    expect(GameData.claimDailyGift(rewardCoins: 50, rewardStars: 0), isFalse);
    expect(GameData.canClaimDailyGift, isTrue);
    expect(GameData.coins, 0);
    expect(GameData.stars, 0);
  });

  test('daily gift cannot be awarded without persistent storage', () {
    GameData.useMemoryFallback();
    expect(GameData.canClaimDailyGift, isFalse);
    expect(GameData.claimDailyGift(rewardCoins: 75, rewardStars: 15), isFalse);
    expect(GameData.coins, 0);
    expect(GameData.stars, 0);
  });

  test('answer tracking updates missions, skills and success rate', () {
    for (var i = 0; i < 5; i++) {
      GameData.recordAnswer(correct: true, skill: 'alphabet');
    }
    GameData.recordAnswer(correct: false, skill: 'alphabet');

    expect(GameData.totalCorrect, 5);
    expect(GameData.totalWrong, 1);
    expect(GameData.missionValue('questions'), 5);
    expect(GameData.dailyMissions, 1);
    expect(GameData.skills['alphabet'], 6);
    expect(GameData.successRate, closeTo(5 / 6, 0.0001));
  });

  test('stage rewards are idempotent and advance the next stage', () {
    expect(
      GameData.completeStage('stage_1', stageNumber: 1),
      isTrue,
    );
    expect(GameData.currentStage, 2);
    expect(GameData.stars, 3);
    expect(GameData.prizeBoxTokens, 1);

    expect(
      GameData.completeStage('stage_1', stageNumber: 1),
      isFalse,
    );
    expect(GameData.stars, 3);
    expect(GameData.prizeBoxTokens, 1);
  });

  test('time limit reports the remaining play time', () {
    GameData.setTimeLimitMinutes(15);
    GameData.addPlayTime(seconds: 14 * 60 + 59);
    expect(GameData.isDailyLimitReached, isFalse);
    expect(GameData.remainingPlaySeconds, 1);

    GameData.addPlayTime();
    expect(GameData.isDailyLimitReached, isTrue);
    expect(GameData.remainingPlaySeconds, 0);
  });

  test('AI difficulty uses the current success rate', () {
    expect(AI.difficulty(), 1);
    for (var i = 0; i < 9; i++) {
      GameData.recordAnswer(correct: true);
    }
    expect(AI.difficulty(), 3);
    expect(AI.weakSkill(), isNotEmpty);
  });

  // ─────────── فاز ۴۰: جزیره‌سازی ───────────
  test('island decorations cost coins and persist per slot', () {
    GameData.coins = 20;
    expect(GameData.placeDecoration('s0-0', 'palm'), isTrue);
    expect(GameData.coins, 15);
    expect(GameData.islandDecorations['s0-0'], 'palm');

    // همان اسلات دوباره نمی‌شود
    expect(GameData.placeDecoration('s0-0', 'house'), isFalse);
    // بدون سکه کافی
    GameData.coins = 2;
    expect(GameData.placeDecoration('s1-1', 'star'), isFalse);

    GameData.removeDecoration('s0-0');
    expect(GameData.islandDecorations.containsKey('s0-0'), isFalse);
  });

  // ─────────── فاز ۵۲: مأموریت‌های جدید ───────────
  test('math and memory missions progress correctly', () {
    GameData.progressMission('math', amount: 3);
    expect(GameData.isMissionDone('math'), isTrue);
    GameData.progressMission('memory');
    expect(GameData.isMissionDone('memory'), isFalse);
    GameData.progressMission('memory');
    expect(GameData.isMissionDone('memory'), isTrue);
  });

  // ─────────── تنظیم مستقل موسیقی ───────────
  test('music volume defaults to half and stays in its safe range', () {
    expect(GameData.musicVolume, GameData.defaultMusicVolume);
    GameData.setMusicVolume(1.5);
    expect(GameData.musicVolume, 1.0);
    GameData.setMusicVolume(-0.5);
    expect(GameData.musicVolume, 0.0);
  });

  // ─────────── فاز ۷: مقیاس فونت ───────────
  test('textScale clamps to the accessible range', () {
    GameData.setTextScale(2.0);
    expect(GameData.textScale, 1.4);
    GameData.setTextScale(0.5);
    expect(GameData.textScale, 0.85);
  });

  // ─────────── فاز ۱۶: چپ‌دست ───────────
  test('left-handed preference persists', () {
    GameData.setLeftHanded(true);
    expect(GameData.isLeftHanded, isTrue);
  });

  test('alphabet fluency survives export/import and is cleared by resetForTesting', () {
    expect(GameData.recordAlphabetPass('g1-0-0', today: '2026-08-16'), 1);
    expect(GameData.recordAlphabetPass('g1-0-0', today: '2026-08-16'), 2);
    final exported = GameData.exportChildProgress();
    expect(exported.containsKey('alc'), isTrue);
    expect(exported.containsKey('ald'), isTrue);
    expect(exported['alc'], isA<Map>());
    expect((exported['alc'] as Map)['g1-0-0'], 2);

    GameData.resetForTesting();
    expect(GameData.alphabetPassCounts, isEmpty);
    expect(GameData.alphabetLastPassDay, isEmpty);
    expect(GameData.isAlphabetMastered('g1-0-0'), isFalse);

    GameData.resetForTesting();
    GameData.importChildProgress(exported);
    expect(GameData.alphabetPassCount('g1-0-0'), 2);
    expect(GameData.isAlphabetMastered('g1-0-0'), isTrue);
    expect(GameData.alphabetLastPassDay['g1-0-0'], '2026-08-16');
  });

  test('today path stations persist in child export and reset with the child', () {
    GameData.markTodayStation('literacy', today: '2026-08-16');
    GameData.markTodayStation('math', today: '2026-08-16');
    final exported = GameData.exportChildProgress();
    expect(exported['tpd'], containsAll(['literacy', 'math']));
    expect(exported['tpk'], '2026-08-16');

    GameData.resetForTesting();
    expect(GameData.todayPathDone, isEmpty);
    GameData.importChildProgress(exported);
    expect(GameData.isTodayStationDone('literacy', today: '2026-08-16'), isTrue);
    expect(GameData.isTodayStationDone('drawing', today: '2026-08-16'), isFalse);

    GameData.resetChildProgressKeepingParent();
    expect(GameData.todayPathDone, isEmpty);
  });

  test('resetting child progress clears alphabet mastery and keeps classroom mode', () {
    GameData.markAlphabetMastered('g1-0-0');
    GameData.markAlphabetMastered('g1-0-1');
    GameData.setClassroomLightMode(false);
    expect(GameData.isAlphabetMastered('g1-0-0'), isTrue);

    GameData.resetChildProgressKeepingParent();

    expect(GameData.isAlphabetMastered('g1-0-0'), isFalse);
    expect(GameData.isAlphabetMastered('g1-0-1'), isFalse);
    expect(GameData.masteredAlphabetKeys, isEmpty);
    expect(GameData.alphabetPassCounts, isEmpty);
    expect(GameData.classroomLightMode, isFalse);
  });

  // ─────────── فاز ۸۵: استرس ذخیره‌سازی ───────────
  test('500 rapid answers never exceed caps and stay stable', () {
    for (var i = 0; i < 500; i++) {
      GameData.recordAnswer(correct: true, skill: 'counting');
      GameData.addCoins(1);
    }
    expect(GameData.totalCorrect, 500);
    expect(GameData.coins, 500);
    expect(GameData.skills['counting'], 500);
    expect(GameData.level, greaterThanOrEqualTo(5));
  });

  // ─────────── فاز ۲۹: پاداش یک‌بار داستان (ضد farming) ───────────
  test('story reward is granted only once per story', () {
    expect(GameData.hasCompletedStory('helpful_rabbit'), isFalse);
    expect(GameData.markStoryCompleted('helpful_rabbit'), isTrue);
    expect(GameData.hasCompletedStory('helpful_rabbit'), isTrue);
    // بار دوم نباید پاداش بدهد
    expect(GameData.markStoryCompleted('helpful_rabbit'), isFalse);
  });

  // ─────────── کارتون‌ها: علاقه‌مندی‌ها و تماشا ───────────
  test('cartoon favorites and watch history track properly', () {
    expect(GameData.isCartoonFavorite('shekarestan'), isFalse);
    GameData.toggleCartoonFavorite('shekarestan');
    expect(GameData.isCartoonFavorite('shekarestan'), isTrue);
    GameData.toggleCartoonFavorite('shekarestan');
    expect(GameData.isCartoonFavorite('shekarestan'), isFalse);

    GameData.recordCartoonWatched('paw_patrol', durationSeconds: 45);
    expect(GameData.watchedCartoons, contains('paw_patrol'));
    expect(GameData.cartoonWatchSeconds, 45);
  });

  test('app rating reward grants 50 coins once', () {
    expect(GameData.appRated, isFalse);
    final initialCoins = GameData.coins;
    expect(GameData.claimRatingReward(), isTrue);
    expect(GameData.coins, initialCoins + 50);
    expect(GameData.appRated, isTrue);
    // بار دوم نباید پاداش تکراری بدهد
    expect(GameData.claimRatingReward(), isFalse);
  });

  test('coin spending is atomic and the daily mission chest is one-time', () {
    GameData.coins = 60;
    expect(GameData.spendCoins(50), isTrue);
    expect(GameData.coins, 10);
    expect(GameData.spendCoins(20), isFalse);

    GameData.dailyMissions = 3;
    expect(GameData.canClaimDailyMissionChest, isTrue);
    expect(GameData.claimDailyMissionChest(), isTrue);
    expect(GameData.coins, 30);
    expect(GameData.claimDailyMissionChest(), isFalse);
    expect(GameData.coins, 30);
  });
}
