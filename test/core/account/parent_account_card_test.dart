import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jazireh_fandoghi/features/parent/widgets/parent_account_card.dart';

void main() {
  testWidgets('adult login, signup and recovery fit a narrow screen',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    const secure = MethodChannel('kudake_iran/secure_store');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(secure, (_) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(secure, null));
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: Directionality(
      textDirection: TextDirection.rtl, child: Scaffold(
        body: SingleChildScrollView(child: ParentAccountCard()),
      ),
    )));
    expect(find.text('حساب آنلاین والدین'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('حساب آنلاین والدین'));
    await tester.pumpAndSettle();
    expect(find.text('ورود به حساب'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.tap(find.text('ساخت حساب'));
    await tester.pumpAndSettle();
    expect(find.text('ساخت حساب و ارسال ایمیل تأیید'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.byType(CheckboxListTile), findsOneWidget);
    await tester.tap(find.text('بازیابی رمز'));
    await tester.pumpAndSettle();
    expect(find.text('ارسال لینک بازیابی'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
