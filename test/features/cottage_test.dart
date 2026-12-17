import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/furniture.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/features/cottage/cottage.dart';

const clues = {
  'از کجا آسمان را می‌بینی؟': 'window',
  'کتاب‌های روی قفسه کجا هستند؟': 'books',
  'کدام گیاه به آب نیاز دارد؟': 'flower',
  'کوسن روی مبل را پیدا کن.': 'pillow',
  'اسباب‌بازی روی زمین کجاست؟': 'toy'
};
void main() {
  setUp(() {
    GameData.resetForTesting();
    GameData.soundEnabled = false;
    final old = GrowthStore.shopAllowed, focus = GrowthStore.focusMode;
    GrowthStore.shopAllowed = true;
    GrowthStore.focusMode = false;
    addTearDown(() {
      GrowthStore.shopAllowed = old;
      GrowthStore.focusMode = focus;
    });
  });
  test('two free choices per slot and stable distinct inventory keys', () {
    expect(Furnishing.values.map((f) => f.key).toSet(), hasLength(16));
    for (final z in Zone.values) {
      expect(z.options.where(GameData.ownsFurniture), hasLength(2));
      expect(GameData.placed(z).price, 0);
    }
  });
  test('no overdraft, unconfirmed spend, or charge for an owned item', () {
    const item = Furnishing.robot;
    expect(GameData.furnish(item, confirmSpend: true), isFalse);
    GameData.addCoins(15);
    expect(GameData.furnish(item), isFalse);
    expect(GameData.coins, 15);
    expect(GameData.furnish(item, confirmSpend: true), isTrue);
    expect(GameData.coins, 3);
    expect(GameData.furnish(Furnishing.ball), isTrue);
    expect(GameData.furnish(item), isTrue);
    expect(GameData.coins, 3);
    expect(GameData.ownedItems.where((key) => key == item.key), hasLength(1));
  });
  test('parent rules enforced even when purchase was previewed before lock',
      () {
    GameData.addCoins(15);
    GrowthStore.shopAllowed = false;
    expect(GameData.furnish(Furnishing.sky, confirmSpend: true), isFalse);
    expect(GameData.furnish(Furnishing.peach), isTrue);
    GrowthStore.shopAllowed = true;
    GrowthStore.focusMode = true;
    expect(GameData.furnish(Furnishing.sky, confirmSpend: true), isFalse);
    GameData.todayPlaySeconds = GameData.timeLimitMinutes * 60;
    expect(GameData.furnish(Furnishing.mint), isFalse);
    expect(GameData.completeRoomHunt(), 0);
    expect(GameData.coins, 15);
  });
  test('per-child room, balance and daily marker, including older profiles',
      () {
    expect(GameData.completeRoomHunt(), 6);
    expect(GameData.completeRoomHunt(), 0);
    GameData.furnish(Furnishing.rocket, confirmSpend: true);
    GameData.furnish(Furnishing.lagoon);
    final first = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(GameData.placed(Zone.toy), Furnishing.boat);
    expect(GameData.ownsFurniture(Furnishing.rocket), isFalse);
    expect(GameData.completeRoomHunt(), 6);
    GameData.importChildProgress(first);
    expect(GameData.placed(Zone.toy), Furnishing.rocket);
    expect(GameData.placed(Zone.rug), Furnishing.lagoon);
    expect(GameData.coins, 0);
    expect(GameData.completeRoomHunt(), 0);
    GameData.importChildProgress({'st': <String>[], 'c': 3});
    expect(GameData.placed(Zone.toy), Furnishing.boat);
    expect(GameData.ownsFurniture(Furnishing.rocket), isFalse);
  });
  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(
                size: Size(320, 568),
                disableAnimations: true,
                textScaler: TextScaler.linear(1.3)),
            child: Cottage())));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets(
      'a child earns six coins, previews and cancels, then buys a rocket',
      (t) async {
    await start(t);
    await tap(t, find.byKey(const ValueKey('hunt')));
    for (int i = 0; i < 5; i++) {
      final clue = clues.entries
          .firstWhere((e) => find.text(e.key).evaluate().isNotEmpty);
      if (i == 0) {
        await tap(t, find.text('راهنما'));
        expect(find.text('جای طلایی را لمس کن.'), findsOneWidget);
      }
      await tap(t, find.byKey(ValueKey('find-${clue.value}')));
    }
    expect(GameData.coins, 6);
    await tap(t, find.text('برگشت به چیدمان'));
    await tap(t, find.byKey(const ValueKey(Zone.toy)));
    final rocket = find.byKey(const ValueKey(Furnishing.rocket));
    await tap(t, rocket);
    expect(GameData.placed(Zone.toy), Furnishing.boat);
    await tap(t, find.text('لغو'));
    expect(GameData.coins, 6);
    await tap(t, rocket);
    await tap(t, find.text('خرید با ۶ سکه'));
    expect(GameData.coins, 0);
    expect(GameData.placed(Zone.toy), Furnishing.rocket);
  });
  testWidgets('no locked items displayed when shop disabled', (t) async {
    GrowthStore.shopAllowed = false;
    await start(t);
    expect(find.byKey(const ValueKey(Furnishing.sky)), findsNothing);
    expect(find.byKey(const ValueKey(Furnishing.peach)), findsOneWidget);
  });
}
