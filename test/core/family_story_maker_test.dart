import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/monetization.dart';
import 'package:jazireh_fandoghi/features/stories/family_story_book.dart';
import 'package:jazireh_fandoghi/features/stories/family_story_maker.dart';
import '../support/paywall_test_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
      '80 original combinations have a beginning, middle, ending and one answer',
      () {
    final combinations = <String>{};
    for (final hero in StoryHero.values) {
      for (final place in StoryPlace.values) {
        for (final mission in StoryMission.values) {
          final story = FamilyStoryBook.create(hero, place, mission);
          expect(story.pages, hasLength(3));
          expect(story.pages.first, contains(hero.label));
          expect(story.pages.first, contains(place.label));
          expect(story.options.toSet(), hasLength(3));
          expect(story.correctIndex, inInclusiveRange(0, 2));
          expect(story.parentPrompt, isNotEmpty);
          combinations.add(story.pages.join(' '));
        }
      }
    }
    expect(combinations, hasLength(80));
  });

  late PaywallTestStore store;
  setUp(() {
    store = PaywallTestStore()..install();
  });
  tearDown(() {
    store.dispose();
  });

  testWidgets('direct screen is locked for an unpaid user', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FamilyStoryMakerScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('family_story_generate')), findsNothing);
    expect(find.byKey(const ValueKey('family_story_title')), findsNothing);
    expect(find.textContaining('ویژه خریداران نسخه کامل'), findsOneWidget);
  });

  testWidgets('premium puzzle and bedtime work, revoke blocks both',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2500);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    store.restoreResponse = PaywallTestStore.verifiedPurchase;
    await tester.pumpWidget(const MaterialApp(home: FamilyStoryMakerScreen()));
    await tester.pumpAndSettle();
    Future<void> tapKey(String key) async {
      final item = find.byKey(ValueKey(key));
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    await tapKey('family_tab_1');
    await tapKey('family_puzzle_step_2');
    expect(find.text('یه بار دیگه فکر کن :)'), findsOneWidget);
    for (final i in [0, 1, 2]) {
      await tapKey('family_puzzle_step_$i');
    }
    expect(find.byKey(const ValueKey('family_puzzle_done')), findsOneWidget);
    await tapKey('family_puzzle_next');
    expect(find.byKey(const ValueKey('family_puzzle_done')), findsNothing);
    await tapKey('family_tab_2');
    final poem = find.byKey(const ValueKey('family_bedtime_poem'));
    final first = tester.widget<Text>(poem).data;
    await tapKey('family_bedtime_next');
    expect(tester.widget<Text>(poem).data, isNot(first));
    store.restoreResponse = PaywallTestStore.notOwned;
    expect(await Monetization.hasFullVersion(), isFalse);
    await tester.pumpAndSettle();
    expect(poem, findsNothing);
    expect(find.byKey(const ValueKey('family_tab_1')), findsNothing);
  });

  testWidgets('previous verified owner can create, revocation hides story',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    store.restoreResponse = PaywallTestStore.verifiedPurchase;
    await tester.pumpWidget(const MaterialApp(home: FamilyStoryMakerScreen()));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('family_story_generate'));
    await tester.scrollUntilVisible(button, 150);
    expect(button, findsOneWidget);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('family_story_title')), 150);
    expect(find.byKey(const ValueKey('family_story_title')), findsOneWidget);
    store.restoreResponse = PaywallTestStore.notOwned;
    expect(await Monetization.hasFullVersion(), isFalse);
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    expect(find.byKey(const ValueKey('family_story_title')), findsNothing);
  });
}
