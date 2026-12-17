import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/core/learning/today_path.dart';
import 'package:jazireh_fandoghi/features/island_home/widgets/daily_album.dart';

void main() {
  setUp(() {
    GameData.resetForTesting();
    GameData.soundEnabled = false;
    final old = GrowthStore.storiesAllowed;
    GrowthStore.storiesAllowed = true;
    addTearDown(() => GrowthStore.storiesAllowed = old);
  });
  void complete({String? day}) {
    for (final id in TodayPath.stations) {
      GameData.markTodayStation(id, today: day);
    }
  }

  test('seven unique pictures, one reward per completed day, no streak needed',
      () {
    for (var i = 1; i <= 9; i++) {
      final day = '2026-03-${(i * 2).toString().padLeft(2, '0')}';
      expect(TodayPath.claim(today: day), 0);
      complete(day: day);
      expect(TodayPath.claim(today: day), 20);
      expect(TodayPath.claim(today: day), 0);
      expect(TodayPath.countDone(today: day), 4);
    }
    expect(GameData.stars, 180);
    expect(GameData.openedPrizes, hasLength(7));
    final portraits = <String>{};
    for (final id in TodayPath.album) {
      expect(TodayPath.owns(id), isTrue);
      expect(
          portraits
              .add(base64Encode(File(albumPortrait(id)).readAsBytesSync())),
          isTrue);
    }
  });
  test('siblings keep separate pictures and claims', () {
    complete();
    TodayPath.claim();
    final first = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(TodayPath.owns('wink'), isFalse);
    expect(TodayPath.claim(), 0);
    GameData.importChildProgress(first);
    expect(TodayPath.owns('wink'), isTrue);
    expect(TodayPath.claim(), 0);
    expect(GameData.stars, 20);
  });
  test(
      'garden replaces restricted story and changing filter cannot duplicate credit',
      () {
    GrowthStore.storiesAllowed = false;
    for (final id in ['literacy', 'math', 'drawing']) {
      GameData.markTodayStation(id);
    }
    expect(TodayPath.forChild().route, '/garden');
    expect(TodayPath.claim(), 0);
    GameData.markTodayStation('garden');
    expect(TodayPath.forChild().allDone, isTrue);
    expect(TodayPath.claim(), 20);
    GrowthStore.storiesAllowed = true;
    GameData.markTodayStation('story');
    expect(TodayPath.claim(), 0);
  });
  testWidgets('open a lesson and claim on a narrow phone with large text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        routes: {'/alphabet': (_) => const Scaffold(body: Text('lesson'))},
        home: const MediaQuery(
            data: MediaQueryData(
                size: Size(320, 568),
                disableAnimations: true,
                textScaler: TextScaler.linear(1.4)),
            child: DailyAlbum())));
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('mission-literacy')), 150);
    await tester.tap(find.byKey(const ValueKey('mission-literacy')));
    await tester.pumpAndSettle();
    expect(find.text('lesson'), findsOneWidget);
    Navigator.pop(tester.element(find.text('lesson')));
    await tester.pumpAndSettle();
    expect(TodayPath.countDone(), 0);
    complete();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('گرفتن ۲۰ ستاره'));
    await tester.tap(find.text('گرفتن ۲۰ ستاره'));
    await tester.pumpAndSettle();
    expect(GameData.stars, 20);
    expect(find.text('آفرین!'), findsOneWidget);
    Navigator.pop(tester.element(find.text('آفرین!')));
    await tester.pumpAndSettle();
    expect(find.text('گرفتن ۲۰ ستاره'), findsNothing);
  });
}
