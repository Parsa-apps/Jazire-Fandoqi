import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════
/// 🕌 QURAN DATA — قرآن کودک: سوره‌های کوتاه جزء ۳۰
///
/// متن عربی با اعراب کامل و معنی ساده و کودک‌فهم فارسی برای
/// هر آیه. تلاوت فقط از فایل‌های ضبط‌شدهٔ رسمی پخش می‌شود:
///   assets/audio/quran/quran_<id>.mp3
///
/// ⚠️ خط‌مشی صوتی: برخلاف شعر، برای متن عربیِ قرآن هرگز به
/// TTS دستگاه نمی‌افتیم (تلفظ نادرستِ اعراب و لحن نامناسب
/// مجاز نیست). اگر فایل تلاوت هنوز داخل اپ نباشد، صفحه متن و
/// معنی را نشان می‌دهد و دکمهٔ صدا وضعیت «به‌زودی» می‌گیرد.
/// ═══════════════════════════════════════════════════════

class SurahVerse {
  /// متن عربی اعراب‌دار آیه.
  final String arabic;

  /// معنی ساده و کودک‌فهم فارسی.
  final String meaning;

  const SurahVerse({required this.arabic, required this.meaning});
}

class Surah {
  final String id;

  /// نام عربی سوره (مثلاً سُورَةُ الإِخْلَاص).
  final String arabicName;

  /// نام فارسی سوره.
  final String persianName;

  /// مکی یا مدنی.
  final String revelation;

  final String coverEmoji;
  final Color themeColor;
  final LinearGradient gradient;

  /// آیه‌ها (به ترتیب، بدون بسمهٔ سرصفحه).
  final List<SurahVerse> verses;

  /// آیا بسمه به‌صورت سرصفحهٔ جدا نشان داده شود؟
  /// در فاتحه بسمه خودش آیهٔ اول است؛ پس سرصفحه ندارد.
  final bool showBasmalaHeader;

  const Surah({
    required this.id,
    required this.arabicName,
    required this.persianName,
    required this.revelation,
    required this.coverEmoji,
    required this.themeColor,
    required this.gradient,
    required this.verses,
    this.showBasmalaHeader = true,
  });

  /// بسمه‌الله الرحمن الرحیم برای سرصفحهٔ سوره‌ها.
  static const String basmala = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  int get verseCount => verses.length;

  /// مسیر فایل تلاوت رسمی (ممکن است هنوز باندل نشده باشد).
  String get audioAsset => 'assets/audio/quran/quran_$id.mp3';

  String get subtitle => '$revelation · ${verses.length} آیه';
}

class QuranData {
  static const List<Surah> all = <Surah>[
    // ۱) حمد
    Surah(
      id: 'fatiha',
      arabicName: 'سُورَةُ الفَاتِحَة',
      persianName: 'سوره حمد',
      revelation: 'مکی',
      coverEmoji: '🕌',
      themeColor: Color(0xFF00695C),
      gradient: LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF80CBC4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      showBasmalaHeader: false,
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          meaning: 'به نام خدای مهربانِ بخشنده.',
        ),
        SurahVerse(
          arabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          meaning: 'همهٔ ستایش‌ها مخصوص خداست؛ پروردگار همهٔ جهانیان.',
        ),
        SurahVerse(
          arabic: 'الرَّحْمَٰنِ الرَّحِيمِ',
          meaning: 'خدایی که بسیار مهربان و بخشنده است.',
        ),
        SurahVerse(
          arabic: 'مَالِكِ يَوْمِ الدِّينِ',
          meaning: 'صاحب و پادشاه روز جزا.',
        ),
        SurahVerse(
          arabic: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          meaning: 'فقط تو را می‌پرستیم و فقط از تو کمک می‌گیریم.',
        ),
        SurahVerse(
          arabic: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          meaning: 'ما را به راه راست هدایت کن.',
        ),
        SurahVerse(
          arabic:
              'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          meaning: 'راه کسانی که به آن‌ها نعمت دادی؛ نه راه گمراهان.',
        ),
      ],
    ),

    // ۲) اخلاص
    Surah(
      id: 'ikhlas',
      arabicName: 'سُورَةُ الإِخْلَاص',
      persianName: 'سوره اخلاص',
      revelation: 'مکی',
      coverEmoji: '☝️',
      themeColor: Color(0xFF1565C0),
      gradient: LinearGradient(
        colors: [Color(0xFF0D47A1), Color(0xFF90CAF9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          meaning: 'بگو: او خدای یکتا است.',
        ),
        SurahVerse(
          arabic: 'اللَّهُ الصَّمَدُ',
          meaning: 'خدایی که همه به او نیاز دارند و او از همه بی‌نیاز است.',
        ),
        SurahVerse(
          arabic: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          meaning: 'نه فرزندی دارد و نه فرزند کسی است.',
        ),
        SurahVerse(
          arabic: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
          meaning: 'و هیچ‌کس مانند و همتای او نیست.',
        ),
      ],
    ),

    // ۳) فلق
    Surah(
      id: 'falaq',
      arabicName: 'سُورَةُ الفَلَق',
      persianName: 'سوره فلق',
      revelation: 'مکی',
      coverEmoji: '🌅',
      themeColor: Color(0xFF6A1B9A),
      gradient: LinearGradient(
        colors: [Color(0xFF4A148C), Color(0xFFCE93D8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
          meaning: 'بگو: به پروردگار سپیده‌دم پناه می‌برم.',
        ),
        SurahVerse(
          arabic: 'مِن شَرِّ مَا خَلَقَ',
          meaning: 'از شرّ هر چیزی که آفریده است.',
        ),
        SurahVerse(
          arabic: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
          meaning: 'و از شرّ شبِ تاریک وقتی فرا می‌رسد.',
        ),
        SurahVerse(
          arabic: 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
          meaning: 'و از شرّ کسانی که در گره‌ها می‌دمند.',
        ),
        SurahVerse(
          arabic: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
          meaning: 'و از شرّ حسود وقتی حسادت می‌کند.',
        ),
      ],
    ),

    // ۴) ناس
    Surah(
      id: 'nas',
      arabicName: 'سُورَةُ النَّاس',
      persianName: 'سوره ناس',
      revelation: 'مکی',
      coverEmoji: '🤲',
      themeColor: Color(0xFF283593),
      gradient: LinearGradient(
        colors: [Color(0xFF1A237E), Color(0xFF9FA8DA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          meaning: 'بگو: به پروردگار مردم پناه می‌برم.',
        ),
        SurahVerse(
          arabic: 'مَلِكِ النَّاسِ',
          meaning: 'پادشاه و سرپرست مردم.',
        ),
        SurahVerse(
          arabic: 'إِلَٰهِ النَّاسِ',
          meaning: 'معبود و خدای مردم.',
        ),
        SurahVerse(
          arabic: 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
          meaning: 'از شرّ وسوسه‌گری که عقب می‌نشیند.',
        ),
        SurahVerse(
          arabic: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
          meaning: 'همان که در سینه‌های مردم وسوسه می‌کند.',
        ),
        SurahVerse(
          arabic: 'مِنَ الْجِنَّةِ وَالنَّاسِ',
          meaning: 'چه از جنس پنهان و چه از جنس مردم.',
        ),
      ],
    ),

    // ۵) کوثر
    Surah(
      id: 'kawthar',
      arabicName: 'سُورَةُ الكَوْثَر',
      persianName: 'سوره کوثر',
      revelation: 'مکی',
      coverEmoji: '💧',
      themeColor: Color(0xFF00838F),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF80DEEA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
          meaning: 'ما به تو کوثر (خیر و نعمت فراوان) عطا کردیم.',
        ),
        SurahVerse(
          arabic: 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
          meaning: 'پس برای پروردگارت نماز بخوان و قربانی کن.',
        ),
        SurahVerse(
          arabic: 'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
          meaning: 'همان که با تو دشمنی دارد، خود بی‌نام و نشان است.',
        ),
      ],
    ),

    // ۶) عصر
    Surah(
      id: 'asr',
      arabicName: 'سُورَةُ العَصْر',
      persianName: 'سوره عصر',
      revelation: 'مکی',
      coverEmoji: '⏳',
      themeColor: Color(0xFFAD1457),
      gradient: LinearGradient(
        colors: [Color(0xFF880E4F), Color(0xFFF48FB1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'وَالْعَصْرِ',
          meaning: 'سوگند به زمان.',
        ),
        SurahVerse(
          arabic: 'إِنَّ الْإِنسَانَ لَفِي خُسْرٍ',
          meaning: 'که انسان‌ها همه در زیان هستند.',
        ),
        SurahVerse(
          arabic:
              'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
          meaning:
              'مگر کسانی که ایمان آوردند و کار خوب انجام دادند و همدیگر را به حق و صبر سفارش کردند.',
        ),
      ],
    ),

    // ۷) نصر
    Surah(
      id: 'nasr',
      arabicName: 'سُورَةُ النَّصْر',
      persianName: 'سوره نصر',
      revelation: 'مدنی',
      coverEmoji: '🕊️',
      themeColor: Color(0xFF2E7D32),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFFA5D6A7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
          meaning: 'وقتی یاری خدا و پیروزی فرا می‌رسد.',
        ),
        SurahVerse(
          arabic:
              'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
          meaning: 'و می‌بینی مردم دسته‌دسته به دین خدا وارد می‌شوند.',
        ),
        SurahVerse(
          arabic:
              'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ ۚ إِنَّهُ كَانَ تَوَّابًا',
          meaning: 'پس با ستایش پروردگارت تسبیح بگو و از او آمرزش بخواه که بسیار توبه‌پذیر است.',
        ),
      ],
    ),

    // ۸) فیل
    Surah(
      id: 'fil',
      arabicName: 'سُورَةُ الفِيل',
      persianName: 'سوره فیل',
      revelation: 'مکی',
      coverEmoji: '🐘',
      themeColor: Color(0xFF4E342E),
      gradient: LinearGradient(
        colors: [Color(0xFF3E2723), Color(0xFFBCAAA4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ',
          meaning: 'آیا ندیدی پروردگارت با اصحاب فیل چه کرد؟',
        ),
        SurahVerse(
          arabic: 'أَلَمْ يَجْعَلْ كَيْدَهُمْ فِي تَضْلِيلٍ',
          meaning: 'آیا نقشه‌شان را بی‌اثر و گمراه‌کننده نساخت؟',
        ),
        SurahVerse(
          arabic: 'وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيلَ',
          meaning: 'و پرندگانی دسته‌دسته بر سرشان فرستاد.',
        ),
        SurahVerse(
          arabic: 'تَرْمِيهِم بِحِجَارَةٍ مِّن سِجِّيلٍ',
          meaning: 'که با سنگ‌هایی از گل پخته به آن‌ها حمله می‌کردند.',
        ),
        SurahVerse(
          arabic: 'فَجَعَلَهُمْ كَعَصْفٍ مَّأْكُولٍ',
          meaning: 'پس آن‌ها را مثل کاه جویده‌شده در هم شکست.',
        ),
      ],
    ),

    // ══════ افزودهٔ بستهٔ محتوایی ۹.۰: ۸ سورهٔ کوتاه دیگر از جزء ۳۰ ══════
    // ترتیب، همان ترتیبِ آموختن در مهدکودک‌هاست: اول سوره‌های بسیار کوتاه،
    // بعد سوره‌های بلندتر. معناها ساده و کودک‌فهم نوشته شده‌اند.
    // ۹) قدر
    Surah(
      id: 'qadr',
      arabicName: 'سُورَةُ القَدْر',
      persianName: 'سوره قدر',
      revelation: 'مکی',
      coverEmoji: '🌟',
      themeColor: Color(0xFF283593),
      gradient: LinearGradient(
        colors: [Color(0xFF1A237E), Color(0xFF7986CB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'إِنَّا أَنزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ',
          meaning: 'ما قرآن را در شبِ قدر نازل کردیم.',
        ),
        SurahVerse(
          arabic: 'وَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ',
          meaning: 'می‌دانی شبِ قدر چیست؟',
        ),
        SurahVerse(
          arabic: 'لَيْلَةُ الْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ',
          meaning: 'شبِ قدر از هزار ماه بهتر است.',
        ),
        SurahVerse(
          arabic:
              'تَنَزَّلُ الْمَلَائِكَةُ وَالرُّوحُ فِيهَا بِإِذْنِ رَبِّهِم مِّن كُلِّ أَمْرٍ',
          meaning:
              'فرشتگان در آن شب، به اجازهٔ خدا، برای هر کاری پایین می‌آیند.',
        ),
        SurahVerse(
          arabic: 'سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ',
          meaning: 'آن شب تا صبح، همه‌جا آرامش و سلامتی است.',
        ),
      ],
    ),

    // ۱۰) تین
    Surah(
      id: 'tin',
      arabicName: 'سُورَةُ التِّين',
      persianName: 'سوره تین',
      revelation: 'مکی',
      coverEmoji: '🌿',
      themeColor: Color(0xFF558B2F),
      gradient: LinearGradient(
        colors: [Color(0xFF33691E), Color(0xFFAED581)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'وَالتِّينِ وَالزَّيْتُونِ',
          meaning: 'سوگند به میوهٔ تین (انگور و توت) و زیتون.',
        ),
        SurahVerse(
          arabic: 'وَطُورِ سِينِينَ',
          meaning: 'و سوگند به کوهِ طور.',
        ),
        SurahVerse(
          arabic: 'وَهَٰذَا الْبَلَدِ الْأَمِينِ',
          meaning: 'و سوگند به این شهرِ امن.',
        ),
        SurahVerse(
          arabic: 'لَقَدْ خَلَقْنَا الْإِنسَانَ فِي أَحْسَنِ تَقْوِيمٍ',
          meaning: 'منش انسان را در بهترین و زیباترین شکل آفریدیم.',
        ),
        SurahVerse(
          arabic: 'ثُمَّ رَدَدْنَاهُ أَسْفَلَ سَافِلِينَ',
          meaning: 'سپس برخی را به پست‌ترین جای ممکن برگرداندیم.',
        ),
        SurahVerse(
          arabic:
              'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ فَلَهُمْ أَجْرٌ غَيْرُ مَمْنُونٍ',
          meaning:
              'مگر کسانی که ایمان آوردند و کارهای خوب کردند؛ آنان پاداشی بی‌پایان دارند.',
        ),
        SurahVerse(
          arabic: 'فَمَا يُكَذِّبُكَ بَعْدُ بِالدِّينِ',
          meaning: 'پس بعد از این نشانه‌ها، چه چیزی تو را انکار می‌کند؟',
        ),
        SurahVerse(
          arabic: 'أَلَيْسَ اللَّهُ بِأَحْكَمِ الْحَاكِمِينَ',
          meaning: 'آیا خدا داناترین داورندگان نیست؟',
        ),
      ],
    ),

    // ۱۱) قریش
    Surah(
      id: 'quraysh',
      arabicName: 'سُورَةُ قُرَيْش',
      persianName: 'سوره قریش',
      revelation: 'مکی',
      coverEmoji: '🕋',
      themeColor: Color(0xFF37474F),
      gradient: LinearGradient(
        colors: [Color(0xFF263238), Color(0xFF90A4AE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'لِإِيلَافِ الْقُرَيْشِ',
          meaning: 'به‌خاطر قومِ قُریش و آشناییِ آنان با سفرها.',
        ),
        SurahVerse(
          arabic: 'إِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ',
          meaning: 'آشنایی‌شان با سفرهای زمستان و تابستان.',
        ),
        SurahVerse(
          arabic: 'فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ',
          meaning: 'پس پروردگار این خانه (کعبه) را بپرستند.',
        ),
        SurahVerse(
          arabic: 'الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ',
          meaning:
              'خدایی که آنان را از گرسنگی سیر کرد و از ترس، ایمنشان داشت.',
        ),
      ],
    ),

    // ۱۲) همزه
    Surah(
      id: 'humazah',
      arabicName: 'سُورَةُ الهُمَزَة',
      persianName: 'سوره همزه',
      revelation: 'مکی',
      coverEmoji: '👂',
      themeColor: Color(0xFF6A1B9A),
      gradient: LinearGradient(
        colors: [Color(0xFF4A148C), Color(0xFFBA68C8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'وَيْلٌ لِّكُلِّ هُمَزَةٍ لُّمَزَةٍ',
          meaning: 'وای بر کسی که عیب مردم را بگیرد و پشت سرشان بد بگوید.',
        ),
        SurahVerse(
          arabic: 'الَّذِي جَمَعَ مَالًا وَعَدَّدَهُ',
          meaning: 'آن‌که مال جمع کرد و بارها شمرد و به آن افتخار کرد.',
        ),
        SurahVerse(
          arabic: 'يَحْسَبُ أَنَّ مَالَهُ أَخْلَدَهُ',
          meaning: 'فکر می‌کند پولش او را همیشه زنده نگه می‌دارد.',
        ),
        SurahVerse(
          arabic: 'كَلَّا ۖ لَيُنبَذَنَّ فِي الْحُطَمَةِ',
          meaning: 'هرگز چنین نیست؛ او به کیفری سخت افکنده می‌شود.',
        ),
        SurahVerse(
          arabic: 'وَمَا أَدْرَاكَ مَا الْحُطَمَةُ',
          meaning: 'می‌دانی آن کیفر سخت چیست؟',
        ),
        SurahVerse(
          arabic: 'نَارُ اللّهِ الْمُوقَدَةُ',
          meaning: 'آتشی که خدا برافروخته است.',
        ),
        SurahVerse(
          arabic: 'الَّتِي تَطَّلِعُ عَلَى الْأَفْئِدَةِ',
          meaning: 'آتشی که حتی به دل‌ها هم می‌رسد.',
        ),
        SurahVerse(
          arabic: 'إِنَّهَا عَلَيْهِم مُّؤْصَدَةٌ',
          meaning: 'درهای آن بر روی آنان بسته شده است.',
        ),
        SurahVerse(
          arabic: 'فِي عَمَدٍ مُّمَدَّدَةٍ',
          meaning: 'و آنان را به ستون‌های کشیده بسته‌اند.',
        ),
      ],
    ),

    // ۱۳) ضحی
    Surah(
      id: 'duha',
      arabicName: 'سُورَةُ الضُّحَى',
      persianName: 'سوره ضحی',
      revelation: 'مکی',
      coverEmoji: '☀️',
      themeColor: Color(0xFFEF6C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFCC80)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'وَالضُّحَىٰ',
          meaning: 'سوگند به روشناییِ سپیده‌دم.',
        ),
        SurahVerse(
          arabic: 'وَاللَّيْلِ إِذَا سَجَىٰ',
          meaning: 'و سوگند به شب، آنگاه که آرام می‌شود.',
        ),
        SurahVerse(
          arabic: 'مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَىٰ',
          meaning: 'پروردگارت تو را رها نکرد و از تو دل‌تنگ هم نشد.',
        ),
        SurahVerse(
          arabic: 'وَلَلْآخِرَةُ خَيْرٌ لَّكَ مِنَ الْأُولَىٰ',
          meaning: 'و زندگیِ آخرت برای تو بهتر از این زندگی است.',
        ),
        SurahVerse(
          arabic: 'وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ',
          meaning: 'به‌زودی پروردگارت آن‌قدر به تو می‌دهد که خوشحال شوی.',
        ),
        SurahVerse(
          arabic: 'أَلَمْ يَجِدْكَ يَتِيمًا فَآوَىٰ',
          meaning: 'مگر تو را بی‌پدر یافت و پناهمان کرد؟',
        ),
        SurahVerse(
          arabic: 'وَوَجَدَكَ ضَالًّا فَهَدَىٰ',
          meaning: 'و راه را نیافته بودی، پس راهنماییت کرد.',
        ),
        SurahVerse(
          arabic: 'وَوَجَدَكَ عَائِلًا فَأَغْنَىٰ',
          meaning: 'و بی‌چیز یافتت، پس بی‌نیازت کرد.',
        ),
        SurahVerse(
          arabic: 'فَأَمَّا الْيَتِيمَ فَلَا تَقْهَرْ',
          meaning: 'پس با کودک بی‌سرپرست سختی نکن.',
        ),
        SurahVerse(
          arabic: 'وَأَمَّا السَّائِلَ فَلَا تَنْهَرْ',
          meaning: 'و کمک‌خواه را با سختی پس مزن.',
        ),
        SurahVerse(
          arabic: 'وَأَمَّا بِنِعْمَةِ رَبِّكَ فَحَدِّثْ',
          meaning: 'و نعمت‌های پروردگارت را بازگو و شکر کن.',
        ),
      ],
    ),

    // ۱۴) شرح
    Surah(
      id: 'sharh',
      arabicName: 'سُورَةُ الشَّرْح',
      persianName: 'سوره شرح',
      revelation: 'مکی',
      coverEmoji: '💛',
      themeColor: Color(0xFF00838F),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF4DD0E1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ',
          meaning: 'مگر سینه‌ات را برایت گشاده نکردیم؟',
        ),
        SurahVerse(
          arabic: 'وَوَضَعْنَا عَنكَ وِزْرَكَ',
          meaning: 'و بارِ سنگینت را از دوشت برنداشتیم؟',
        ),
        SurahVerse(
          arabic: 'الَّذِي أَنقَضَ ظَهْرَكَ',
          meaning: 'همان باری که کمرت را خسته کرده بود.',
        ),
        SurahVerse(
          arabic: 'وَرَفَعْنَا لَكَ ذِكْرَكَ',
          meaning: 'و نامت را بلند و آبرومند کردیم.',
        ),
        SurahVerse(
          arabic: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
          meaning: 'پس یقیناً با هر سختی، آسانی است.',
        ),
        SurahVerse(
          arabic: 'إِنَّ مَعَ الْعُسْرِ يُسْرًا',
          meaning: 'آری، با هر سختی، آسانی است.',
        ),
        SurahVerse(
          arabic: 'فَإِذَا فَرَغْتَ فَانصَبْ',
          meaning: 'وقتی کاری تمام شد، خود را به کارِ خوب مشغول کن.',
        ),
        SurahVerse(
          arabic: 'وَإِلَىٰ رَبِّكَ فَارْغَبْ',
          meaning: 'و همهٔ امیدت به پروردگارت باشد.',
        ),
      ],
    ),

    // ۱۵) زلزلة
    Surah(
      id: 'zalzalah',
      arabicName: 'سُورَةُ الزَّلْزَلَة',
      persianName: 'سوره زلزله',
      revelation: 'مدنی',
      coverEmoji: '🌍',
      themeColor: Color(0xFF4E342E),
      gradient: LinearGradient(
        colors: [Color(0xFF3E2723), Color(0xFF8D6E63)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'إِذَا زُلْزِلَتِ الْأَرْضُ زِلْزَالَهَا',
          meaning: 'آنگاه که زمین به لرزه درآید.',
        ),
        SurahVerse(
          arabic: 'وَأَخْرَجَتِ الْأَرْضُ أَثْقَالَهَا',
          meaning: 'و زمین هرچه در درونش است بیرون بیاورد.',
        ),
        SurahVerse(
          arabic: 'وَقَالَ الْإِنسَانُ مَا لَهَا',
          meaning: 'و انسان بگوید: چرا این‌طور شده است؟',
        ),
        SurahVerse(
          arabic: 'يَوْمَئِذٍ تُحَدِّثُ أَخْبَارَهَا',
          meaning: 'در آن روز، زمین گزارش کارهای ما را می‌گوید.',
        ),
        SurahVerse(
          arabic: 'بِأَنَّ رَبَّكَ أَوْحَىٰ لَهَا',
          meaning: 'زیرا پروردگارت به این فرمان داده است.',
        ),
        SurahVerse(
          arabic: 'يَوْمَئِذٍ يَصْدُرُ النَّاسُ أَشْتَاتًا لِّيُرَوْا أَعْمَالَهُمْ',
          meaning:
              'در آن روز مردم دسته‌دسته بیرون می‌آیند تا کارهاشان را ببینند.',
        ),
        SurahVerse(
          arabic: 'فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُ',
          meaning: 'پس هر کس به اندازهٔ یک ذره نیکی کند، آن را می‌بیند.',
        ),
        SurahVerse(
          arabic: 'وَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ شَرًّا يَرَهُ',
          meaning: 'و هر کس به اندازهٔ یک ذره بدی کند، آن را می‌بیند.',
        ),
      ],
    ),

    // ۱۶) ماعون
    Surah(
      id: 'maun',
      arabicName: 'سُورَةُ المَاعُون',
      persianName: 'سوره ماعون',
      revelation: 'مکی',
      coverEmoji: '🤲',
      themeColor: Color(0xFF2E7D32),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFF81C784)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      verses: <SurahVerse>[
        SurahVerse(
          arabic: 'أَرَأَيْتَ الَّذِي يُكَذِّبُ بِالدِّينِ',
          meaning: 'دیدی آن کسی که روزِ حساب را انکار می‌کند؟',
        ),
        SurahVerse(
          arabic: 'فَذَٰلِكَ الَّذِي يَدُعُّ الْيَتِيمَ',
          meaning: 'همان کسی که کودک بی‌سرپرست را به کنار می‌زند.',
        ),
        SurahVerse(
          arabic: 'وَلَا يَحُضُّ عَلَىٰ طَعَامِ الْمِسْكِينِ',
          meaning: 'و به غذای دادنِ بینوا تشویق نمی‌کند.',
        ),
        SurahVerse(
          arabic: 'فَوَيْلٌ لِّلْمُصَلِّينَ',
          meaning: 'پس وای بر نمازگزارانی',
        ),
        SurahVerse(
          arabic: 'الَّذِينَ هُمْ عَن صَلَاتِهِمْ سَاهُونَ',
          meaning: 'که از نمازشان غافل‌اند.',
        ),
        SurahVerse(
          arabic: 'الَّذِينَ هُمْ يُرَاءُونَ',
          meaning: 'که کارهایشان برای نمایش به مردم است.',
        ),
        SurahVerse(
          arabic: 'وَيَمْنَعُونَ الْمَاعُونَ',
          meaning: 'و از یاری‌های کوچک و معمولی دریغ می‌کنند.',
        ),
      ],
    ),
  ];

  static Surah? byId(String id) {
    for (final surah in all) {
      if (surah.id == id) return surah;
    }
    return null;
  }

  /// تعداد کل آیات (برای تست‌های صحت داده).
  static int get totalVerses =>
      all.fold<int>(0, (sum, surah) => sum + surah.verseCount);
}
