import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jazireh_fandoghi/core/fandoghi_welcome.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/features/splash/fandoghi_intro.dart';

Widget _boot(Widget child) => MaterialApp(
      locale: const Locale('fa'),
      home: child,
    );

void main() {
  setUp(() {
    FandoghiWelcome.reset();
    FandoghiIntro.pending.value = false;
    GameData.childName = '';
  });

  group('پرچم پخش', () {
    test('درخواست نمایش، پرچم را روشن می‌کند و یک‌بار بیشتر نه', () {
      FandoghiIntro.requestIfPending();
      expect(FandoghiIntro.pending.value, isTrue);

      FandoghiIntro.pending.value = false;
      FandoghiWelcome.markShown();
      FandoghiIntro.requestIfPending();
      expect(FandoghiIntro.pending.value, isFalse,
          reason: 'یک‌بار در هر اجرا پخش می‌شود');
    });

    test('متن خوش‌آمد اسم child را دارد و همۀ آن فارسی است', () {
      GameData.childName = 'سارا';
      final text = FandoghiIntro.greeting(GameData.childName);
      expect(text, contains('سارا'));
      expect(text, contains('خوش اومدی'));

      GameData.childName = '   ';
      expect(FandoghiIntro.greeting(GameData.childName),
          contains('قهرمان کوچولو'));
    });
  });

  group('پردۀ ورودی', () {
    testWidgets('فندقی، نوشتهٔ فارسی، دکمهٔ شروع و رد کردن را نشان می‌دهد',
        (tester) async {
      GameData.childName = 'نیلو';
      await tester.pumpWidget(
        _boot(const FandoghiIntroScreen(speak: false)),
      );
      // خط زمان را تا آخر جلو می‌بریم تا نوشته کامل شده باشد
      await tester.pump(const Duration(milliseconds: 3600));
      expect(find.textContaining('نیلو'), findsOneWidget);

      await tester.pump(FandoghiIntro.duration);
      expect(find.byKey(const ValueKey('intro_mascot')), findsOneWidget);
      expect(find.byKey(const ValueKey('intro_skip')), findsOneWidget);
      expect(find.byKey(const ValueKey('intro_go')), findsOneWidget);
      expect(find.textContaining('به جزیرۀ فندقی خوش اومدی!'), findsOneWidget);
    });

    testWidgets('لمس «رد کردن» پرده را می‌بندد و onDone صدا زده می‌شود',
        (tester) async {
      var done = 0;
      await tester.pumpWidget(_boot(FandoghiIntroScreen(
        autoPlay: false,
        speak: false,
        onDone: () => done++,
      )));
      await tester.tap(find.byKey(const ValueKey('intro_skip')));
      await tester.pump();
      expect(done, 1);

      await tester.tap(find.byKey(const ValueKey('intro_go')));
      await tester.pump();
      expect(done, 1, reason: 'بعد از بسته‌شدن، دوباره صدا زده نمی‌شود');
    });

    testWidgets('پایان خطِ زمان، پرده را خودکار می‌بندد', (tester) async {
      var done = 0;
      await tester.pumpWidget(_boot(
        FandoghiIntroScreen(speak: false, onDone: () => done++),
      ));
      await tester.pump(FandoghiIntro.duration + const Duration(milliseconds: 120));
      expect(done, 1);
    });

    testWidgets('وسط تایپ، ایموجی دو‌واحده نیمه‌بریده نمی‌شود', (tester) async {
      GameData.childName = 'نی‌نی 🌰';
      await tester.pumpWidget(_boot(const FandoghiIntroScreen(speak: false)));
      for (var i = 0; i < 70; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('خوش اومدی!'), findsOneWidget);
    });

    testWidgets('با «کاهش جنب‌وجوش» بی‌سکوت و سریع تمام می‌شود', (tester) async {
      var done = 0;
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) => FandoghiIntroScreen(
              speak: false,
              onDone: () => done++,
            ),
          ),
        ),
      ));
      // متن کامل از همان اول
      expect(find.textContaining('به جزیرۀ فندقی خوش اومدی!'), findsOneWidget);
      await tester.pump(FandoghiIntro.reducedHold + const Duration(milliseconds: 60));
      expect(done, 1);
    });

    testWidgets('میزبان، پرده را روی برنامه می‌گذارد و بعد برمی‌دارد',
        (tester) async {
      await tester.pumpWidget(_boot(const FandoghiIntroOverlay(
        child: Scaffold(body: Text('app')),
      )));
      expect(find.text('app'), findsOneWidget);
      expect(find.byType(FandoghiIntroScreen), findsNothing);

      FandoghiIntro.pending.value = true;
      await tester.pump();
      expect(find.byType(FandoghiIntroScreen), findsOneWidget);

      FandoghiIntro.pending.value = false;
      await tester.pump();
      expect(find.byType(FandoghiIntroScreen), findsNothing);
    });
  });
}
