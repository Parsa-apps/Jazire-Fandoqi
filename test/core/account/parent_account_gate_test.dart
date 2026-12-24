import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';
import 'package:jazireh_fandoghi/features/parent/parent_hub.dart';

void main() {
  testWidgets('return-to-account route still begins at the parent PIN gate',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    GameData.resetForTesting();
    GrowthStore.resetForTesting();
    await tester.pumpWidget(const MaterialApp(home: ParentHub(openAccount: true)));
    await tester.pump();
    expect(find.text('مرکز والدین'), findsOneWidget);
    expect(find.text('ورود با پین'), findsOneWidget);
    expect(find.text('حساب آنلاین والدین'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
