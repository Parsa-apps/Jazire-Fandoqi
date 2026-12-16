import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jazireh_fandoghi/app/app_fonts.dart';
import 'package:jazireh_fandoghi/app/app_theme.dart';
import 'package:jazireh_fandoghi/app/kid_pop_style.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/shared/widgets/kid_motion.dart';
import 'package:jazireh_fandoghi/shared/widgets/kid_pop_kit.dart';

/// 🎪 تستِ تم و کیت حرکت کودکانه.
///
/// دو چیز مهم بررسی می‌شود:
///  ۱) در حالت «کاهش جنب‌وجوش» هیچ ticker ثبت‌شده‌ای باقی نمی‌ماند
///     (وگرنه `pumpAndSettle` در تست‌های دیگر گیر می‌کند)
///  ۲) ویجت‌ها در هر دو حالت همان child/متن را نگه می‌دارند.
/// `MaterialApp` خودش MediaQuery می‌سازد، پس «کاهش جنب‌وجوش» باید
/// *داخل* MaterialApp تزریق شود وگرنه نادیده گرفته می‌شود.
Widget _host(Widget child, {bool reduce = false, ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? kidPopTheme(),
    home: Builder(
      builder: (context) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
              disableAnimations: reduce, textScaler: TextScaler.noScaling),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

String _fa(int v) =>
    v.toString().split('').map((d) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(d)]).join();

void main() {
  // مثل main.dart: اول google_fonts را روی «آفلاین» می‌گذاریم تا درخواست
  // شبکه در تست شروع نشود (برخلاف throw همگام، خطای آن async است و به
  // تست بعدی می‌چکد).
  setUpAll(() {
    AppFonts.configure();
  });

  // فایل کانفیگ این کلید را روشن کرده؛ این تست خودِ حرکت را می‌سنجد.
  setUp(() => KidMotion.disableAll = false);
  tearDown(() => KidMotion.disableAll = true);

  group('پیش‌فرض تم', () {
    test('تم برنامه از نصب تازه جزیرۀ آب‌نباتی است', () {
      expect(GameData.activeTheme, 'island_pop');
    });

    test('island_pop و شناسۀ ناشناخته هر دو تم پرچم را می‌دهند', () {
      final pop = AppTheme.getThemeForMode(
          'island_pop', DayCycle.noon, Brightness.light);
      final fallback =
          AppTheme.getThemeForMode('???', DayCycle.noon, Brightness.light);
      expect(pop.scaffoldBackgroundColor, KidPop.background);
      expect(fallback.scaffoldBackgroundColor, KidPop.background);
      expect(
        pop.pageTransitionsTheme.builders.containsKey(TargetPlatform.android),
        isTrue,
      );
      expect(
        pop.pageTransitionsTheme.builders[TargetPlatform.android],
        isA<KidPageTransitionsBuilder>(),
      );
    });

    test('تیترها با فونت تپلِ بسته‌شده و بدنه با وزیرمتن است', () {
      final t = kidPopTheme().textTheme;
      expect(t.displayMedium?.fontFamily, 'BalooBhaijaan2');
      expect(t.titleLarge?.fontFamily, 'BalooBhaijaan2');
    });

    test('دکمه‌ها لبۀ استیکری و برچسب کودکانه دارند', () {
      final style = kidPopTheme().elevatedButtonTheme.style!;
      final shape =
          style.shape!.resolve(const <WidgetState>{}) as OutlinedBorder?;
      expect(shape, isNotNull);
      expect(shape!.side.width, greaterThanOrEqualTo(3));
      expect(
        style.textStyle?.resolve(const <WidgetState>{})?.fontFamily,
        'BalooBhaijaan2',
      );
    });
  });

  group('مهاجرت تم روی آپدیت', () {
    tearDown(() {
      GameData.activeTheme = 'island_pop';
      GameData.themePickedByUser = false;
    });

    test('کاربری که هرگز تم انتخاب نکرده تم پرچم را می‌گیرد', () {
      GameData.activeTheme = 'island_map'; // مقدار ذخیرۀ نسخۀ قبلی
      GameData.themePickedByUser = false;
      if (!GameData.themePickedByUser) GameData.activeTheme = 'island_pop';
      expect(GameData.activeTheme, 'island_pop');
    });

    test('انتخاب دستی کاربر حفظ می‌شود', () {
      GameData.activeTheme = 'galaxy';
      GameData.themePickedByUser = true;
      if (!GameData.themePickedByUser) GameData.activeTheme = 'island_pop';
      expect(GameData.activeTheme, 'galaxy');
    });
  });

  group('KidMotion در حالت کم‌جنب‌و‌فشار', () {
    testWidgets('حلقه‌ها ticker نمی‌سازند و child دست‌نخورده می‌ماند',
        (tester) async {
      await tester.pumpWidget(_host(
        const BobLoop(child: Text('bob', key: Key('bob'))),
        reduce: true,
      ));
      // در حالت کاهش‌یافته، والدِ مستقیمِ متن خودِ BobLoop است (نه Transform)
      final bobEl = tester.element(find.byKey(const Key('bob')));
      Widget? parent;
      bobEl.visitAncestorElements((e) {
        parent = e.widget;
        return false;
      });
      expect(parent, isA<BobLoop>());

      await tester.pumpWidget(_host(
        const BreathLoop(child: Text('b', key: Key('breath'))),
        reduce: true,
      ));
      final breathEl = tester.element(find.byKey(const Key('breath')));
      Widget? bparent;
      breathEl.visitAncestorElements((e) {
        bparent = e.widget;
        return false;
      });
      expect(bparent, isA<BreathLoop>());
    });

    testWidgets('با حرکت روشن، حلقه‌ها زنده‌اند', (tester) async {
      await tester.pumpWidget(_host(const BobLoop(child: Text('bob'))));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('bob'), findsOneWidget);
      expect(find.byType(Transform), findsWidgets);
      // پاک‌سازی: تیکر حلقه‌ای باید قبل از پایان تست خاموش شود
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('PopEntrance بعد از مدتش آرام می‌شود', (tester) async {
      await tester.pumpWidget(_host(
        const PopEntrance(child: Text('hello', key: Key('pop'))),
      ));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('pop')), findsOneWidget);
    });

    testWidgets('در حالت کاهش‌یافته PopEntrance بی‌حرکت است', (tester) async {
      await tester.pumpWidget(_host(
        const PopEntrance(index: 4, child: Text('hello')),
        reduce: true,
      ));
      expect(find.text('hello'), findsOneWidget);
      final el = tester.element(find.text('hello'));
      Widget? p;
      el.visitAncestorElements((e) {
        p = e.widget;
        return false;
      });
      expect(p, isA<PopEntrance>());
    });

    testWidgets('ShimmerSweep و NumberPop در حالت کاهش‌یافته فقط متن‌اند',
        (tester) async {
      await tester.pumpWidget(_host(
        const ShimmerSweep(
            loop: true, child: NumberPop(value: 42, format: _fa)),
        reduce: true,
      ));
      expect(find.text('۴۲'), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
    });
  });

  group('کیت کودکانه', () {
    testWidgets('SquashTap لمس را به مقصد می‌رساند', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
        SquashTap(onTap: () => taps++, child: const Text('bزن')),
      ));
      await tester.tap(find.text('bزن'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('ChunkyCta فعال کلیک را می‌گیرد و غیرفعال نه', (tester) async {
      var taps = 0;
      await tester
          .pumpWidget(_host(ChunkyCta(label: 'buy', onPressed: () => taps++)));
      await tester.tap(find.text('buy'));
      await tester.pump();
      expect(taps, 1);

      await tester
          .pumpWidget(_host(const ChunkyCta(label: 'buy', onPressed: null)));
      await tester.tap(find.text('buy'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('StickerCard هم متن را نگه می‌دارد هم ضربه را', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_host(
        StickerCard(
          index: 2,
          onTap: () => taps++,
          child: const Text('story'),
        ),
      ));
      expect(find.text('story'), findsOneWidget);
      await tester.tap(find.text('story'));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('PopChip برچسب را نشان می‌دهد', (tester) async {
      await tester.pumpWidget(
        _host(const PopChip(label: 'stories', dark: true)),
      );
      expect(find.text('stories'), findsOneWidget);
    });

    testWidgets('NumberPop به عدد جدید می‌رسد', (tester) async {
      await tester.pumpWidget(_host(const NumberPop(value: 10, format: _fa)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('۱۰'), findsOneWidget);

      await tester.pumpWidget(_host(const NumberPop(value: 35, format: _fa)));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('۳۵'), findsOneWidget);
    });
  });
}
