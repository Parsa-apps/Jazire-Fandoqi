import 'package:flutter/material.dart';

class WhatsNew {
  WhatsNew._();
  static const String version = '۱۰.۰.۰';
  static const String versionName = 'خانهٔ ماجراهای فندقی';
  static const String buildNumber = '+۴۴';
  static const List<WhatsNewSection> sections = [
    WhatsNewSection(
        id: 'family-adventures',
        title: 'خانهٔ ماجراهای فندقی',
        emoji: '🌰',
        color: Color(0xff174e43),
        items: [
          WhatsNewItem(emoji: '📖', title: 'قصه‌ساز خانوادگی', body: 'با چهار قهرمان، چهار مکان و پنج موضوع، هشتاد ترکیب قصهٔ آفلاین بسازید.'),
          WhatsNewItem(emoji: '🧩', title: 'بازی ترتیب ماجرا', body: 'شش مرحلهٔ آموزشی؛ قدم‌ها را به ترتیب درست بچینید.'),
          WhatsNewItem(emoji: '🌙', title: 'شعر شب', body: 'چهار شعر تازه برای خواندن همراه خانواده. همهٔ این امکانات ویژهٔ خریداران نسخهٔ کامل هستند.'),
        ]),
    WhatsNewSection(
        id: 'purchase-reliability',
        title: 'بهبود خرید و بازیابی',
        emoji: '🛡️',
        color: Color(0xff06685f),
        items: [
          WhatsNewItem(emoji: '🔐', title: 'حفظ خرید معتبر', body: 'مسیر اعتبارسنجی و نگهداری خرید معتبر بهبود یافته است؛ خرید قبلی نیاز به پرداخت دوباره ندارد.'),
        ]),


    WhatsNewSection(
        id: 'cinematic-offline',
        title: 'قصه‌های تصویری آفلاین',
        emoji: '🎬',
        color: Color(0xff06685f),
        items: [
          WhatsNewItem(
              emoji: '🌰',
              title: '۲۴ قصهٔ سینمایی',
              body: 'روی قصه بزن تا ویدیوی آن بدون اینترنت پخش شود. همان قصه‌های رایگان و نسخهٔ کامل، با ترتیب قبلی.')
        ]),
    WhatsNewSection(
        id: 'release-polish',
        title: 'جزیرهٔ مرتب‌تر',
        emoji: '🌰',
        color: Color(0xff06685f),
        items: [
          WhatsNewItem(
              emoji: '🏝️',
              title: 'نشان و دکمه‌های خانه',
              body: 'نشان جزیره در خانه و آغاز برنامه اصلاح شده و دکمه‌های بالا منظم‌تر کنار هم قرار گرفته‌اند.'),
          WhatsNewItem(
              emoji: '🛒',
              title: 'پرداخت مایکت',
              body: 'نسخهٔ مایکت از مسیر رسمی همان فروشگاه برای خرید و بازیابی نسخهٔ کامل استفاده می‌کند. آیکون رسمی جزیره نیز تازه شده است.'),
        ]),
    WhatsNewSection(
        id: 'resume',
        title: 'ادامهٔ شنیدن',
        emoji: '🎧',
        color: Color(0xff06685f),
        items: [
          WhatsNewItem(
              emoji: '📖',
              title: 'از همان جا گوش بده',
              body:
                  'در دنیاهای جزیره، آخرین قصه، شعر یا سورهٔ نیمه‌کاره‌ات را پیدا کن. برای شعر و قرآن دکمهٔ پخش را بزن.')
        ]),
    WhatsNewSection(
        id: 'listen',
        title: 'جزیرهٔ شنیدنی',
        emoji: '🎧',
        color: Color(0xff136682),
        items: [
          WhatsNewItem(
              emoji: '📚',
              title: 'با هم گوش کنیم',
              body:
                  'از دنیاهای جزیره، قصه‌ها، شعرها و قرآن را باز کن. برای ۲۴ قصه ویدیو و برای ۲۴ شعر صدا داریم و می‌توانی تلاوت ۱۶ سوره را آفلاین بشنوی.')
        ]),
    WhatsNewSection(
        id: 'worlds',
        title: 'دنیاهای جزیره',
        emoji: '🏝️',
        color: Color(0xff056653),
        items: [
          WhatsNewItem(
              emoji: '🐿️',
              title: 'کجا بریم؟',
              body:
                  'روی فندقی کوچک کنار قطب‌نما بزن و مقصدت را انتخاب کن. از دکمهٔ امروز هم کارهای روزت را ببین و جایزه‌ات را بگیر.')
        ]),
    WhatsNewSection(
        id: 'cottage',
        title: 'خانهٔ فندقی',
        emoji: '🏡',
        color: Color(0xff056653),
        items: [
          WhatsNewItem(
              emoji: '🛋️',
              title: 'اتاقت را بچین',
              body:
                  'روی خانهٔ من بزن. رنگ دیوار، فرش، مبل و اسباب‌بازی را انتخاب کن. قبل از خرج کردن سکه تغییرات را ببین. وسایل خودت را همیشه می‌توانی رایگان عوض کنی. در بازی کارآگاه خانه، پنج چیز را پیدا کن و روزی یک بار شش سکه بگیر.')
        ]),
    WhatsNewSection(
        id: 'harbor',
        title: 'بندر صداها',
        emoji: '⛵',
        color: Color(0xff056653),
        items: [
          WhatsNewItem(
              emoji: '🐚',
              title: 'گوش کن و به ترتیب بچین',
              body:
                  'روی قایق صفحهٔ اصلی بزن. شکل‌ها و رنگ‌ها را به ترتیبی که می‌شنوی انتخاب کن. با صدای خاموش از تصویرها کمک بگیر.')
        ]),
    WhatsNewSection(
        id: 'album',
        title: 'آلبوم فندقی',
        emoji: '📔',
        color: Color(0xff056653),
        items: [
          WhatsNewItem(
              emoji: '🐿️',
              title: 'روی فندقی بزن',
              body:
                  'چهار کار امروز را تمام کن و جایزه‌ات را بگیر. هفت تصویر فندقی در آلبوم منتظر تو هستند. لازم نیست روزها پشت سر هم باشند.')
        ]),
    WhatsNewSection(
        id: 'garden',
        title: 'باغ پروانه‌ها',
        emoji: '🦋',
        color: Color(0xff056653),
        items: [
          WhatsNewItem(
              emoji: '🌻',
              title: 'جای خالی را پیدا کن',
              body:
                  'ردیف آخر را مثل دو ردیف بالایی بچین. با حل پنج معما هر روز یک ستاره بگیر.'),
          WhatsNewItem(
              emoji: '🌱',
              title: 'تمرین متناسب با کودک',
              body:
                  'بعد از سه جواب درست پیاپی در تلاش اول، الگوها بلندتر می‌شوند. اگر اشتباه کنی، ستون راهنما روشن می‌شود.'),
        ]),
    WhatsNewSection(
        id: 'journeys',
        title: 'با فندقی همسفر شو',
        emoji: '🚂',
        color: Color(0xFF116D70),
        items: [
          WhatsNewItem(
              emoji: '🎟️',
              title: 'هشت بلیت برای هشت سفر',
              body:
                  'روی قطار صفحهٔ اصلی بزن. در هر قصه سه ایستگاه هست. جواب‌ها را پیدا کن و برای هر سفر یک مهر بگیر.'),
          WhatsNewItem(
              emoji: '🌱',
              title: 'از همان‌جا ادامه بده',
              body:
                  'اگر وسط قصه برگردی، ایستگاهت برای دفعهٔ بعد می‌ماند. هر کودک دفتر سفر خودش را دارد.'),
          WhatsNewItem(
              emoji: '🍎',
              title: 'شمارش با انگشت',
              body:
                  'در بازی شمارش خوش، هر شکل را لمس کن تا شماره بگیرد. هیچ شکلی دو بار شمرده نمی‌شود.'),
          WhatsNewItem(
              emoji: '🏡',
              title: 'برای خانواده‌ها',
              body:
                  'در کارنامه، تعداد تمرین و پاسخ درست در تلاش اول را جدا ببینید. پایان هر سفر هم یک بازی برای خانه هست.'),
        ]),
  ];
}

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
