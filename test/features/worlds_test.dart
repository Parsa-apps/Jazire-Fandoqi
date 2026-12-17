import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/features/island_home/worlds.dart';
import 'package:jazireh_fandoghi/shared/widgets/prize_burst.dart';

void main() {
  setUp(GameData.resetForTesting);
  tearDown(GameData.resetForTesting);
  Future<void> open(WidgetTester tester, VoidCallback map) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: const TextScaler.linear(1.4)),
            child: child!),
        routes: {'/lullabies': (_) => const Scaffold(body: Text('sleep'))},
        home: Scaffold(body: WorldBar(openMap: map))));
    await tester.tap(find.byKey(const ValueKey('worlds')));
    await tester.pumpAndSettle();
  }

  testWidgets('Map opens once from the compact grid', (tester) async {
    var maps = 0;
    await open(tester, () => maps++);
    for (final name in [
      'daily-album',
      'cottage',
      'garden',
      'harbor',
      'stories',
      'story-train',
      'cartoons',
      'lullabies',
      'quran',
      'poems',
      'games-carnival'
    ]) {
      expect(find.byKey(ValueKey('/$name')), findsOneWidget);
    }
    final map = find.byIcon(Icons.map_rounded);
    await tester.ensureVisible(map);
    await tester.pumpAndSettle();
    await tester.tap(map);
    await tester.pumpAndSettle();
    expect(maps, 1);
    expect(find.byType(FandoqiWave), findsOneWidget);
  });
  testWidgets('Parent filters preserve access to lullabies', (tester) async {
    GrowthStore.storiesAllowed = false;
    GrowthStore.cartoonsAllowed = false;
    await open(tester, () {});
    for (final name in ['stories', 'story-train', 'cartoons']) {
      expect(find.byKey(ValueKey('/$name')), findsNothing);
    }
    final sleep = find.byKey(const ValueKey('/lullabies'));
    await tester.ensureVisible(sleep);
    await tester.pumpAndSettle();
    await tester.tap(sleep);
    await tester.pumpAndSettle();
    expect(find.text('sleep'), findsOneWidget);
  });
  testWidgets('Celebration requires a positive award and motion enabled',
      (tester) async {
    Future<void> show(int n, {bool disabled = false}) =>
        tester.pumpWidget(MediaQuery(
            data: MediaQueryData(disableAnimations: disabled),
            child: PrizeBurst(
                stars: n, child: const SizedBox.square(dimension: 64))));
    final burst = find.byType(TweenAnimationBuilder<double>);
    await show(0);
    expect(burst, findsNothing);
    await show(1);
    expect(burst, findsOneWidget);
    await tester.pumpAndSettle();
    await show(1, disabled: true);
    expect(burst, findsNothing);
    GrowthStore.reduceMotion = true;
    await show(1);
    expect(burst, findsNothing);
  });
}
