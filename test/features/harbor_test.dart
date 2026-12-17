import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/features/harbor/art.dart';
import 'package:jazireh_fandoghi/features/harbor/cargo.dart';
import 'package:jazireh_fandoghi/features/harbor/harbor.dart';

class TestVoice extends Fake implements AudioPlayer {
  final files = <String>[];
  bool fail = false;
  int stops = 0;
  @override
  Future<void> stop() async {
    stops++;
  }

  @override
  Future<void> dispose() async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> play() async {
    if (fail) throw StateError('audio unavailable');
  }

  @override
  Future<Duration?> setAsset(String assetPath,
      {String? package,
      bool preload = true,
      Duration? initialPosition,
      dynamic tag}) async {
    files.add(assetPath);
    return Duration.zero;
  }
}

void main() {
  setUp(() {
    GameData.resetForTesting();
    GameData.soundEnabled = false;
    final old = GrowthStore.colorBlindMode;
    GrowthStore.colorBlindMode = false;
    addTearDown(() => GrowthStore.colorBlindMode = old);
  });
  test('all 22 prompts have distinct bundled audio', () {
    final assets = {
      for (final c in [...Cargo.colors, ...Cargo.shapes]) c.voice
    };
    expect(assets, hasLength(22));
    for (final path in assets) {
      expect(File(path).lengthSync(), greaterThan(1000));
    }
  });
  test('every order is playable with unique tiles, including supported rounds',
      () {
    for (final trip in Voyage.values) {
      for (var seed = 0; seed < 100; seed++) {
        final deck = ManifestDeck(trip, Random(seed));
        for (var r = 0; r < 5; r++) {
          for (final support in [true, false]) {
            final x = deck.deal(r, support: support);
            expect(x.choices.toSet(), hasLength(x.choices.length));
            expect(x.order.toSet(), hasLength(x.order.length));
            expect(x.choices, containsAll(x.order));
            expect(x.order, hasLength(support ? 1 : [1, 1, 2, 2, 3][r]));
          }
        }
      }
    }
  });
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Widget app([TestVoice? voice]) => MaterialApp(
      home: MediaQuery(
          data: const MediaQueryData(
              size: Size(320, 568),
              disableAnimations: true,
              textScaler: TextScaler.linear(1.25)),
          child: Harbor(makePlayer: voice == null ? null : () => voice)));
  testWidgets('all cargo tiles rasterize at phone scale', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: RepaintBoundary(
                key: key,
                child: Wrap(children: [
                  for (final item in [...Cargo.colors, ...Cargo.shapes])
                    CargoIcon(item, size: 82.68)
                ])))));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.4);
      expect(image.width, greaterThan(0));
      image.dispose();
    });
  });
  testWidgets('muted full voyage, retry, replay and once per day credit',
      (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(app());
    for (var game = 0; game < 2; game++) {
      await tap(t, find.byKey(const ValueKey(Voyage.mixed)));
      for (var r = 0; r < 5; r++) {
        final icons = t.widgetList<CargoIcon>(find.byType(CargoIcon)).toList();
        final count = [1, 1, 2, 2, 3][r];
        final order = icons.take(count).map((w) => w.item.id).toList();
        if (r == 0) {
          final wrong =
              icons.firstWhere((w) => w.item.id != order.first).item.id;
          await tap(t, find.byKey(ValueKey(wrong)));
          await tap(t, find.byKey(ValueKey(wrong)));
        }
        for (final id in order) {
          await tap(t, find.byKey(ValueKey(id)));
        }
        await tap(t, find.text(r == 4 ? 'رسیدیم!' : 'حرکت قایق'));
      }
      expect(GameData.stars, 1);
      expect(GameData.practiceFor('sequence').encoded, '01111' * (game + 1));
      await tap(t, find.text('انتخاب سفر بعدی'));
    }
    expect(GameData.skills['sequence'], 12);
  });
  testWidgets('audio replay repeats the cue and failure switches to pictures',
      (t) async {
    final voice = TestVoice();
    await t.pumpWidget(app(voice));
    GameData.soundEnabled = true;
    await tap(t, find.byKey(const ValueKey(Voyage.shapes)));
    expect(voice.files, hasLength(1));
    voice.fail = true;
    await tap(t, find.byTooltip('دوباره گوش کن'));
    expect(voice.files.last, voice.files.first);
    expect(find.text('مثل تصویرها بچین'), findsOneWidget);
    expect(voice.stops, greaterThanOrEqualTo(2));
  });
  testWidgets('color accessibility mode offers only shapes', (t) async {
    GrowthStore.colorBlindMode = true;
    await t.pumpWidget(app());
    expect(find.byKey(const ValueKey(Voyage.shapes)), findsOneWidget);
    expect(find.byKey(const ValueKey(Voyage.colors)), findsNothing);
    expect(find.byKey(const ValueKey(Voyage.mixed)), findsNothing);
  });
}
