import 'package:flutter/material.dart';
import 'support/paywall_test_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:jazireh_fandoghi/core/app_legal.dart';
import 'package:jazireh_fandoghi/core/fandoghi_coach.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/store_listing.dart';
import 'package:jazireh_fandoghi/core/store_vendor.dart';
import 'package:jazireh_fandoghi/features/about/about_screen.dart';
import 'package:jazireh_fandoghi/features/cartoons/cartoon_hub_screen.dart';
import 'package:jazireh_fandoghi/features/gateway/app_gateway_screen.dart';
import 'package:jazireh_fandoghi/features/home/home_screen.dart';
import 'package:jazireh_fandoghi/features/home/widgets/island_map/island_map_tab.dart';

Future<void> _disposeAnimatedTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  FandoghiCoach.cancelSmartHint();
  FandoghiCoach.disablePersistentPresence();
  // Some animation packages use delayed futures that cannot be cancelled.
  // Advance fake time after disposal so those callbacks can finish harmlessly.
  await tester.pump(const Duration(seconds: 6));
}

Future<void> _scrollUntilContactsAreBuilt(WidgetTester tester) async {
  final outerScrollable = find.descendant(
    of: find.byType(ListView).first,
    matching: find.byType(Scrollable),
  ).first;
  final position = tester.state<ScrollableState>(outerScrollable).position;
  final email = find.text(AppLegal.supportEmail);
  final telegram = find.text(AppLegal.telegramHandle);

  for (var attempt = 0;
      attempt < 10 &&
          (email.evaluate().isEmpty || telegram.evaluate().isEmpty);
      attempt++) {
    final nextOffset = (position.pixels + 180)
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
    position.jumpTo(nextOffset);
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpUnpurchasedStore();
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('home opens the living island with four feature shortcuts', (tester) async {
    GameData.resetForTesting();
    GameData.onboardingSeen = true;

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    // دکمهٔ شروع و چهار میان‌برِ اصلیِ صفحهٔ خانه.
    expect(find.text('شروع بازی'), findsOneWidget);
    expect(find.text('کارتون‌ها'), findsOneWidget);
    expect(find.text('قصه‌ها'), findsOneWidget);
    expect(find.text('لالایی'), findsOneWidget);
    expect(find.text('بازی‌ها'), findsOneWidget);

    // لوگو و هویتِ بصری
    expect(find.text('جزیره فندقی'), findsOneWidget);

    // دکمهٔ جداگانهٔ «نقشه ماجراجویی» حذف شده است؛ نقشهٔ کاملِ جزیره با
    // همان دکمهٔ اصلیِ «شروع ماجراجویی» باز می‌شود (هیچ هابی حذف نشده است).
    expect(find.byKey(const ValueKey('living_island_map_chip')), findsNothing);
    expect(find.text('نقشه ماجراجویی'), findsNothing);

    // نوار ناوبری پایینی
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('دستاوردها'), findsOneWidget);
    expect(find.text('کوله‌پشتی'), findsOneWidget);
    expect(find.text('کارنامه'), findsOneWidget);
    expect(find.text('پروفایل'), findsOneWidget);
    // هر مقصد نوار پایین باید نام و نقش دکمهٔ قابل‌دسترس داشته باشد.
    expect(find.bySemanticsLabel('دستاوردها'), findsOneWidget);
    expect(find.bySemanticsLabel('کوله‌پشتی'), findsOneWidget);
    expect(find.bySemanticsLabel('خانه'), findsOneWidget);
    expect(find.bySemanticsLabel('کارنامه'), findsOneWidget);
    expect(find.bySemanticsLabel('پروفایل'), findsOneWidget);

    // کنترل مستقل و همیشه‌در‌دسترس موسیقی
    expect(find.byKey(const Key('music-volume-control')), findsOneWidget);
    expect(find.byKey(const Key('music-volume-slider')), findsOneWidget);
    expect(find.text('صدای موسیقی'), findsOneWidget);

    // مسیرِ خرید دست‌نخورده روی خانهٔ جدید هم دیده می‌شود.
    expect(find.byKey(const ValueKey('full_version_purchase_entry')),
        findsOneWidget);
    expect(find.text('خرید نسخه کامل'), findsOneWidget);
    expect(find.text('نیمه رایگان • بقیه قفل'), findsOneWidget);

    // دکمه‌های شناور کناری (آیکونی، با برچسب دسترس‌پذیری)
    expect(find.bySemanticsLabel('هدیهٔ روزانه'), findsOneWidget);
    expect(find.bySemanticsLabel('کتابخانه'), findsOneWidget);
    expect(find.bySemanticsLabel('تنظیمات والدین'), findsOneWidget);

    await _disposeAnimatedTree(tester);
  });

  for (final screen in <Size>[const Size(360, 800), const Size(412, 915)]) {
    testWidgets('home toolbar centers and spaces every control at ${screen.width}px',
        (tester) async {
      GameData.resetForTesting();
      GameData.onboardingSeen = true;
      tester.view.physicalSize = screen;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: HomeScreen())),
      );
      await tester.pump(const Duration(milliseconds: 250));

      final toolbar = find.byKey(const ValueKey<String>('home-toolbar'));
      final sound = find.byKey(const ValueKey<String>('home-sound-button'));
      expect(toolbar, findsOneWidget);
      expect(find.descendant(of: toolbar, matching: sound), findsOneWidget);
      final circles = <Finder>[
        sound,
        for (final label in <String>[
          'تنظیمات والدین', 'کتابخانه', 'هدیهٔ روزانه', 'نسخه کامل',
        ])
          find.byKey(ValueKey<String>('home-action-$label')),
      ];
      final center = tester.getCenter(sound);
      final buttonSize = tester.getSize(sound);
      for (final circle in circles) {
        expect(circle, findsOneWidget);
        expect(tester.getCenter(circle).dy, closeTo(center.dy, 0.1));
        expect(tester.getSize(circle), buttonSize);
      }
      final allControls = [
        ...circles,
        find.byKey(const ValueKey<String>('home-profile-chip')),
        find.byKey(const ValueKey<String>('home-star-chip')),
      ];
      final rects = allControls.map(tester.getRect).toList()
        ..sort((a, b) => a.left.compareTo(b.left));
      final gap = rects[1].left - rects[0].right;
      expect(gap, greaterThan(0));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].center.dy, closeTo(center.dy, 0.1));
        expect(rects[i].left - rects[i - 1].right, closeTo(gap, 0.1));
      }
      expect(tester.takeException(), isNull);
      await _disposeAnimatedTree(tester);
    });
  }

  testWidgets('the classic island map with all 6 hubs is still reachable',
      (tester) async {
    GameData.resetForTesting();
    GameData.onboardingSeen = true;

    // سطحِ بلندترِ آگاهانه: با این اندازه دکمهٔ اصلیِ «شروع ماجراجویی»
    // از ابتدا در دید است و لمسِ آن پایدار می‌ماند.
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    final startButton = find.text('شروع بازی');
    await tester.ensureVisible(startButton);
    await tester.pump();
    // لمس درست در مرکزِ دکمهٔ شروع انجام می‌شود: اگر فقط یک نقطهٔ خاص از
    // دکمه پاسخ بدهد، کودک در عمل بخشِ بزرگی از آن را لمس‌ناپذیر می‌یابد.
    await tester.tap(startButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // ابتدا ثابت می‌کنیم ناوبری واقعاً انجام شده و خطایی رخ نداده است؛
    // اگر فقط برچسب‌ها بررسی شوند، علتِ واقعیِ شکست پنهان می‌ماند.
    expect(tester.takeException(), isNull);
    expect(find.byType(IslandMapTab), findsOneWidget);

    // حباب خوش‌آمدِ فندقی روی نقشه می‌تواند روی برچسب‌ها بنشیند.
    FandoghiCoach.clear();
    await tester.pump();

    // ۶ هاب اصلی جزیره فندقی — بازطراحیِ خانه آن‌ها را حذف نکرده است.
    expect(find.text('فارسی'), findsOneWidget);
    expect(find.text('ریاضی'), findsOneWidget);
    expect(find.text('حروف'), findsOneWidget);
    expect(find.text('علوم'), findsOneWidget);
    expect(find.text('بازی‌ها'), findsOneWidget);
    expect(find.text('هنر'), findsOneWidget);
    expect(find.text('پروفایل من'), findsOneWidget);

    // برگشت به خانهٔ جدید
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('شروع بازی'), findsOneWidget);
    expect(find.byKey(const ValueKey('living_island_map_chip')), findsNothing);

    await _disposeAnimatedTree(tester);
  });

  testWidgets('gateway opens the island world without overflow', (tester) async {
    GameData.resetForTesting();
    GameData.onboardingSeen = true;

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AppGatewayScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('شروع بازی'), findsOneWidget);
    expect(find.text('کارتون‌ها'), findsOneWidget);
    expect(find.text('قصه‌ها'), findsOneWidget);
    expect(find.text('لالایی'), findsOneWidget);
    expect(find.text('بازی‌ها'), findsOneWidget);

    await _disposeAnimatedTree(tester);
  });

  testWidgets('gateway stays overflow-free on a narrow phone', (tester) async {
    GameData.resetForTesting();
    GameData.onboardingSeen = true;
    GameData.classroomLightMode = false;
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AppGatewayScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);

    await _disposeAnimatedTree(tester);
  });

  testWidgets('cartoon hub screen renders one island platform per cartoon', (tester) async {
    GameData.resetForTesting();

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CartoonHubScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('کارتون‌کده فندقی'), findsOneWidget);

    // First launch has a required parent disclosure. Dismiss it, then the
    // island map with one floating platform per cartoon must be visible.
    final disclosureButton = find.text('مطّلع شدم ✅');
    if (disclosureButton.evaluate().isNotEmpty) {
      await tester.tap(disclosureButton);
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(find.byKey(const ValueKey('cartoon_island_scroll')), findsOneWidget);
    expect(find.byKey(const ValueKey('cartoon_platform_0')), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
    expect(tester.takeException(), isNull);

    await _disposeAnimatedTree(tester);
  });

  testWidgets('about screen on Myket shows the Myket page instead of a website', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AboutScreen(vendorOverride: StoreVendor.myket)),
    );
    expect(find.text(AppLegal.developerName), findsOneWidget);
    expect(find.byKey(const ValueKey('full_version_purchase_entry')),
        findsOneWidget);
    expect(find.text('خرید نسخه کامل'), findsOneWidget);
    expect(find.text('بازیابی خرید نسخهٔ کامل'), findsOneWidget);
    expect(find.text(StoreListing.myketName), findsOneWidget);
    expect(find.text(StoreListing.buttonLabel(StoreVendor.myket)), findsOneWidget);
    expect(find.text(StoreListing.kicker), findsOneWidget);
    expect(find.byKey(const ValueKey('store_page_link')), findsOneWidget);
    expect(find.text(AppLegal.websiteName), findsNothing);
    expect(find.text(AppLegal.websiteAddress), findsNothing);
    expect(find.text('ورود مستقیم به سایت'), findsNothing);
    expect(find.byKey(const ValueKey('parsa_website_address')), findsNothing);
    expect(find.byKey(const ValueKey('parsa_website_link')), findsNothing);

    await _scrollUntilContactsAreBuilt(tester);
    expect(find.text(AppLegal.supportEmail), findsOneWidget);
    expect(find.text(AppLegal.telegramHandle), findsOneWidget);

    await _disposeAnimatedTree(tester);
  });

  testWidgets('about screen on Bazaar shows the Bazaar page instead of a website', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AboutScreen(vendorOverride: StoreVendor.bazaar)),
    );
    expect(find.text(StoreListing.bazaarName), findsOneWidget);
    expect(find.text(StoreListing.buttonLabel(StoreVendor.bazaar)), findsOneWidget);
    expect(find.text(AppLegal.websiteName), findsNothing);
    expect(find.text('ورود مستقیم به سایت'), findsNothing);

    await _disposeAnimatedTree(tester);
  });
}
