import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Store channel for the Bazaar edition.
enum StoreVendor {
  /// کافه‌بازار (`com.farsitel.bazaar`) → پرداخت با Poolakey.
  bazaar,

  /// نصب مستقیم APK، ADB، یا فروشگاهی که پشتیبانی نمی‌شود.
  /// در این حالت درگاه پرداختی وجود ندارد و خرید باید محترمانه رد شود.
  unknown;

  bool get supportsBilling => this == StoreVendor.bazaar;
}

/// تشخیص فروشگاه نصب‌کننده و انتخاب خودکار درگاه پرداخت.
///
/// در release **مرجع نهایی لایهٔ نیتیو است** (متد `storeVendor`): دقیقاً همان
/// درگاهی که فراخوانی‌های purchase/restore با آن اجرا می‌شوند. منطق نیتیو
/// (`StoreVendor.resolve`) اول بستهٔ نصب‌کننده را از
/// `PackageManager.getInstallSourceInfo()` می‌پرسد و اگر ناشناخته بود (نصب
/// مستقیم APK) ولی فقط **یکی** از دو فروشگاه روی دستگاه نصب باشد، همان را
/// انتخاب می‌کند. این لایهٔ Dart باید همان تصمیم را بگیرد تا کاربرِ نصب
/// دستی هم بتواند خرید/بازیابی کند؛ اگر نیتیو در دسترس نبود به
/// `installerPackage` برمی‌گردیم. نتیجه یک‌بار کش می‌شود چون در طول اجرای
/// اپ تغییر نمی‌کند.
///
/// ⚠️ نکتهٔ امنیتی: بستهٔ نصب‌کننده را نمی‌توان جعل کرد (سیستم‌عامل آن را
/// ثبت می‌کند)، ولی این مقدار فقط برای **مسیریابی** استفاده می‌شود، نه
/// اعطای دسترسی. اعتبارسنجی واقعی خرید همچنان با رسید امضاشدهٔ خود
/// فروشگاه انجام می‌شود (`Monetization`).
class StoreDetector {
  StoreDetector._();

  static const MethodChannel _channel = MethodChannel('kudake_iran/billing');

  /// بستهٔ رسمی هر فروشگاه.
  static const String bazaarPackage = 'com.farsitel.bazaar';

  static StoreVendor? _cached;

  /// آخرین مقدار تشخیص‌داده‌شده (بدون فراخوانی مجدد نیتیو).
  static StoreVendor? get cached => _cached;

  /// فروشگاهی که اپ باید با درگاه آن کار کند.
  ///
  /// در همهٔ حالت‌های ساخت، درگاه واقعی از لایهٔ نیتیو خوانده می‌شود.
  static Future<StoreVendor> detect() async {
    if (_cached != null) return _cached!;
    // ۱) نظر لایهٔ نیتیو — همان resolve() با fallback «تنها فروشگاه
    //    نصب‌شده» برای نصب‌های دستی. با timeout تا هیچ‌وقت فلوی خرید
    //    منتظر نماند.
    try {
      final name = (await _channel
                  .invokeMethod<String>('storeVendor')
                  .timeout(const Duration(seconds: 4)) ??
              '')
          .trim()
          .toLowerCase();
      final mapped = fromNativeVendorName(name);
      if (mapped != null) {
        _cached = mapped;
        return _cached!;
      }
    } catch (_) {
      // نیتیو جواب نداد؛ fallback پایین.
    }
    // ۲) fallback: فقط بستهٔ نصب‌کننده.
    String installer = '';
    try {
      installer = (await _channel
                  .invokeMethod<String>('installerPackage')
                  .timeout(const Duration(seconds: 4)) ??
              '')
          .trim()
          .toLowerCase();
    } catch (_) {
      installer = '';
    }
    _cached = fromInstallerPackage(installer);
    return _cached!;
  }

  /// نگاشت نامِ برگشته از نیتیو (`bazaar`/`myket`/`unknown`) به enum.
  /// مقدار ناشناخته `null` برمی‌گرداند تا caller به fallback برود.
  @visibleForTesting
  static StoreVendor? fromNativeVendorName(String? name) {
    switch ((name ?? '').trim().toLowerCase()) {
      case 'bazaar':
        return StoreVendor.bazaar;
      case 'unknown':
        return StoreVendor.unknown;
    }
    return null;
  }

  /// نگاشت خالصِ «بستهٔ نصب‌کننده → فروشگاه». جدا نگه داشته شده تا بدون
  /// نیاز به دستگاه اندروید تست شود.
  static StoreVendor fromInstallerPackage(String? installerPackage) {
    final id = (installerPackage ?? '').trim().toLowerCase();
    if (id.isEmpty) return StoreVendor.unknown;
    if (id == bazaarPackage) return StoreVendor.bazaar;
    return StoreVendor.unknown;
  }

  /// فقط برای تست.
  @visibleForTesting
  static void debugOverride(StoreVendor? vendor) => _cached = vendor;
}
