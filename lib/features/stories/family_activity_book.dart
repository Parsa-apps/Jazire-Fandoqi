/// Original offline activities: no child data, ads, network or audio claims.
class IslandPuzzle {
  const IslandPuzzle(this.title, this.steps);
  final String title;
  final List<String> steps;
}

class BedtimeCard {
  const BedtimeCard(this.title, this.emoji, this.poem, this.prompt);
  final String title, emoji, poem, prompt;
}

abstract final class FamilyActivityBook {
  static const puzzles = [
    IslandPuzzle('کاشتن یک دانه',
        ['🌰 دانه را در خاک بگذار', '💧 کمی آب بده', '🌱 جوانه را تماشا کن']),
    IslandPuzzle('خانهٔ پرنده', [
      '🪵 شاخه‌های افتاده را جمع کن',
      '🪺 لانه را بساز',
      '🐦 پرنده کنار لانه بنشیند'
    ]),
    IslandPuzzle('نقاشی رنگین‌کمان', [
      '📄 کاغذ آماده کن',
      '🖍️ رنگ‌ها را بکش',
      '🖼️ نقاشی را روی دیوار بگذار'
    ]),
    IslandPuzzle('آماده شدن برای خواب', [
      '🪥 دندان‌ها را مسواک بزن',
      '📖 قصهٔ شب را بخوان',
      '🌙 چراغ را خاموش کن'
    ]),
    IslandPuzzle('پیک‌نیک جنگلی', [
      '🧺 خوراکی‌ها را آماده کن',
      '🍎 کنار خانواده خوراکی بخور',
      '♻️ زباله‌ها را جمع کن'
    ]),
    IslandPuzzle('نامهٔ دوستی',
        ['✏️ نامه را بنویس', '✉️ در پاکت بگذار', '💌 به دوستت بده']),
  ];
  static const bedtime = [
    BedtimeCard(
        'ماه پشت پنجره',
        '🌙',
        'ماه کوچولو پشت شیشه\nنور نقره‌ایش آرام می‌شه\nفندقی چشماتو ببند\nخواب قشنگت می‌رسه',
        'با هم یک اتفاق خوب امروز را یاد کنیم.'),
    BedtimeCard(
        'برگ و باد',
        '🍃',
        'برگ کوچیک روی شاخه\nتوی باد آروم می‌رقصه\nشب که آمد روی باغ\nبرگ هم از خواب می‌پرسه',
        'با صدای آرام یک قصهٔ کوتاه برای هم تعریف کنیم.'),
    BedtimeCard(
        'جوجهٔ خواب‌آلود',
        '🐣',
        'جوجه کوچولو خسته شد\nزیر پرش گرم و راحت شد\nستاره گفت شب بخیر\nآسمون پر از خاطره شد',
        'فردا دوست داری چه چیز تازه‌ای یاد بگیری؟'),
    BedtimeCard(
        'دل گرم جنگل',
        '🦔',
        'نور ستاره روی زمین\nجنگل آرام و نازنین\nدوستای خوب خوابیدن\nتا صبح تازه را ببینن',
        'یک نفر را که امروز مهربان بود به یاد بیاوریم.'),
  ];
}
