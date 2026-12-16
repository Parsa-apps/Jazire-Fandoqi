import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'design_tokens.dart';
import 'kid_pop_style.dart';
import 'island_page_transition.dart';
import 'package:jazireh_fandoghi/app/app_fonts.dart';

/// =======================================================
/// 🎨 PREMIUM MATERIAL 3 THEME ENGINE — جزیره فندقی
/// پشتیبانی از ۶ تم اختصاصی و پویا برای کودکان و والدین
/// =======================================================

/// چرخه روز جزیره — نسخه ۷: غروبِ طلایی بین ظهر و شب اضافه شد
/// تا کودک گذرِ نرمِ روز را در کل جزیره ببیند.
enum DayCycle { morning, noon, sunset, night }

class AppTheme {
  /// فاز روز برای ساعت مشخص — جدا از currentCycle تا تست‌پذیر باشد.
  static DayCycle cycleForHour(int hour) {
    if (hour >= 6 && hour < 12) return DayCycle.morning;
    if (hour >= 12 && hour < 17) return DayCycle.noon;
    if (hour >= 17 && hour < 19) return DayCycle.sunset;
    return DayCycle.night;
  }

  static DayCycle get currentCycle => cycleForHour(DateTime.now().hour);

  static TextTheme _textTheme(Brightness brightness, {double scaleFactor = 1.0, Color? textColor}) {
    final foreground = textColor ??
        (brightness == Brightness.dark ? Colors.white : AppColors.textPrimary);

    final baseTextTheme = AppFonts.vazirmatnTextTheme(
      brightness == Brightness.dark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    );

    if (scaleFactor == 1.0) {
      return baseTextTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
      );
    }

    return baseTextTheme.apply(
      bodyColor: foreground,
      displayColor: foreground,
      fontSizeFactor: scaleFactor,
    );
  }

  /// دریافت تم بر اساس تم انتخابی فعال
  /// (island_pop, island_map, royal_gold, island, ocean, candy, galaxy, seasonal)
  static ThemeData getThemeForMode(
    String modeId,
    DayCycle cycle,
    Brightness systemBrightness, {
    double textScale = 1.0,
  }) {
    switch (modeId) {
      // 🍭 پرچم‌دارِ کودکانه — رنگ سیر، کارت استیکری، حرکت فنری
      case 'island_pop':
        return kidPopTheme(textScale: textScale);
      // 🗺️ تم اصلی برنامه — نقشهٔ جزیرهٔ فندقی
      case 'island_map':
        return _buildCustomTheme(
          brightness: Brightness.light,
          primary: AppColors.mapPrimary,
          secondary: AppColors.mapAccent,
          surface: AppColors.mapSurface,
          background: AppColors.mapBackground,
          cardColor: AppColors.mapCard,
          textColor: AppColors.mapText,
          textScale: textScale,
        );

      case 'royal_gold':
        return _buildCustomTheme(
          brightness: Brightness.dark,
          primary: AppColors.royalGoldSecondary,
          secondary: AppColors.royalGoldAccent,
          surface: AppColors.royalGoldSurface,
          background: AppColors.royalGoldBackground,
          cardColor: AppColors.royalGoldCard,
          textColor: Colors.white,
          textScale: textScale,
        );

      case 'island':
        return _buildCustomTheme(
          brightness: Brightness.light,
          primary: AppColors.islandPrimary,
          secondary: AppColors.islandAccent,
          surface: AppColors.islandSurface,
          background: AppColors.islandBackground,
          cardColor: Colors.white,
          textColor: AppColors.textPrimary,
          textScale: textScale,
        );

      case 'ocean':
        return _buildCustomTheme(
          brightness: Brightness.light,
          primary: AppColors.oceanPrimary,
          secondary: AppColors.oceanSecondary,
          surface: AppColors.oceanSurface,
          background: AppColors.oceanBackground,
          cardColor: Colors.white,
          textColor: AppColors.textPrimary,
          textScale: textScale,
        );

      case 'candy':
        return _buildCustomTheme(
          brightness: Brightness.light,
          primary: AppColors.candyPrimary,
          secondary: AppColors.candyAccent,
          surface: AppColors.candySurface,
          background: AppColors.candyBackground,
          cardColor: Colors.white,
          textColor: AppColors.textPrimary,
          textScale: textScale,
        );

      case 'galaxy':
        return _buildCustomTheme(
          brightness: Brightness.dark,
          primary: AppColors.galaxyPrimary,
          secondary: AppColors.galaxyAccent,
          surface: AppColors.galaxySurface,
          background: AppColors.galaxyBackground,
          cardColor: AppColors.galaxySurface,
          textColor: Colors.white,
          textScale: textScale,
        );

      case 'seasonal':
        final isDark = cycle == DayCycle.night || systemBrightness == Brightness.dark;
        return _buildTheme(isDark ? Brightness.dark : Brightness.light, textScale: textScale);

      // تم اصلی، برای هر شناسهٔ ناشناخته هم همین برگردانده می‌شود
      // پیش‌فرض (و هر شناسۀ ناشناخته) = جزیرۀ آب‌نباتی
      default:
        return kidPopTheme(textScale: textScale);
    }
  }

  static ThemeData getTheme(DayCycle cycle, Brightness systemBrightness, {double textScale = 1.0}) {
    final isDark = cycle == DayCycle.night || systemBrightness == Brightness.dark;
    return _buildTheme(isDark ? Brightness.dark : Brightness.light, textScale: textScale);
  }

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness, {double textScale = 1.0}) {
    final isDark = brightness == Brightness.dark;
    return _buildCustomTheme(
      brightness: brightness,
      primary: AppColors.primary,
      secondary: AppColors.accent,
      surface: isDark ? const Color(0xFF17182B) : AppColors.surface,
      background: isDark ? const Color(0xFF101124) : AppColors.background,
      cardColor: isDark ? const Color(0xFF1D1F38) : AppColors.surface,
      textColor: isDark ? Colors.white : AppColors.textPrimary,
      textScale: textScale,
    );
  }

  static ThemeData _buildCustomTheme({
    required Brightness brightness,
    required Color primary,
    required Color secondary,
    required Color surface,
    required Color background,
    required Color cardColor,
    required Color textColor,
    double textScale = 1.0,
  }) {
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: surface,
        surfaceContainerHighest: isDark
            ? Colors.white.withOpacity(0.08)
            : const Color(0xFFF8F4FF),
      ),
      scaffoldBackgroundColor: background,
      textTheme: _textTheme(brightness, scaleFactor: textScale, textColor: textColor),

      // AppBar Premium
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: AppFonts.vazirmatn(
          fontSize: 22 * textScale,
          fontWeight: FontWeight.w900,
          color: textColor,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: textColor, size: 24),
      ),

      // Elevated Button Premium — با Design Tokens
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: isDark && primary == AppColors.royalGoldSecondary
              ? Colors.black
              : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          minimumSize: const Size(56, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: AppFonts.vazirmatn(
            fontSize: 18 * textScale,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      // Card Premium — Design Tokens
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
        color: cardColor,
        shadowColor: isDark ? Colors.black45 : Colors.black.withOpacity(0.08),
      ),

      // Filled / Outlined / Text Buttons — هم‌خوان با تم‌های غیرپرچم
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark && primary == AppColors.royalGoldSecondary
              ? Colors.black
              : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          minimumSize: const Size(56, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: AppFonts.vazirmatn(
            fontSize: 17 * textScale,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? Colors.white : primary,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          minimumSize: const Size(56, 52),
          side: BorderSide(color: primary.withOpacity(0.7), width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: AppFonts.vazirmatn(
            fontSize: 16 * textScale,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? secondary : primary,
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: AppFonts.vazirmatn(
            fontSize: 15 * textScale,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      // Dialog / BottomSheet / SnackBar — یکدست با رنگ‌های تم
      dialogTheme: DialogTheme(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xxl),
        ),
        titleTextStyle: AppFonts.vazirmatn(
          fontSize: 21 * textScale,
          fontWeight: FontWeight.w900,
          color: textColor,
        ),
        contentTextStyle: AppFonts.vazirmatn(
          fontSize: 15 * textScale,
          color: isDark ? Colors.white70 : AppColors.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF2A2C48) : AppColors.textPrimary,
        contentTextStyle: AppFonts.vazirmatn(
          fontSize: 14 * textScale,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: primary.withOpacity(0.16),
        circularTrackColor: primary.withOpacity(0.16),
        linearMinHeight: 10,
      ),

      // Bottom Navigation Premium
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: cardColor,
        selectedItemColor: primary,
        unselectedItemColor: isDark ? Colors.white54 : AppColors.textLight,
        elevation: 0,
        selectedLabelStyle: AppFonts.vazirmatn(fontWeight: FontWeight.w700, fontSize: 12 * textScale),
        unselectedLabelStyle: AppFonts.vazirmatn(fontWeight: FontWeight.w600, fontSize: 11 * textScale),
      ),

      // Chip Premium
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        labelStyle: AppFonts.vazirmatn(fontWeight: FontWeight.w600, fontSize: 14 * textScale),
      ),

      // Input Premium
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.08) : surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        labelStyle: TextStyle(fontSize: 16 * textScale),
      ),

      // Page Transitions Premium — ورود آرامِ دنیای جزیره در اندروید؛
      // در iOS حرکت بومی کوپرتینو حفظ می‌شود.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: IslandPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
