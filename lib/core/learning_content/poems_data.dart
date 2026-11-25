import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════
/// 🎶 POEMS DATA — شعرهای کودکانه و ریتمیک جزیره فندقی
///
/// همهٔ شعرها متنِ اورجینالِ کودکانه هستند (نه بازنویسی آثار
/// دارای حق نشر)؛ کوتاه، خوش‌آهنگ و با یک پیام تربیتی نرم.
///
/// صوت:
///   مسیر پیش‌فرض هر شعر `assets/audio/poems/poem_<id>.mp3` است.
///   وقتی فایل ضبط‌شده (خوانش بچگانه) داخل اپ باشد همان پخش می‌شود؛
///   در غیر این صورت صفحهٔ شعر با TTS فارسیِ دستگاه متن را می‌خواند
///   (همان الگوی fallback قصه‌ها). پس هیچ شعری بدون صدا نمی‌ماند.
///
/// دسترسی: قانون «نیمهٔ رایگان، نیمهٔ کامل» — ۱۲ شعرِ نخست رایگان،
///   ۱۲ شعرِ دوم با نسخهٔ کامل (`ContentAccessPolicy.isPoemFree`).
/// ═══════════════════════════════════════════════════════

class Poem {
  final String id;
  final String title;
  final String subtitle;
  final String coverEmoji;
  final Color themeColor;
  final LinearGradient gradient;

  /// بیت‌ها/خطوط شعر برای نمایش و خوانش.
  final List<String> lines;

  /// پیام کوتاه تربیتی پایین صفحه.
  final String message;

  /// برچسب سنی پیشنهادی (فقط نمایشی).
  final String ageLabel;

  const Poem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coverEmoji,
    required this.themeColor,
    required this.gradient,
    required this.lines,
    required this.message,
    this.ageLabel = '۳ تا ۸ سال',
  });

  /// مسیر فایل خوانش ضبط‌شده — اگر وجود نداشته باشد صفحه از TTS استفاده می‌کند.
  String get audioAsset => 'assets/audio/poems/poem_$id.mp3';

  /// متن کامل برای خوانش TTS (بدون خط خالی، با مکث کوتاه بین خطوط).
  String get spokenText => lines.where((line) => line.trim().isNotEmpty).join('. ');
}

class PoemsData {
  static const List<Poem> all = <Poem>[
    Poem(
      id: 'ball',
      title: 'توپ قلقلی',
      subtitle: 'بازی و تحرک، شادی بچه‌ها',
      coverEmoji: '⚽',
      themeColor: Color(0xFF2E7D32),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFF81C784)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'توپ قلقلی، گرد و قشنگ',
        'روی زمین، می‌زنی قشنگ',
        'یک بزنم، هوا بری',
        'تو بچرخی، من بپرم',
        'بازی با تو، خنده داره',
        'سالم و شاد، می‌مونه یار',
      ],
      message: 'بازی و تحرک روزانه، بدن را قوی و دل را شاد می‌کند.',
    ),
    Poem(
      id: 'rain',
      title: 'باران بهاری',
      subtitle: 'صدای نرم باران و سبزی طبیعت',
      coverEmoji: '🌧️',
      themeColor: Color(0xFF0277BD),
      gradient: LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF4FC3F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'نم نم بارون، می‌باره',
        'روی گل‌ها، می‌چکه',
        'ابر سفید، گریه می‌کنه',
        'باغچه‌ها رو، سیراب می‌کنه',
        'قطره قطره، دونه دونه',
        'سبز می‌شه، هر دونه',
      ],
      message: 'آب باران هدیه‌ای است که به گل‌ها و درختان زندگی می‌بخشد.',
    ),
    Poem(
      id: 'cat',
      title: 'گربه کوچولو',
      subtitle: 'مهربانی با حیوان‌ها',
      coverEmoji: '🐱',
      themeColor: Color(0xFFEF6C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFCC80)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'گربه نازم، میو میو',
        'پنجه نرم، مو به مو',
        'می‌پره آروم، از دیوار',
        'می‌نشینه، کنار یار',
        'یک کاسه شیر، براش بذار',
        'نوازشش کن، بی‌آزار',
      ],
      message: 'با حیوان‌ها مهربان باشیم و از غذا و آب مواظبتشان کنیم.',
    ),
    Poem(
      id: 'mother',
      title: 'دست‌های مادر',
      subtitle: 'سپاس از مهر مادر',
      coverEmoji: '💐',
      themeColor: Color(0xFFC2185B),
      gradient: LinearGradient(
        colors: [Color(0xFF880E4F), Color(0xFFF48FB1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'دست مادر، مثل گل',
        'گرم و نرم، مثل دل',
        'می‌کشه دستم، رو سرِ من',
        'می‌خونه قصه، برای من',
        'ممنونم، ای مادرِ من',
        'بهترینی، در کل جهان',
      ],
      message: 'سپاس‌گزاری از مهر مادر و پدر، از اولین خوبی‌های کودکی است.',
    ),
    Poem(
      id: 'star',
      title: 'ستاره‌ها',
      subtitle: 'نشانه‌های زیبای آسمان شب',
      coverEmoji: '⭐',
      themeColor: Color(0xFF5E35B1),
      gradient: LinearGradient(
        colors: [Color(0xFF311B92), Color(0xFF9575CD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'شده شب، آسمان تیره',
        'ستاره‌ها، هر یکی چیره',
        'چشمک می‌زنن، از دور',
        'مثل چراغ، روی بلور',
        'ماه هم، اومده بالا',
        'شب قشنگه، با این‌ها',
      ],
      message: 'آسمان شب پر از نشانه‌های زیباست؛ کنجکاوی‌ات را حفظ کن.',
    ),
    Poem(
      id: 'spring',
      title: 'بهار آمد',
      subtitle: 'نو شدن طبیعت و شکوفه‌ها',
      coverEmoji: '🌸',
      themeColor: Color(0xFFD81B60),
      gradient: LinearGradient(
        colors: [Color(0xFFAD1457), Color(0xFFF8BBD0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'بهار اومد، خوش اومد',
        'سرما رفت، گل در اومد',
        'درختا، شکوفه کردن',
        'پرستوها، برگشتن',
        'بوی خاک، توی هوا',
        'شادی اومده، همه‌جا',
      ],
      message: 'هر بهار یادآور شروع دوباره و زیبایی طبیعت است.',
    ),
    Poem(
      id: 'butterfly',
      title: 'پروانه رنگی',
      subtitle: 'آزادی و لطافت پرواز',
      coverEmoji: '🦋',
      themeColor: Color(0xFF00838F),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF80DEEA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'پروانه، با بال رنگی',
        'می‌پره، شاد و قشنگی',
        'روی گل، می‌شینه آروم',
        'می‌چشه، شهد گلون',
        'بال‌هات، نقاشی‌ان',
        'لطیف و نرم، مثل بارون',
      ],
      message: 'موجودات ظریف را با احتیاط نگاه کنیم؛ طبیعت امانت است.',
    ),
    Poem(
      id: 'fandoghi',
      title: 'فندقی شاد',
      subtitle: 'یادگیری در کنار دوست فندقی',
      coverEmoji: '🌰',
      themeColor: Color(0xFFF57C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFB74D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'فندقی، دوست کوچیک',
        'هم‌بازی، هم درس و فیک',
        'با هم حرف، یاد می‌گیریم',
        'شعر و قصه، می‌گیریم',
        'هر روز، یک چیزِ نو',
        'شاد و خندون، پیش همو',
      ],
      message: 'یادگیری وقتی شاد باشد، هیچ‌وقت فراموش نمی‌شود.',
    ),

    // ── افزودهٔ بستهٔ محتوایی ۹.۰ ───────────────────────────────────────
    // همهٔ متن‌ها اورجینال و مخصوص ۳ تا ۸ سال نوشته شده‌اند؛ هر شعر یک
    // پیام تربیتی کوتاه دارد و برای خوانش TTS (یا ضبط بعدی) آماده است.
    // با افزودن این ۱۶ شعر، نیمهٔ رایگان هم از ۴ به ۱۲ شعر رسید
    // (`ContentAccessPolicy.freePoemCount`).
    Poem(
      id: 'morning',
      title: 'صبح بخیر',
      subtitle: 'شروع قشنگ یک روز',
      coverEmoji: '🌅',
      themeColor: Color(0xFFF9A825),
      gradient: LinearGradient(
        colors: [Color(0xFFF57F17), Color(0xFFFFD54F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'صبح شده، پرنده خونه',
        'خورشید، یه بالونه',
        'سلام ماما، سلام بابا',
        'سلام به همه دوستِ ما',
        'دست و صورتم، می‌شورم',
        'تمیز و خوشگل، می‌پوشم',
      ],
      message: 'سلام کردن و مراقبت از خود، روز را قشنگ شروع می‌کند.',
      ageLabel: '۳ تا ۶ سال',
    ),
    Poem(
      id: 'toothbrush',
      title: 'مسواک جادویی',
      subtitle: 'دندان‌های سالم و سفید',
      coverEmoji: '🪥',
      themeColor: Color(0xFF0097A7),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF4DD0E1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'مسواک می‌زنم، هر دو وقت',
        'صبح و شب، این کارِ نیک',
        'بالا و پایین، آروم آروم',
        'دندون‌ها، تمیز و خوش‌فرم',
        'سفید مثلِ، برفِ زمستون',
        'می‌خندم، با دندونای روشن',
      ],
      message: 'مسواک صبح و شب، دندان‌ها را از پوسیدگی نگه می‌دارد.',
      ageLabel: '۴ تا ۷ سال',
    ),
    Poem(
      id: 'water',
      title: 'آب، آبِ گوارا',
      subtitle: 'قطره‌ها را هدر ندهیم',
      coverEmoji: '💧',
      themeColor: Color(0xFF1976D2),
      gradient: LinearGradient(
        colors: [Color(0xFF0D47A1), Color(0xFF64B5F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'آب آب، گوارا',
        'میره تو دلِ، هر جا',
        'شیر آب رو، ببند عزیزم',
        'قطره قطره، نگه دار',
        'بی آب، گل‌ها پژمرده می‌شن',
        'ما بی آب، کسل و بی‌قرار',
      ],
      message: 'آب نعمت بزرگی است؛ موقع شستن دست، شیر را ببندیم.',
      ageLabel: '۴ تا ۸ سال',
    ),
    Poem(
      id: 'tree',
      title: 'درخت مهربان',
      subtitle: 'سایه، میوه و هوای پاک',
      coverEmoji: '🌳',
      themeColor: Color(0xFF388E3C),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFFA5D6A7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'درخت ایستاده، قدش بلنده',
        'لانه پرنده، بالای سرشه',
        'میوه میده، سیب و گلابی',
        'سایه‌اش خنک، تو روزِ تابستون',
        'یه نهال بکار، توِ بهار',
        'زمین لبخند، می‌زنه بهت',
      ],
      message: 'هر درختی که می‌کاریم، هوای شهر را تمیزتر می‌کند.',
      ageLabel: '۴ تا ۸ سال',
    ),
    Poem(
      id: 'book',
      title: 'کتاب دوست من',
      subtitle: 'خواندن، پرواز بدون بال',
      coverEmoji: '📖',
      themeColor: Color(0xFF5E35B1),
      gradient: LinearGradient(
        colors: [Color(0xFF4527A0), Color(0xFFB39DDB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'کتاب باز شه، قصه بیاد',
        'یه دنیای نو، تو خونه‌مونه',
        'بی‌بال پر می‌کرم، بالا بالا',
        'می‌رم سرِ، کشورِ ستاره',
        'هر شب یه صفحه، یه قدم',
        'خوندن قشنگ، کارِ منه',
      ],
      message: 'هر شب چند صفحه کتاب، خواندن را آسان و شیرین می‌کند.',
      ageLabel: '۵ تا ۸ سال',
    ),
    Poem(
      id: 'numbers',
      title: 'بشمار با من',
      subtitle: 'یک تا ده، با انگشت‌ها',
      coverEmoji: '🔢',
      themeColor: Color(0xFFEF6C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFB74D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'یک دو سه، چهار پنج شش',
        'هفت هشت و، نه و ده بریم',
        'انگشتای، دو دستم',
        'ده تا دوست، کوچولوه',
        'بشمار باهام، بلند بلند',
        'عدد یاد بگیر، شاد باشی',
      ],
      message: 'شمارش با انگشت، اولین پلِ رسیدن به ریاضی است.',
      ageLabel: '۳ تا ۶ سال',
    ),
    Poem(
      id: 'rainbow',
      title: 'هفت رنگ',
      subtitle: 'رنگین‌کمان بعد از باران',
      coverEmoji: '🌈',
      themeColor: Color(0xFF00838F),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF80DEEA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'بارون اومد و رفت، حالا',
        'رنگین‌کمان، اومده آسمون',
        'قرمز نارنجی، زرد سبز',
        'آبی نیلی، و بنفش',
        'هفت تا رنگ، دستِ هم',
        'پلِ قشنگ، شد روی ابر',
      ],
      message: 'بعد از هر سختی، زیبایی می‌آید؛ مثل رنگین‌کمان پس از باران.',
      ageLabel: '۴ تا ۸ سال',
    ),
    Poem(
      id: 'iran',
      title: 'پرچم من',
      subtitle: 'ایران، خانهٔ ماست',
      coverEmoji: '🇮🇷',
      themeColor: Color(0xFFB71C1C),
      gradient: LinearGradient(
        colors: [Color(0xFF880E4F), Color(0xFFEF9A9A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'سبز و سفید، و قرمز',
        'پرچمِ ما، زیبا و تمیز',
        'وسطش نامِ، خدا نوشته',
        'خدا اکبر، لبه‌ها آورده',
        'ایرانِ من، خانه‌ی مایی',
        'ما همه، فدای تو باشیم',
      ],
      message: 'پرچم نشانهٔ خانهٔ بزرگ ماست؛ به آن احترام می‌گذاریم.',
      ageLabel: '۵ تا ۸ سال',
    ),
    Poem(
      id: 'teacher',
      title: 'معلم مهربون',
      subtitle: 'سپاس از کسی که خواندن آموخت',
      coverEmoji: '🍎',
      themeColor: Color(0xFFAD1457),
      gradient: LinearGradient(
        colors: [Color(0xFF880E4F), Color(0xFFF48FB1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'معلم عزیزم، مهربونم',
        'تو به ما، علم دادی، آسان',
        'حرف و کلمه، یاد شد از تو',
        'خواندن و نوشتن، با نورِ تو',
        'وقتی خسته‌ام، لبخندت را',
        'می‌بینم و می‌شم، دوباره قوی',
      ],
      message: 'معلم راهنمای ماست؛ با حوصله و احترام کنارش می‌مانیم.',
      ageLabel: '۵ تا ۸ سال',
    ),
    Poem(
      id: 'father',
      title: 'شانه‌های بابا',
      subtitle: 'تکیه‌گاه محکم خانه',
      coverEmoji: '🧔',
      themeColor: Color(0xFF455A64),
      gradient: LinearGradient(
        colors: [Color(0xFF263238), Color(0xFF90A4AE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'بابا دستامو، گرفتن دو تا',
        'بردنم بالا، تا ستاره‌ها',
        'شونه‌های بابا، محکم و گرم',
        'مثلِ یه کوه، امن و بزرگ',
        'وقتی میاد، به خانه‌مون',
        'آب می‌دم، به بابای مهربون',
      ],
      message: 'قدردانی از زحمت پدر و مادر، با کارهای کوچک انجام می‌شود.',
      ageLabel: '۳ تا ۷ سال',
    ),
    Poem(
      id: 'friendship',
      title: 'دوست خوب',
      subtitle: 'مهربانی، دو برابر می‌شود',
      coverEmoji: '🤝',
      themeColor: Color(0xFF00695C),
      gradient: LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF4DB6AC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'دوست خوب، مثلِ آینه‌ست',
        'خنده رو، بهت می‌ده باز',
        'اسبابمو، باهاش تقسیم',
        'نصف نون، نصفِ هر شادی',
        'اگه بیاد، بغلش می‌کنم',
        'باهاش مهربون می‌مونم',
      ],
      message: 'ببخشید و «نوبت من» گفتن، دوستی را محکم می‌کند.',
      ageLabel: '۳ تا ۷ سال',
    ),
    Poem(
      id: 'snowman',
      title: 'آدم‌برفی',
      subtitle: 'زمستان و بازی در سرما',
      coverEmoji: '⛄',
      themeColor: Color(0xFF0277BD),
      gradient: LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF81D4FA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'برف اومده، سفید سفید',
        'باهم بریم، آدم‌برفی بسازیم',
        'یه هویج، دماغش باشه',
        'دونه دونه، چشمای سیاه',
        'کلاه و، شال‌گردن هم',
        'سرمان نمیشه، مواظب باشیم',
      ],
      message: 'بازی در برف قشنگ است؛ با کلاه و دستکش از خود مراقبت کنیم.',
      ageLabel: '۳ تا ۷ سال',
    ),
    Poem(
      id: 'seasons',
      title: 'چهار فصل',
      subtitle: 'بهار، تابستان، پاییز، زمستان',
      coverEmoji: '🍂',
      themeColor: Color(0xFFEF6C00),
      gradient: LinearGradient(
        colors: [Color(0xFFBF360C), Color(0xFFFFB300)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'بهار میاد، گل می‌ده به ما',
        'تابستون، میوه و آفتاب',
        'پاییزه، برگ‌ها زرد شده',
        'زمستون، سرما و برف و بخار',
        'چهار تا فصل، پشتِ هم میان',
        'هر کدوم، یه هدیه دارن',
      ],
      message: 'هر فصل نشانهٔ تغییر و زیبایی طبیعت است.',
      ageLabel: '۴ تا ۸ سال',
    ),
    Poem(
      id: 'kindwords',
      title: 'کلمات مهربان',
      subtitle: 'لطفاً، ممنون، ببخشید',
      coverEmoji: '💬',
      themeColor: Color(0xFF7B1FA2),
      gradient: LinearGradient(
        colors: [Color(0xFF4A148C), Color(0xFFCE93D8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'سه کلمه دارم، جادویی',
        'قشنگ و مهربون و زیبا',
        'لطفاً یعنی، با اجازه',
        'ممنونم یعنی، سپاسگزارم',
        'ببخشید هم، دل رو نرم می‌کنه',
        'رابطه‌ها رو، گرم می‌کنه',
      ],
      message: 'سه کلمهٔ جادویی: لطفاً، ممنون، ببخشید.',
      ageLabel: '۳ تا ۷ سال',
    ),
    Poem(
      id: 'tidying',
      title: 'جمع کردن اسباب‌بازی',
      subtitle: 'خانهٔ مرتب، دلِ شاد',
      coverEmoji: '🧸',
      themeColor: Color(0xFF43A047),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFF81C784)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'بازی تموم شد، حالا نوبته',
        'هر چیزی، جاش برگرده',
        'توپ بره تو، سبد بزرگ',
        'ماشین‌ها صف، بشن رو قفسه',
        'اتاق من، مرتب و تمیز',
        'خوشحال می‌شه، همه بیشتر',
      ],
      message: 'مرتب کردن وسایل، اولین تمرین مسئولیتپذیری است.',
      ageLabel: '۳ تا ۷ سال',
    ),
    Poem(
      id: 'animalsound',
      title: 'صدای کیست؟',
      subtitle: 'بازی با صدای حیوانات',
      coverEmoji: '🐮',
      themeColor: Color(0xFF6D4C41),
      gradient: LinearGradient(
        colors: [Color(0xFF4E342E), Color(0xFFA1887F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      lines: <String>[
        'گاو می‌گه: مااااا',
        'گربه می‌گه: میو میو',
        'سگ می‌گه: هاپ هاپ',
        'مرغ می‌گه: قوقو قوقو',
        'خروس، سحرخیزِ ماست',
        'قار قار، کلاغه، چه شلوغ',
      ],
      message: 'صدای حیوانات را یاد بگیر و نام هر کدام را بلند بگو.',
      ageLabel: '۳ تا ۶ سال',
    ),
  ];

  static Poem? byId(String id) {
    for (final poem in all) {
      if (poem.id == id) return poem;
    }
    return null;
  }
}
