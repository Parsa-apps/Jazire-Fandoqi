import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/monetization.dart';
import 'package:jazireh_fandoghi/features/stories/family_story_book.dart';
import 'package:jazireh_fandoghi/features/stories/family_story_maker.dart';
import '../support/paywall_test_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('27 original combinations have a beginning, middle, ending and one answer', () {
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
    expect(combinations, hasLength(27));
  });

  late PaywallTestStore store;
  setUp(() { store = PaywallTestStore()..install(); });
  tearDown(() { store.dispose(); });

  testWidgets('direct screen is locked for an unpaid user', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FamilyStoryMakerScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('family_story_generate')), findsNothing);
    expect(find.byKey(const ValueKey('family_story_title')), findsNothing);
    expect(find.textContaining('ویژه خریداران نسخه کامل'), findsOneWidget);
  });

  testWidgets('previous verified owner can create, revocation hides story', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    store.restoreResponse = PaywallTestStore.verifiedPurchase;
    await tester.pumpWidget(const MaterialApp(home: FamilyStoryMakerScreen()));
    await tester.pumpAndSettle();
    final button = find.byKey(const ValueKey('family_story_generate'));
    expect(button, findsOneWidget);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('family_story_title')), findsOneWidget);
    store.restoreResponse = PaywallTestStore.notOwned;
    expect(await Monetization.hasFullVersion(), isFalse);
    await tester.pumpAndSettle();
    expect(button, findsNothing);
    expect(find.byKey(const ValueKey('family_story_title')), findsNothing);
  });
}
