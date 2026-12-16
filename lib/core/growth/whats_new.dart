import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🆕 تغییرات نسخهٔ ۹.۰.۰ «صداگذاری آفلاین» — جزیره فندقی
/// بعد از هر آپدیت یک‌بار به‌صورت خودکار نشان داده می‌شود.
/// ═══════════════════════════════════════════════════════════════
class WhatsNew {
  WhatsNew._();

  static const String version = '۹.۰.۰';
  static const String versionName = 'جزیره فندقی ۹ — صداگذاری آفلاین کودکانه و لوگوی تازهٔ پارسا اپس';
  static const String buildNumber = '+۳۵';

  /// دسته‌بندی‌های تغییرات برای نمایش حرفه‌ای
  static const List<WhatsNewSection> sections = [
    WhatsNewSection(
      id: 'offline-kid-audio',
      title: '🔊 همه‌چیز صدا دارد — بدون اینترنت',
      emoji: '🔊',
      color: Color(0xFF6C5CE7),
      items: [
        WhatsNewItem(
          emoji: '🎧',
          title: 'صوت آفلاین برای ۲۴ شعر و ۲۶ قصه',
          body: 'هر ۲۴ شعر و هر صفحهٔ ۲۶ قصه (۷۸ صفحه) فایل صوتی مخصوص خودش را داخل برنامه دارد. صدا با افکت کودکانه ساخته شده و بدون اینترنت پخش می‌شود؛ حتی اگر صدای دستگاه خاموش باشد.',
        ),
        WhatsNewItem(
          emoji: '🕌',
          title: 'صوت آفلاین برای ۱۶ سورهٔ قرآن کودک',
          body: 'برای همهٔ ۱۶ سورهٔ قرآن کودک فایل صوتی با تلفظ عربی و ریتم آرام اضافه شد. این فایل‌ها هم داخل برنامه ذخیره‌اند و آفلاین پخش می‌شوند.',
        ),
        WhatsNewItem(
          emoji: '🃏',
          title: '۲۳۶ کارت آموزشی هم صدا دار شدند',
          body: 'اعداد، رنگ‌ها، شکل‌ها، حیوانات، میوه‌ها، اعضای بدن، شغل‌ها، احساسات و مفاهیم حالا صدای ضبط‌شدهٔ خودشان را داخل برنامه دارند و دیگر به صدای دستگاه وابسته نیستند.',
        ),
        WhatsNewItem(
          emoji: '📦',
          title: 'همهٔ صداها داخل مخزن برنامه',
          body: 'فایل‌های صوتی در پوشهٔ صداهای برنامه ذخیره شده‌اند تا هنگام نصب و استفاده، در هر شرایطی و بدون اینترنت، در دسترس باشند.',
        ),
      ],
    ),
    WhatsNewSection(
      id: 'new-parsa-apps-logo',
      title: '🌟 لوگوی تازهٔ پارسا اپس',
      emoji: '🌟',
      color: Color(0xFFEF6C00),
      items: [
        WhatsNewItem(
          emoji: '🖼️',
          title: 'لوگوی اصلی پارسا اپس در همه‌جا',
          body: 'لوگوی شفاف و تازهٔ پارسا اپس در همهٔ بخش‌های برنامه، از جمله صفحهٔ دربارهٔ ما و نشانه‌های برند، جایگزین شد.',
        ),
        WhatsNewItem(
          emoji: '✨',
          title: 'نمایش تمیز روی همهٔ تم‌ها',
          body: 'چون لوگو پس‌زمینهٔ شفاف دارد، روی همهٔ تم‌های روشن و تیره تمیز و خوانا دیده می‌شود.',
        ),
      ],
    ),
  ];
}

/// ───────────────────────────────────────────────────────────────
/// مدل داده
/// ───────────────────────────────────────────────────────────────
class WhatsNewSection {
  final String id;
  final String title;
  final String emoji;
  final Color color;
  final List<WhatsNewItem> items;
  const WhatsNewSection({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
    required this.items,
  });
}

class WhatsNewItem {
  final String emoji;
  final String title;
  final String body;
  const WhatsNewItem({
    required this.emoji,
    required this.title,
    required this.body,
  });
}
