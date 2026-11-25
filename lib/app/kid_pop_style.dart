import 'package:flutter/material.dart';

import 'app_fonts.dart';

/// ══════════════════════════════════════════════════════════════════════════
/// 🍭 KID POP — تم پرچم کودکانهٔ «جزیره فندقی»
///
/// هدف: قوی‌ترین ظاهر کودکانه‌ای که روی گوشی میان‌رده هم روان باشد —
/// بدون بلور، بدون تصویر سنگین؛ فقط رنگ سیر، گوشۀ تُپل، حاشیۀ ضخیم
/// (استیکر) و سایۀ سخت سه‌بعدی.
///
/// ساختار:
///   • [KidPop]      پالت، لبه‌ها، سایه و تایپوگرافی
///   • [kidPopTheme] ساخت ThemeData کامل (تم `island_pop`)
///   • [KidPageTransitionsBuilder] پرش فنریِ صفحات
/// ══════════════════════════════════════════════════════════════════════════
class KidPop {
  // ── پالت اصلی ──
  static const grape = Color(0xFF6C5CE7); // اکشن اصلی
  static const grapeDark = Color(0xFF4834D4);
  static const sky = Color(0xFF22C1F0);
  static const skyDark = Color(0xFF0E93BC);
  static const mint = Color(0xFF2BD9A8);
  static const mintDark = Color(0xFF12996F);
  static const mango = Color(0xFFFFB020);
  static const mangoDark = Color(0xFFC47C05);
  static const berry = Color(0xFFFF5C8A);
  static const berryDark = Color(0xFFC72F5D);
  static const coral = Color(0xFFFF7A50);
  static const coralDark = Color(0xFFC6502B);

  static const ink = Color(0xFF22304C); // متن روی سطح روشن
  static const inkSoft = Color(0xFF5C6B87);
  static const cream = Color(0xFFFFFDF6); // سطح کارت
  static const background = Color(0xFFEAF6FF); // آسمان آب‌نباتی
  static const backgroundWarm = Color(0xFFFFF6E8);

  /// رنگ‌های چرخشی دُنگ‌ها/کارت‌ها — برای یکدست‌شدن شبکهٔ آیتم‌ها.
  static const List<Color> candy = <Color>[
    grape,
    mango,
    mint,
    berry,
    sky,
    coral,
  ];

  static const List<Color> candyDark = <Color>[
    grapeDark,
    mangoDark,
    mintDark,
    berryDark,
    skyDark,
    coralDark,
  ];

  static Color accentAt(int index) => candy[index.abs() % candy.length];
  static Color accentEdgeAt(int index) => candyDark[index.abs() % candyDark.length];

  /// لبۀ تیره برای حاشیه و سایۀ سخت.
  static Color edge(Color c) => Color.lerp(c, const Color(0xFF1A1030), 0.30)!;
  static Color tint(Color c, [double a = 0.14]) => Color.lerp(c, Colors.white, a)!;

  /// 🧱 سایۀ «تپل»: خطِ سخت زیر دکمه/کارت (سبک Duolingo / Toca Boca).
  /// فقط BoxShadow بی‌بلور = هزینهٔ رندر ناچیز روی گوشی پایین‌رده.
  static List<BoxShadow> chunky(Color c, {double depth = 6, bool soft = false}) =>
      <BoxShadow>[
        BoxShadow(color: edge(c), offset: Offset(0, depth), blurRadius: 0),
        if (soft)
          BoxShadow(
            color: ink.withOpacity(0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
      ];

  /// حاشیۀ استیکری: خط ضخیم هم‌خانوادهٔ رنگ.
  static RoundedRectangleBorder sticker(
    Color c, {
    double radius = 26,
    double width = 4,
  }) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: edge(c), width: width),
      );

  /// پس‌زمینۀ آسمانِ آب‌نباتی (سه‌رنگ، بدون انیمیشن).
  static const LinearGradient skyWash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xFFDDF3FF), Color(0xFFEAF6FF), Color(0xFFFFF6E8)],
  );

  static LinearGradient burst(Color c) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[tint(c, 0.18), c],
      );

  // ── تایپوگرافی ──
  /// تیترها و برچسب‌ها با فونت تپلِ بسته‌شده (Baloo)؛ متن طولانی با وزیرمتن.
  static TextTheme textTheme(double scale) {
    final base = AppFonts.vazirmatnTextTheme(ThemeData.light().textTheme);
    TextStyle kids(double size, FontWeight w, Color color, {double? height}) =>
        AppFonts.kids(
          fontSize: size * scale,
          fontWeight: w,
          color: color,
          height: height,
          letterSpacing: -0.2,
        );
    return base.apply(bodyColor: ink, displayColor: ink).copyWith(
          displayLarge: kids(44, FontWeight.w800, ink, height: 1.35),
          displayMedium: kids(34, FontWeight.w800, ink, height: 1.35),
          displaySmall: kids(28, FontWeight.w800, ink, height: 1.4),
          headlineLarge: kids(26, FontWeight.w800, ink, height: 1.45),
          headlineMedium: kids(23, FontWeight.w800, ink, height: 1.45),
          headlineSmall: kids(20, FontWeight.w800, ink, height: 1.5),
          titleLarge: kids(19, FontWeight.w800, ink, height: 1.5),
          titleMedium: kids(17, FontWeight.w700, ink, height: 1.55),
          titleSmall: kids(15, FontWeight.w700, inkSoft, height: 1.55),
          bodyLarge:
              base.bodyLarge?.copyWith(fontSize: 16 * scale, height: 1.85, color: ink),
          bodyMedium: base.bodyMedium
              ?.copyWith(fontSize: 14.5 * scale, height: 1.8, color: inkSoft),
          bodySmall: base.bodySmall
              ?.copyWith(fontSize: 12.5 * scale, height: 1.7, color: inkSoft),
          labelLarge: kids(17, FontWeight.w800, Colors.white),
          labelMedium: kids(14, FontWeight.w700, ink),
          labelSmall: base.labelSmall?.copyWith(fontSize: 11.5 * scale, color: inkSoft),
        );
  }

  static TextStyle buttonLabel(double scale, {Color color = Colors.white}) =>
      AppFonts.kids(
        fontSize: 19 * scale,
        fontWeight: FontWeight.w800,
        color: color,
      );
}

/// 🎪 پرش فنریِ صفحات: صفحه از پایین می‌پرد، کمی از اندازه عبور می‌کند و
/// می‌نشیند؛ صفحۀ زیرین هم هم‌زمان کمی عقب می‌رود (حس عمق).
/// با «کاهش جنب‌وجوش» به همان حرکت سادهٔ فید تبدیل می‌شود.
class KidPageTransitionsBuilder extends PageTransitionsBuilder {
  const KidPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    Route<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;

    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    // overshoot عمدی: منحنی فنری تا ~۱٫۰۸ می‌رود و برمی‌گردد.
    final pop = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    final depth =
        CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeInCubic);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: const Offset(0, -0.004),
        ).animate(pop),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.93, end: 1.0).animate(pop),
          child: Transform.scale(
            scale: 1 - 0.05 * depth.value,
            child: Opacity(opacity: 1 - 0.28 * depth.value, child: child),
          ),
        ),
      ),
    );
  }
}

/// ═════════════════════════════════════════════════════════════════
/// 🍭 ساخت ThemeData کامل تم `island_pop`
/// ═════════════════════════════════════════════════════════════════
ThemeData kidPopTheme({double textScale = 1.0}) {
  final text = KidPop.textTheme(textScale);
  final scheme = ColorScheme.fromSeed(
    seedColor: KidPop.grape,
    brightness: Brightness.light,
    primary: KidPop.grape,
    secondary: KidPop.sky,
    tertiary: KidPop.mango,
    surface: KidPop.cream,
    onPrimary: Colors.white,
    onSurface: KidPop.ink,
    surfaceContainerHighest: KidPop.tint(KidPop.sky, 0.82),
    error: KidPop.berry,
  );

  RoundedRectangleBorder edge(Color c, {double r = 26, double w = 3}) =>
      RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(r),
        side: BorderSide(color: KidPop.edge(c), width: w),
      );

  /// همان لبۀ استیکری ولی برای `InputDecorationTheme`.
  OutlineInputBorder fieldEdge(Color c, {double r = 24, double w = 3}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(r),
        borderSide: BorderSide(color: KidPop.edge(c), width: w),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: KidPop.background,
    canvasColor: KidPop.background,
    splashFactory: InkRipple.splashFactory,
    splashColor: KidPop.grape.withOpacity(0.10),
    highlightColor: KidPop.sky.withOpacity(0.10),
    textTheme: text,
    primaryColor: KidPop.grape,
    dividerColor: KidPop.tint(KidPop.grape, 0.85),

    appBarTheme: AppBarTheme(
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppFonts.kids(
        fontSize: 23 * textScale,
        fontWeight: FontWeight.w800,
        color: KidPop.ink,
        letterSpacing: -0.3,
      ),
      iconTheme: const IconThemeData(color: KidPop.grapeDark, size: 26),
      actionsIconTheme: const IconThemeData(color: KidPop.grapeDark, size: 26),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 6,
        shadowColor: KidPop.ink.withOpacity(0.16),
        backgroundColor: KidPop.grape,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        minimumSize: const Size(64, 60),
        shape: edge(KidPop.grape, r: 30),
        textStyle: KidPop.buttonLabel(textScale),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: KidPop.grape,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        minimumSize: const Size(56, 54),
        shape: edge(KidPop.grape, r: 28),
        textStyle: KidPop.buttonLabel(textScale),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: KidPop.grapeDark,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        minimumSize: const Size(56, 54),
        side: BorderSide(color: KidPop.edge(KidPop.grape), width: 3.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: KidPop.buttonLabel(textScale, color: KidPop.grapeDark),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: KidPop.grapeDark,
        minimumSize: const Size(48, 46),
        textStyle: KidPop.buttonLabel(textScale * 0.9, color: KidPop.grapeDark),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: KidPop.grapeDark,
        side: BorderSide(color: KidPop.edge(KidPop.grape), width: 2.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    ),

    cardTheme: CardTheme(
      elevation: 0,
      color: KidPop.cream,
      shadowColor: KidPop.ink.withOpacity(0.10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),

    dialogTheme: DialogTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: edge(KidPop.grape, r: 34, w: 4),
      titleTextStyle: AppFonts.kids(
        fontSize: 22 * textScale,
        fontWeight: FontWeight.w800,
        color: KidPop.ink,
      ),
      contentTextStyle: text.bodyLarge,
    ),

    dialogBackgroundColor: Colors.white,

    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: KidPop.sky,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: KidPop.tint(KidPop.grape, 0.84),
      height: 74,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => AppFonts.kids(
          fontSize: 12.5 * textScale,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w700,
          color: states.contains(WidgetState.selected)
              ? KidPop.grapeDark
              : KidPop.inkSoft,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 27,
          color: states.contains(WidgetState.selected)
              ? KidPop.grapeDark
              : KidPop.inkSoft,
        ),
      ),
    ),

    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: KidPop.grapeDark,
      unselectedItemColor: KidPop.inkSoft,
      elevation: 0,
      selectedLabelStyle:
          AppFonts.kids(fontWeight: FontWeight.w800, fontSize: 12.5 * textScale),
      unselectedLabelStyle:
          AppFonts.vazirmatn(fontWeight: FontWeight.w600, fontSize: 11 * textScale),
    ),

    chipTheme: ChipThemeData(
      backgroundColor: KidPop.tint(KidPop.sky, 0.88),
      selectedColor: KidPop.tint(KidPop.mango, 0.72),
      side: BorderSide(color: KidPop.edge(KidPop.sky).withOpacity(0.35), width: 2),
      labelStyle: AppFonts.kids(
        fontSize: 14 * textScale,
        fontWeight: FontWeight.w700,
        color: KidPop.ink,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      labelStyle: AppFonts.vazirmatn(
        fontWeight: FontWeight.w700,
        fontSize: 15.5 * textScale,
        color: KidPop.inkSoft,
      ),
      hintStyle: AppFonts.vazirmatn(
        fontSize: 15 * textScale,
        color: KidPop.inkSoft.withOpacity(0.7),
      ),
      border: fieldEdge(KidPop.sky),
      enabledBorder: fieldEdge(KidPop.sky),
      focusedBorder: fieldEdge(KidPop.grape, w: 4),
      errorBorder: fieldEdge(KidPop.berry),
      focusedErrorBorder: fieldEdge(KidPop.berry, w: 4),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: KidPop.mango,
      linearTrackColor: KidPop.tint(KidPop.mango, 0.78),
      circularTrackColor: KidPop.tint(KidPop.mango, 0.78),
      linearMinHeight: 12,
    ),

    sliderTheme: SliderThemeData(
      trackHeight: 12,
      activeTrackColor: KidPop.mint,
      inactiveTrackColor: KidPop.tint(KidPop.mint, 0.78),
      thumbColor: Colors.white,
      overlayColor: KidPop.mint.withOpacity(0.16),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14, elevation: 3),
      trackShape: const RoundedRectSliderTrackShape(),
    ),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : KidPop.inkSoft,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) =>
            s.contains(WidgetState.selected) ? KidPop.mint : KidPop.tint(KidPop.sky, 0.7),
      ),
      trackOutlineColor: WidgetStatePropertyAll(KidPop.ink.withOpacity(0.12)),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStatePropertyAll(KidPop.grape),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      side: const BorderSide(color: KidPop.grapeDark, width: 2.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStatePropertyAll(KidPop.grape),
    ),

    tabBarTheme: TabBarTheme(
      labelColor: Colors.white,
      unselectedLabelColor: KidPop.inkSoft,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: AppFonts.kids(fontSize: 15 * textScale, fontWeight: FontWeight.w800),
      unselectedLabelStyle:
          AppFonts.vazirmatn(fontSize: 14 * textScale, fontWeight: FontWeight.w700),
      indicator: BoxDecoration(
        color: KidPop.grape,
        borderRadius: BorderRadius.circular(999),
        boxShadow: KidPop.chunky(KidPop.grape, depth: 4),
      ),
    ),

    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(AppFonts.kids(
          fontSize: 14 * textScale,
          fontWeight: FontWeight.w700,
        )),
        side: WidgetStatePropertyAll(
          BorderSide(color: KidPop.edge(KidPop.sky), width: 2.5),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        ),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: KidPop.mango,
      foregroundColor: KidPop.ink,
      elevation: 6,
      shape: edge(KidPop.mango, r: 26, w: 3.5),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KidPop.ink,
      contentTextStyle: AppFonts.kids(
        fontSize: 15 * textScale,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 3,
    ),

    listTileTheme: const ListTileThemeData(
      iconColor: KidPop.grapeDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
    ),

    dividerTheme: DividerThemeData(
      color: KidPop.tint(KidPop.grape, 0.85),
      thickness: 2,
      space: 18,
    ),

    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: KidPop.ink,
        borderRadius: BorderRadius.circular(16),
      ),
      textStyle: AppFonts.kids(
        fontSize: 13.5 * textScale,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),

    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: const KidPageTransitionsBuilder(),
        TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
