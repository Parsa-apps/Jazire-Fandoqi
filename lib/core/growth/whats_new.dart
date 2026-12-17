import 'package:flutter/material.dart';

class WhatsNew {
  WhatsNew._();
  static const String version = '۸.۴.۰';
  static const String versionName = 'باغ پروانه‌ها';
  static const String buildNumber = '+۳۵';
  static const List<WhatsNewSection> sections = [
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
