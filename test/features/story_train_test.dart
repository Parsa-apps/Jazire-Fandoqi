import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/features/story_train/journeys.dart';
import 'package:jazireh_fandoghi/features/story_train/story_train.dart';

void main() {
  setUp(() {
    GameData.resetForTesting();
    GameData.soundEnabled = false;
  });
  final trip = journeys.first;
  test('each trip has a local picture and three distinct choices to solve', () {
    expect(journeys.map((j) => j.id).toSet(), hasLength(8));
    for (final j in journeys) {
      expect(File(j.cover).existsSync(), isTrue);
      expect(j.stops, hasLength(3));
      for (final stop in j.stops) {
        expect(stop.answer, isNot(stop.other));
        expect(stop.hint.trim(), isNotEmpty);
      }
    }
  });
  test(
      'a missed stop survives profile changes without leaking to older profiles',
      () {
    GameData.answerTrain(trip.id, 0, false);
    final first = GameData.exportChildProgress();
    GameData.resetChildProgressKeepingParent();
    expect(GameData.trainStep(trip.id), 0);
    GameData.importChildProgress(first);
    expect(GameData.trainStep(trip.id), 1);
    expect(GameData.skills['reading'], 1);
    GameData.importChildProgress({
      'skills': {'logic': 3}
    });
    expect(GameData.skills['reading'], 0);
    expect(GameData.trainStep(trip.id), 0);
  });
  test('out-of-order and duplicate submissions never add credit', () {
    final before = GameData.stars;
    GameData.answerTrain(trip.id, 2, true);
    expect(GameData.trainStep(trip.id), 0);
    for (var i = 0; i < 3; i++) {
      for (final correct in [false, false, true, true]) {
        GameData.answerTrain(trip.id, i, correct);
      }
    }
    expect(GameData.stars, before + 1);
    expect(GameData.skills['reading'], 6);
    expect(GameData.todayPathDone, contains('story'));
  });
  testWidgets('the home ticket respects the parent story filter',
      (tester) async {
    final allowed = GrowthStore.storiesAllowed;
    addTearDown(() => GrowthStore.storiesAllowed = allowed);
    GrowthStore.storiesAllowed = false;
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: TrainTicket(compact: true))));
    await tester.tap(find.byType(TrainTicket));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TrainStation), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });
  testWidgets('resume with a hint, finish and replay without a second star',
      (tester) async {
    final before = GameData.stars;
    Future<void> start() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(MaterialApp(home: TrainRide(trip: trip)));
      await tester.pump();
    }

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await start();
    await tap(trip.stops.first.other);
    for (var run = 0; run < 2; run++) {
      await start();
      if (run == 0) {
        expect(find.textContaining(trip.stops.first.hint), findsOneWidget);
      }
      for (final stop in trip.stops) {
        await tap(stop.answer);
        await tap(stop == trip.stops.last ? 'پایان سفر' : 'ایستگاه بعدی');
      }
      expect(find.text(trip.family), findsOneWidget);
      expect(GameData.trainStep(trip.id), 6);
      expect(GameData.stars, before + 1);
    }
  });
  testWidgets('narrow station with large text and motion disabled',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(
                size: Size(320, 568),
                disableAnimations: true,
                textScaler: TextScaler.linear(1.4)),
            child: TrainStation())));
    await tester.pumpAndSettle();
    expect(find.text(trip.title), findsOneWidget);
  });
}
