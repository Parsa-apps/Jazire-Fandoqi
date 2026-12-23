import 'store_vendor.dart';

/// Official Bazaar listing and deep link.
class StoreListing {
  StoreListing._();

  static const String packageName = 'com.parsaapps.amoozesh_fandoghi';

  static const String bazaarName = 'کافه‌بازار';

  static const String kicker = 'صفحهٔ رسمی برنامه در فروشگاه';

  static bool hasStorePage(StoreVendor vendor) => vendor == StoreVendor.bazaar;

  static String displayName(StoreVendor vendor) {
    switch (vendor) {
      case StoreVendor.bazaar:
        return bazaarName;
      case StoreVendor.unknown:
        return '';
    }
  }

  static String buttonLabel(StoreVendor vendor) {
    switch (vendor) {
      case StoreVendor.bazaar:
        return 'ورود به صفحه برنامه در کافه‌بازار';
      case StoreVendor.unknown:
        return '';
    }
  }

  /// اینتنت باز کردن صفحهٔ اطلاعات برنامه داخل اپ فروشگاه.
  static String detailsDeepLink(StoreVendor vendor) {
    switch (vendor) {
      case StoreVendor.bazaar:
        return 'bazaar://details?id=$packageName';
      case StoreVendor.unknown:
        return '';
    }
  }

  /// صفحهٔ وبِ خودِ فروشگاه (نه سایت ناشر) برای وقتی اپ فروشگاه نصب نیست.
  static String detailsWebUrl(StoreVendor vendor) {
    switch (vendor) {
      case StoreVendor.bazaar:
        return 'https://cafebazaar.ir/app/$packageName';
      case StoreVendor.unknown:
        return '';
    }
  }
}
