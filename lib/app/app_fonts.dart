import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// 🛡️ Safe GoogleFonts wrapper — عمیق‌ترین باگ بیلد اینجا بود
/// وقتی allowRuntimeFetching=false باشد و فونت کش نشده باشد،
/// GoogleFonts در اولین فریم exception پرتاب می‌کند و Flutter به
/// صفحه سفید می‌رود (همین که کاربر فکر می‌کند بیلد ساخته نشد).
/// این wrapper هرگز کرش نمی‌کند و همیشه fallback دارد.
class AppFonts {
  static bool _runtimeFetchConfigured = false;

  /// 🔒 پیش‌فرض: آفلاین. فونت وزیرمتن و Baloo داخل خود برنامه بسته شده‌اند
  /// (pubspec → fonts)، پس نیازی به google_fonts نیست؛ با این کار نه
  /// درخواست شبکه‌ای می‌رود نه خطای async در تست‌ها.
  /// اگر روزی خواستی فونت به‌روزِ آنلاین را امتحان کنی:
  ///   flutter run --dart-define=FANDOGHI_REMOTE_FONTS=true
  static bool useRemoteFonts =
      const bool.fromEnvironment('FANDOGHI_REMOTE_FONTS');

  static void configure() {
    if (_runtimeFetchConfigured) return;
    _runtimeFetchConfigured = true;
    try {
      // در حالت debug اجازه دانلود می‌دهیم تا فونت کش شود
      // در release آفلاین می‌ماند ولی هیچ‌وقت کرش نمی‌کند
      GoogleFonts.config.allowRuntimeFetching = false;
    } catch (_) {
      // اگر google_fonts نسخه قدیمی باشد، بی‌خیال
    }
  }

  static TextStyle vazirmatn({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
    List<Shadow>? shadows,
  }) {
    if (useRemoteFonts) {
      try {
        return GoogleFonts.vazirmatn(
          textStyle: textStyle,
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
          height: height,
          shadows: shadows,
        );
      } catch (_) {
        // به فونت بسته‌شده می‌افتیم
      }
    }
    return (textStyle ?? const TextStyle()).copyWith(
      fontFamily: 'Vazirmatn',
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      height: height,
      shadows: shadows,
    );
  }

  /// 🧸 فونت کودکانهٔ تم نقشه — تپل، گرد و شاد.
  ///
  /// برخلاف بقیهٔ متدها این یکی سراغ GoogleFonts نمی‌رود: فایل فونت داخل
  /// خود برنامه بسته شده، پس آفلاین هم قطعاً رندر می‌شود و هیچ‌وقت
  /// صفحهٔ سفید نمی‌دهد. برای تیترها و دکمه‌های بزرگ استفاده شود، نه
  /// متن‌های طولانی.
  static TextStyle kids({
    Color? color,
    double? fontSize,
    FontWeight fontWeight = FontWeight.w800,
    double? letterSpacing,
    double? height,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontFamily: 'BalooBhaijaan2',
      // این خانواده فقط ۷۰۰ و ۸۰۰ دارد؛ وزن‌های دیگر به نزدیک‌ترین می‌افتند
      fontWeight: fontWeight.index >= FontWeight.w800.index
          ? FontWeight.w800
          : FontWeight.w700,
      color: color,
      fontSize: fontSize,
      letterSpacing: letterSpacing,
      height: height,
      shadows: shadows,
    );
  }

  static TextStyle balooBhaijaan2({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
    List<Shadow>? shadows,
  }) {
    try {
      return GoogleFonts.balooBhaijaan2(
        textStyle: textStyle,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
        shadows: shadows,
      );
    } catch (_) {
      return (textStyle ?? const TextStyle()).copyWith(
        fontFamily: 'BalooBhaijaan2',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
        shadows: shadows,
      );
    }
  }

  static TextStyle exo2({
    TextStyle? textStyle,
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    double? letterSpacing,
    double? height,
  }) {
    try {
      return GoogleFonts.exo2(
        textStyle: textStyle,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
      );
    } catch (_) {
      return (textStyle ?? const TextStyle()).copyWith(
        fontFamily: 'Exo2',
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
  }

  static TextTheme vazirmatnTextTheme([TextTheme? base]) {
    final fallback = _offlineTextTheme(base ?? ThemeData.light().textTheme);
    if (useRemoteFonts) {
      try {
        return GoogleFonts.vazirmatnTextTheme(base);
      } catch (_) {
        return fallback;
      }
    }
    return fallback;
  }

  /// همهٔ سبک‌ها را روی خانوادۀ بسته‌شدۀ وزیرمتن می‌گذارد (بدون شبکه).
  static TextTheme _offlineTextTheme(TextTheme base) {
    TextStyle? fix(TextStyle? s) =>
        s?.copyWith(fontFamily: 'Vazirmatn', inherit: true);
    return base.copyWith(
      displayLarge: fix(base.displayLarge),
      displayMedium: fix(base.displayMedium),
      displaySmall: fix(base.displaySmall),
      headlineLarge: fix(base.headlineLarge),
      headlineMedium: fix(base.headlineMedium),
      headlineSmall: fix(base.headlineSmall),
      titleLarge: fix(base.titleLarge),
      titleMedium: fix(base.titleMedium),
      titleSmall: fix(base.titleSmall),
      bodyLarge: fix(base.bodyLarge),
      bodyMedium: fix(base.bodyMedium),
      bodySmall: fix(base.bodySmall),
      labelLarge: fix(base.labelLarge),
      labelMedium: fix(base.labelMedium),
      labelSmall: fix(base.labelSmall),
    );
  }
}
