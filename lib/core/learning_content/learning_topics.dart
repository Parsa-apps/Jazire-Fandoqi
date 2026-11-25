import 'dart:math';

/// ────────────────────────────────────────────────────────────
/// 📚 فاز ۲۲-۲۸ + بستهٔ محتوایی ۹.۰: آکادمی محتوای آموزشی هسته
///
/// یک مرجع داده مرکزی برای همه آکادمی‌ها (اعداد، رنگ، شکل،
/// حیوانات ایران، میوه/بدن، شغل/احساس، مفاهیم). هر کارت =
/// `LearningCard` و هر بازی = موضوعی از `learningTopics`.
/// موتور بازی مشترک (`AcademyGame`) با همین داده‌ها کار می‌کند.
///
/// دو قانونی که در این فایل شکسته نمی‌شود:
///  • ریاضی فقط تا ۲۰، بدون ضرب (تست educational_content_integrity).
///  • عدد هر کارت خودِ رقم فارسی است، نه میوه یا کیک.
/// ────────────────────────────────────────────────────────────
class LearningCard {
  final String id;
  final String name; // نام فارسی
  final String emoji; // تصویر (بدون فایل سنگین)
  final String sound; // متن خوانده‌شده با TTS
  final String? fact; // نکته آموزشی اختیاری

  const LearningCard({
    required this.id,
    required this.name,
    required this.emoji,
    required this.sound,
    this.fact,
  });
}

class LearningTopic {
  final String id;
  final String title;
  final String skill; // کلید مهارت در GameData.skills
  final List<LearningCard> cards;

  const LearningTopic({
    required this.id,
    required this.title,
    required this.skill,
    required this.cards,
  });

  /// انتخاب `count` کارت تصادفی بدون تکرار (برای هر دور بازی).
  ///
  /// `pool` وقتی داده می‌شود که بازی بخواهد کارت‌ها را به زیرمجموعهٔ مجاز
  /// محدود کند (قانونِ نصف/نصف — نیمهٔ دوم فقط با نسخهٔ کامل). در غیر این
  /// صورت همهٔ کارت‌های موضوع استفاده می‌شوند.
  List<LearningCard> pickRandom(int count, {int seed = 0, List<LearningCard>? pool}) {
    final source = List<LearningCard>.of(pool ?? cards);
    source.shuffle(Random(seed + DateTime.now().millisecond));
    return source.take(count).toList();
  }
}

/// ─────────────── فاز ۲۲: اعداد ۱ تا ۲۰ ───────────────
/// رقم فارسی خودِ عدد است — نه میوه و نه کیک. کلاس‌اولی باید «۱۱» را
/// ببیند، نه سیب. ۱۱ تا ۲۰ با تجزیهٔ «ده و یکی» کتاب ریاضی اول هم‌خوان است.
const List<LearningCard> _numbersCards = <LearningCard>[
  LearningCard(id: 'n1', name: 'یک', emoji: '۱', sound: 'یک', fact: 'یک تا یکی'),
  LearningCard(id: 'n2', name: 'دو', emoji: '۲', sound: 'دو', fact: 'دو تا یکی'),
  LearningCard(id: 'n3', name: 'سه', emoji: '۳', sound: 'سه', fact: 'سه تا یکی'),
  LearningCard(id: 'n4', name: 'چهار', emoji: '۴', sound: 'چهار', fact: 'چهار تا یکی'),
  LearningCard(id: 'n5', name: 'پنج', emoji: '۵', sound: 'پنج', fact: 'یک دست انگشت'),
  LearningCard(id: 'n6', name: 'شش', emoji: '۶', sound: 'شش', fact: 'شش تا یکی'),
  LearningCard(id: 'n7', name: 'هفت', emoji: '۷', sound: 'هفت', fact: 'هفت تا یکی'),
  LearningCard(id: 'n8', name: 'هشت', emoji: '۸', sound: 'هشت', fact: 'هشت تا یکی'),
  LearningCard(id: 'n9', name: 'نه', emoji: '۹', sound: 'نه', fact: 'نه تا یکی'),
  LearningCard(id: 'n10', name: 'ده', emoji: '۱۰', sound: 'ده', fact: 'یک بسته ده‌تایی'),
  LearningCard(id: 'n11', name: 'یازده', emoji: '۱۱', sound: 'یازده', fact: 'ده و یک'),
  LearningCard(id: 'n12', name: 'دوازده', emoji: '۱۲', sound: 'دوازده', fact: 'ده و دو'),
  LearningCard(id: 'n13', name: 'سیزده', emoji: '۱۳', sound: 'سیزده', fact: 'ده و سه'),
  LearningCard(id: 'n14', name: 'چهارده', emoji: '۱۴', sound: 'چهارده', fact: 'ده و چهار'),
  LearningCard(id: 'n15', name: 'پانزده', emoji: '۱۵', sound: 'پانزده', fact: 'ده و پنج'),
  LearningCard(id: 'n16', name: 'شانزده', emoji: '۱۶', sound: 'شانزده', fact: 'ده و شش'),
  LearningCard(id: 'n17', name: 'هفده', emoji: '۱۷', sound: 'هفده', fact: 'ده و هفت'),
  LearningCard(id: 'n18', name: 'هجده', emoji: '۱۸', sound: 'هجده', fact: 'ده و هشت'),
  LearningCard(id: 'n19', name: 'نوزده', emoji: '۱۹', sound: 'نوزده', fact: 'ده و نه'),
  LearningCard(id: 'n20', name: 'بیست', emoji: '۲۰', sound: 'بیست', fact: 'دو بسته ده‌تایی'),
];

/// ─────────────── فاز ۲۳ + بستهٔ ۹.۰: ۱۸ رنگ + ترکیب ───────────────
/// هر ۱۸ رنگ نکته دارد؛ کودک باید بداند آن رنگ را کجا ببیند.
const List<LearningCard> _colorsCards = <LearningCard>[
  LearningCard(id: 'c1', name: 'قرمز', emoji: '🔴', sound: 'قرمز', fact: 'قرمز رنگ تابلوی ایست و سیبِ رسیده است'),
  LearningCard(id: 'c2', name: 'زرد', emoji: '🟡', sound: 'زرد', fact: 'زرد رنگ خورشید و موزِ رسیده است'),
  LearningCard(id: 'c3', name: 'آبی', emoji: '🔵', sound: 'آبی', fact: 'آبی رنگ آسمانِ صاف و دریا است'),
  LearningCard(id: 'c4', name: 'سبز', emoji: '🟢', sound: 'سبز', fact: 'سبز رنگ برگِ درخت‌ها و چمن است'),
  LearningCard(id: 'c5', name: 'نارنجی', emoji: '🟠', sound: 'نارنجی', fact: 'نارنجی را با قرمز و زرد می‌سازیم'),
  LearningCard(id: 'c6', name: 'بنفش', emoji: '🟣', sound: 'بنفش', fact: 'بنفش را با قرمز و آبی می‌سازیم'),
  LearningCard(id: 'c7', name: 'صورتی', emoji: '🌸', sound: 'صورتی', fact: 'صورتی، قرمزِ خیلی روشن است'),
  LearningCard(id: 'c8', name: 'قهوه‌ای', emoji: '🟤', sound: 'قهوه‌ای', fact: 'قهوه‌ای رنگ تنه‌ی درخت و شکلات است'),
  LearningCard(id: 'c9', name: 'سفید', emoji: '⚪', sound: 'سفید', fact: 'سفید رنگ برف و شیر است'),
  LearningCard(id: 'c10', name: 'سیاه', emoji: '⚫', sound: 'سیاه', fact: 'سیاه شبِ بی‌ماه و موی سیاه است'),
  LearningCard(id: 'c11', name: 'خاکستری', emoji: '🩶', sound: 'خاکستری', fact: 'خاکستری رنگ ابرِ بارانی و گربه‌ی خاکستری است'),
  LearningCard(id: 'c12', name: 'طلایی', emoji: '🥇', sound: 'طلایی', fact: 'طلایی رنگ مدال و عسل است'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: رنگ‌های دنیای واقعی کودک ──
  LearningCard(id: 'c13', name: 'سرمه‌ای', emoji: '🌌', sound: 'سرمه ای', fact: 'رنگ آسمان در میانهٔ شب'),
  LearningCard(id: 'c14', name: 'یاسی', emoji: '🪻', sound: 'یاسی', fact: 'بنفشِ خیلی روشن، مثل گل یاس'),
  LearningCard(id: 'c15', name: 'کِرِم', emoji: '🍦', sound: 'کرم روشن', fact: 'وقتی به سفید کمی زرد اضافه کنی'),
  LearningCard(id: 'c16', name: 'نقره‌ای', emoji: '🥈', sound: 'نقره ای', fact: 'مثل قاشقِ براق و مثل باران'),
  LearningCard(id: 'c17', name: 'مغزپسته‌ای', emoji: '🥬', sound: 'مغز پسته ای', fact: 'سبزِ روشن و شاد'),
  LearningCard(id: 'c18', name: 'آجری', emoji: '🧱', sound: 'آجری', fact: 'قرمزِ کم‌رنگ، مثل دیوارِ آجر'),
];

/// قوانین آزمایشگاه رنگ: رنگ اول + رنگ دوم = نتیجه.
const Map<String, String> colorMixingRules = <String, String>{
  'آبی+زرد': 'سبز',
  'قرمز+زرد': 'نارنجی',
  'قرمز+آبی': 'بنفش',
  'آبی+سفید': 'آبی روشن',
  'زرد+سفید': 'کرم',
  'قرمز+سفید': 'صورتی',
};

/// ─────────────── فاز ۲۴ + بستهٔ ۹.۰: ۲۰ شکل ───────────────
/// ترتیب مثل کتاب ریاضی اول است: اول شکل‌های دوبُعدی، بعد حجم‌ها.
const List<LearningCard> _shapesCards = <LearningCard>[
  LearningCard(id: 's1', name: 'دایره', emoji: '⭕', sound: 'دایره'),
  LearningCard(id: 's2', name: 'مربع', emoji: '⬜', sound: 'مربع', fact: 'چهار ضلع برابر دارد'),
  LearningCard(id: 's3', name: 'مثلث', emoji: '🔺', sound: 'مثلث', fact: 'سه ضلع دارد'),
  LearningCard(id: 's4', name: 'مستطیل', emoji: '▬', sound: 'مستطیل', fact: 'دو ضلع بلند و دو ضلع کوتاه'),
  LearningCard(id: 's5', name: 'بیضی', emoji: '🥚', sound: 'بیضی'),
  LearningCard(id: 's6', name: 'ستاره', emoji: '⭐', sound: 'ستاره'),
  LearningCard(id: 's7', name: 'قلب', emoji: '❤️', sound: 'قلب'),
  LearningCard(id: 's8', name: 'لوزی', emoji: '🔶', sound: 'لوزی', fact: 'چهار ضلع برابر و کج'),
  LearningCard(id: 's9', name: 'هلال', emoji: '🌙', sound: 'هلال'),
  LearningCard(id: 's10', name: 'پنج‌ضلعی', emoji: '⬠', sound: 'پنج ضلعی', fact: 'پنج ضلع دارد؛ تابلو ایست هشت‌ضلعی است'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: چندضلعی‌ها و حجم‌ها ──
  LearningCard(id: 's11', name: 'شش‌ضلعی', emoji: '⬡', sound: 'شش ضلعی', fact: 'خانه‌ی زنبور عسل شش‌ضلعی است'),
  LearningCard(id: 's12', name: 'هشت‌ضلعی', emoji: '🛑', sound: 'هشت ضلعی', fact: 'تابلوی ایست، هشت ضلع دارد'),
  LearningCard(id: 's13', name: 'ذوزنقه', emoji: '⏢', sound: 'ذوزنقه', fact: 'دو ضلع آن با هم برابر نیست'),
  LearningCard(id: 's14', name: 'مارپیچ', emoji: '🌀', sound: 'مارپیچ', fact: 'راهی که دور خودش می‌چرخد'),
  LearningCard(id: 's15', name: 'مکعب', emoji: '🧊', sound: 'مکعب', fact: 'مثل قوطی کبریت، شش وجهِ مربعی دارد'),
  LearningCard(id: 's16', name: 'کره', emoji: '⚽', sound: 'کره', fact: 'مثل توپ، از همه طرف گرد است'),
  LearningCard(id: 's17', name: 'استوانه', emoji: '🥫', sound: 'استوانه', fact: 'مثل قوطی کنسرو، دو سرِ گرد دارد'),
  LearningCard(id: 's18', name: 'مخروط', emoji: '🍦', sound: 'مخروط', fact: 'نوکِ تیز دارد و پایه‌اش گرد است'),
  LearningCard(id: 's19', name: 'زاویه‌ی راست', emoji: '📐', sound: 'زاویه راست', fact: 'مثل گوشه‌ی کتاب و در'),
  LearningCard(id: 's20', name: 'ستاره‌ی هشت‌پر', emoji: '✴️', sound: 'ستاره هشت پر', fact: 'در کاشی‌کاری‌های ایرانی زیاد هست'),
];

/// ─────────────── فاز ۲۵ + بستهٔ ۹.۰: ۵۰ حیوان ───────────────
/// حیوان‌های تازه ایرانی‌اند و زیستگاه دارند (گاندو، ببر مازندرانی، قو،
/// شغال، جغد، سگ گله، دلفین…). دسته‌بندی دانشنامه در فایل
/// `animal_encyclopedia_screen.dart` هم به‌روز شده است.
const List<LearningCard> _animalsCards = <LearningCard>[
  LearningCard(id: 'a1', name: 'یوزپلنگ', emoji: '🐆', sound: 'یوزپلنگ ایرانی', fact: 'سریع‌ترین جانور دنیا'),
  LearningCard(id: 'a2', name: 'خرس قهوه‌ای', emoji: '🐻', sound: 'خرس قهوه‌ای', fact: 'زمستان را می‌خوابد'),
  LearningCard(id: 'a3', name: 'روباه', emoji: '🦊', sound: 'روباه', fact: 'دم پرپشتی دارد'),
  LearningCard(id: 'a4', name: 'گرگ', emoji: '🐺', sound: 'گرگ'),
  LearningCard(id: 'a5', name: 'پلنگ', emoji: '🐆', sound: 'پلنگ', fact: 'خال‌های گرد دارد و از درخت بالا می‌رود'),
  LearningCard(id: 'a6', name: 'آهو', emoji: '🦌', sound: 'آهو', fact: 'خیلی تند می‌دود'),
  LearningCard(id: 'a7', name: 'قوچ', emoji: '🐏', sound: 'قوچ', fact: 'شاخ‌های خمیده دارد'),
  LearningCard(id: 'a8', name: 'بز کوهی', emoji: '🐐', sound: 'بز کوهی'),
  LearningCard(id: 'a9', name: 'گوزن', emoji: '🦌', sound: 'گوزن'),
  LearningCard(id: 'a10', name: 'خرگوش', emoji: '🐰', sound: 'خرگوش', fact: 'گوش‌های بلند دارد'),
  LearningCard(id: 'a11', name: 'جوجه‌تیغی', emoji: '🦔', sound: 'جوجه تیغی', fact: 'بدنش خار دارد'),
  LearningCard(id: 'a12', name: 'سنجاب', emoji: '🐿️', sound: 'سنجاب', fact: 'گردو جمع می‌کند'),
  LearningCard(id: 'a13', name: 'موش', emoji: '🐭', sound: 'موش'),
  LearningCard(id: 'a14', name: 'گربه', emoji: '🐱', sound: 'گربه', fact: 'میو می‌گوید'),
  LearningCard(id: 'a15', name: 'سگ', emoji: '🐶', sound: 'سگ', fact: 'وفادار است'),
  LearningCard(id: 'a16', name: 'اسب', emoji: '🐴', sound: 'اسب'),
  LearningCard(id: 'a17', name: 'الاغ', emoji: '🫏', sound: 'الاغ'),
  LearningCard(id: 'a18', name: 'شتر', emoji: '🐫', sound: 'شتر', fact: 'کوهان دارد'),
  LearningCard(id: 'a19', name: 'گاو', emoji: '🐮', sound: 'گاو', fact: 'شیر می‌دهد'),
  LearningCard(id: 'a20', name: 'گوسفند', emoji: '🐑', sound: 'گوسفند'),
  LearningCard(id: 'a21', name: 'مرغ', emoji: '🐔', sound: 'مرغ', fact: 'تخم می‌گذارد'),
  LearningCard(id: 'a22', name: 'خروس', emoji: '🐓', sound: 'خروس', fact: 'صبح بانگ می‌زند'),
  LearningCard(id: 'a23', name: 'اردک', emoji: '🦆', sound: 'اردک', fact: 'شناگر خوبی است'),
  LearningCard(id: 'a24', name: 'غاز', emoji: '🪿', sound: 'غاز'),
  LearningCard(id: 'a25', name: 'کبوتر', emoji: '🕊️', sound: 'کبوتر', fact: 'نماد صلح است'),
  LearningCard(id: 'a26', name: 'گنجشک', emoji: '🐦', sound: 'گنجشک'),
  LearningCard(id: 'a27', name: 'عقاب', emoji: '🦅', sound: 'عقاب', fact: 'شاه پرندگان است'),
  LearningCard(id: 'a28', name: 'شاهین', emoji: '🦅', sound: 'شاهین'),
  LearningCard(id: 'a29', name: 'لاک‌پشت', emoji: '🐢', sound: 'لاک پشت', fact: 'خیلی عمر می‌کند'),
  LearningCard(id: 'a30', name: 'ماهی', emoji: '🐟', sound: 'ماهی', fact: 'در آب زندگی می‌کند'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: ۲۰ جانور دیگر ──
  LearningCard(id: 'a31', name: 'گاندو', emoji: '🐊', sound: 'گاندو', fact: 'تمساحِ رودخانه‌های جنوب ایران'),
  LearningCard(id: 'a32', name: 'گراز', emoji: '🐗', sound: 'گراز', fact: 'در جنگل‌های شمال زندگی می‌کند'),
  LearningCard(id: 'a33', name: 'قو', emoji: '🦢', sound: 'قو', fact: 'پَرهای سفید و گردنِ بلند دارد'),
  LearningCard(id: 'a34', name: 'شیر', emoji: '🦁', sound: 'شیر', fact: 'یال بزرگ دارد؛ در ایران خیلی کم شده'),
  LearningCard(id: 'a35', name: 'ببر مازندرانی', emoji: '🐅', sound: 'ببر مازندرانی', fact: 'ببرِ ایران؛ امروزه در ایران نیست'),
  LearningCard(id: 'a36', name: 'شغال', emoji: '🐕', sound: 'شغال', fact: 'شب‌ها از لانه بیرون می‌آید'),
  LearningCard(id: 'a37', name: 'جغد', emoji: '🦉', sound: 'جغد', fact: 'شب‌ها شکار می‌کند و سرش را می‌چرخاند'),
  LearningCard(id: 'a38', name: 'سگ گله', emoji: '🐕‍🦺', sound: 'سگ گله', fact: 'نگهبان گوسفندها است'),
  LearningCard(id: 'a39', name: 'قورباغه', emoji: '🐸', sound: 'قورباغه', fact: 'حشره می‌گیرد و کنار برکه زندگی می‌کند'),
  LearningCard(id: 'a40', name: 'مار', emoji: '🐍', sound: 'مار', fact: 'بی‌پا روی شکم حرکت می‌کند'),
  LearningCard(id: 'a41', name: 'مارمولک', emoji: '🦎', sound: 'مارمولک', fact: 'روی دیوارِ آفتابی راه می‌رود'),
  LearningCard(id: 'a42', name: 'زنبور عسل', emoji: '🐝', sound: 'زنبور عسل', fact: 'عسل می‌سازد و گل‌ها را گرده‌افشانی می‌کند'),
  LearningCard(id: 'a43', name: 'پروانه', emoji: '🦋', sound: 'پروانه', fact: 'اول کرم بوده، بعد بال درآورده'),
  LearningCard(id: 'a44', name: 'کفشدوزک', emoji: '🐞', sound: 'کفشدوزک', fact: 'حشره‌های آسیب‌رسان را می‌خورد'),
  LearningCard(id: 'a45', name: 'مورچه', emoji: '🐜', sound: 'مورچه', fact: 'چند برابر وزن خود بار می‌برد'),
  LearningCard(id: 'a46', name: 'عنکبوت', emoji: '🕷️', sound: 'عنکبوت', fact: 'هشت پا دارد و تار می‌بافد'),
  LearningCard(id: 'a47', name: 'دلفین', emoji: '🐬', sound: 'دلفین', fact: 'در آب، با صدا حرف می‌زند'),
  LearningCard(id: 'a48', name: 'ماهی قرمز', emoji: '🐠', sound: 'ماهی قرمز', fact: 'در تُنگ و رودخانه زندگی می‌کند'),
  LearningCard(id: 'a49', name: 'خرچنگ', emoji: '🦀', sound: 'خرچنگ', fact: 'با انبرهاش غذا می‌گیرد'),
  LearningCard(id: 'a50', name: 'لاک‌پشت دریایی', emoji: '🐢', sound: 'لاک پشت دریایی', fact: 'در آبِ گرم جنوب ایران زندگی می‌کند'),
];

/// ─────────────── فاز ۲۶ + بستهٔ ۹.۰: ۲۴ میوه/سبزی + ۱۸ عضو بدن ───────────────
const List<LearningCard> _fruitsCards = <LearningCard>[
  LearningCard(id: 'f1', name: 'سیب', emoji: '🍎', sound: 'سیب'),
  LearningCard(id: 'f2', name: 'پرتقال', emoji: '🍊', sound: 'پرتقال'),
  LearningCard(id: 'f3', name: 'موز', emoji: '🍌', sound: 'موز'),
  LearningCard(id: 'f4', name: 'هندوانه', emoji: '🍉', sound: 'هندوانه'),
  LearningCard(id: 'f5', name: 'انگور', emoji: '🍇', sound: 'انگور'),
  LearningCard(id: 'f6', name: 'خیار', emoji: '🥒', sound: 'خیار'),
  LearningCard(id: 'f7', name: 'گوجه', emoji: '🍅', sound: 'گوجه'),
  LearningCard(id: 'f8', name: 'هویج', emoji: '🥕', sound: 'هویج'),
  LearningCard(id: 'f9', name: 'سیب‌زمینی', emoji: '🥔', sound: 'سیب زمینی'),
  LearningCard(id: 'f10', name: 'پیاز', emoji: '🧅', sound: 'پیاز'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: ۱۴ میوه و سبزیِ آشنا ──
  LearningCard(id: 'f11', name: 'گلابی', emoji: '🍐', sound: 'گلابی', fact: 'پوستش سبز یا زرد و گویش نرم است'),
  LearningCard(id: 'f12', name: 'هلو', emoji: '🍑', sound: 'هلو', fact: 'کرکِ نازک روی پوستش دارد'),
  LearningCard(id: 'f13', name: 'گیلاس', emoji: '🍒', sound: 'گیلاس', fact: 'در تابستان می‌رسد و هسته دارد'),
  LearningCard(id: 'f14', name: 'توت‌فرنگی', emoji: '🍓', sound: 'توت فرنگی', fact: 'دانه‌هایش بیرونِ میوه است'),
  LearningCard(id: 'f15', name: 'کیوی', emoji: '🥝', sound: 'کیوی', fact: 'گویش سبز و دانه‌های سیاه دارد'),
  LearningCard(id: 'f16', name: 'لیمو', emoji: '🍋', sound: 'لیمو', fact: 'ترش است و ویتامین ث زیاد دارد'),
  LearningCard(id: 'f17', name: 'خربزه', emoji: '🍈', sound: 'خربزه', fact: 'بوی خوش تابستانی دارد'),
  LearningCard(id: 'f18', name: 'انبه', emoji: '🥭', sound: 'انبه', fact: 'نرم و شیرین و طلایی است'),
  LearningCard(id: 'f19', name: 'ذرت', emoji: '🌽', sound: 'ذرت', fact: 'دانه‌هایش ردیف ردیف است'),
  LearningCard(id: 'f20', name: 'بروکلی', emoji: '🥦', sound: 'بروکلی', fact: 'مثل درختِ سبزِ کوچولو است'),
  LearningCard(id: 'f21', name: 'بادمجان', emoji: '🍆', sound: 'بادمجان', fact: 'پوستش بنفش براق است'),
  LearningCard(id: 'f22', name: 'سیر', emoji: '🧄', sound: 'سیر', fact: 'بویش تیز است اما بدن را قوی می‌کند'),
  LearningCard(id: 'f23', name: 'زیتون', emoji: '🫒', sound: 'زیتون', fact: 'از آن روغن می‌گیرند'),
  LearningCard(id: 'f24', name: 'قارچ', emoji: '🍄', sound: 'قارچ', fact: 'ریشه و برگ ندارد و در سایه رشد می‌کند'),
];

const List<LearningCard> _bodyCards = <LearningCard>[
  LearningCard(id: 'b1', name: 'سر', emoji: '👶', sound: 'سر'),
  LearningCard(id: 'b2', name: 'چشم', emoji: '👀', sound: 'چشم'),
  LearningCard(id: 'b3', name: 'گوش', emoji: '👂', sound: 'گوش'),
  LearningCard(id: 'b4', name: 'دهان', emoji: '👄', sound: 'دهان'),
  LearningCard(id: 'b5', name: 'دست', emoji: '✋', sound: 'دست'),
  LearningCard(id: 'b6', name: 'پا', emoji: '🦶', sound: 'پا'),
  LearningCard(id: 'b7', name: 'قلب', emoji: '❤️', sound: 'قلب', fact: 'بدون توقف می‌تپد'),
  LearningCard(id: 'b8', name: 'مغز', emoji: '🧠', sound: 'مغز', fact: 'فرمانده بدن است'),
  LearningCard(id: 'b9', name: 'بینی', emoji: '👃', sound: 'بینی'),
  LearningCard(id: 'b10', name: 'مو', emoji: '💇', sound: 'مو'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: اعضا و کارکردشان ──
  LearningCard(id: 'b11', name: 'زبان', emoji: '👅', sound: 'زبان', fact: 'مزه‌ها را می‌فهمد: شیرین، ترش، شور'),
  LearningCard(id: 'b12', name: 'دندان', emoji: '🦷', sound: 'دندان', fact: 'باهاش غذا را می‌جویم؛ مسواک لازمش دارد'),
  LearningCard(id: 'b13', name: 'بازو', emoji: '💪', sound: 'بازو', fact: 'وقتی دست را جمع می‌کنی سفت می‌شود'),
  LearningCard(id: 'b14', name: 'زانو', emoji: '🦵', sound: 'زانو', fact: 'جای تا شدنِ پا است'),
  LearningCard(id: 'b15', name: 'انگشت', emoji: '☝️', sound: 'انگشت', fact: 'روی هر دست پنج تا انگشت داریم'),
  LearningCard(id: 'b16', name: 'استخوان', emoji: '🦴', sound: 'استخوان', fact: 'بدن را راست نگه می‌دارد'),
  LearningCard(id: 'b17', name: 'ریه', emoji: '🫁', sound: 'ریه', fact: 'هوای خوب را می‌گیرد و بیرون می‌دهد'),
  LearningCard(id: 'b18', name: 'ناخن', emoji: '💅', sound: 'ناخن', fact: 'انگشت‌ها را مواظبت می‌کند؛ باید کوتاه و تمیز باشد'),
];

/// ─────────────── فاز ۲۷ + بستهٔ ۹.۰: ۳۵ شغل + ۱۶ احساس ───────────────
const List<LearningCard> _jobsCards = <LearningCard>[
  LearningCard(id: 'j1', name: 'پزشک', emoji: '👨‍⚕️', sound: 'پزشک', fact: 'بیمارها را درمان می‌کند'),
  LearningCard(id: 'j2', name: 'معلم', emoji: '👩‍🏫', sound: 'معلم', fact: 'به بچه‌ها یاد می‌دهد'),
  LearningCard(id: 'j3', name: 'آتش‌نشان', emoji: '👨‍🚒', sound: 'آتش نشان', fact: 'آتش را خاموش می‌کند'),
  LearningCard(id: 'j4', name: 'پلیس', emoji: '👮', sound: 'پلیس', fact: 'امنیت را حفظ می‌کند'),
  LearningCard(id: 'j5', name: 'کشاورز', emoji: '👨‍🌾', sound: 'کشاورز', fact: 'غذا پرورش می‌دهد'),
  LearningCard(id: 'j6', name: 'نانوا', emoji: '👨‍🍳', sound: 'نانوا', fact: 'نان می‌پزد'),
  LearningCard(id: 'j7', name: 'راننده', emoji: '🚌', sound: 'راننده'),
  LearningCard(id: 'j8', name: 'خلبان', emoji: '👨‍✈️', sound: 'خلبان', fact: 'هواپیما را می‌راند'),
  LearningCard(id: 'j9', name: 'ملوان', emoji: '⛵', sound: 'ملوان'),
  LearningCard(id: 'j10', name: 'نقاش', emoji: '👨‍🎨', sound: 'نقاش'),
  LearningCard(id: 'j11', name: 'موسیقی‌دان', emoji: '🎵', sound: 'موسیقی دان'),
  LearningCard(id: 'j12', name: 'ورزشکار', emoji: '🏃', sound: 'ورزشکار'),
  LearningCard(id: 'j13', name: 'قصاب', emoji: '🥩', sound: 'قصاب'),
  LearningCard(id: 'j14', name: 'بقال', emoji: '🏪', sound: 'بقال'),
  LearningCard(id: 'j15', name: 'مکانیک', emoji: '🔧', sound: 'مکانیک'),
  LearningCard(id: 'j16', name: 'برق‌کار', emoji: '⚡', sound: 'برق کار'),
  LearningCard(id: 'j17', name: 'دندان‌پزشک', emoji: '🦷', sound: 'دندان پزشک'),
  LearningCard(id: 'j18', name: 'مهندس', emoji: '👷', sound: 'مهندس'),
  LearningCard(id: 'j19', name: 'کتابدار', emoji: '📚', sound: 'کتابدار'),
  LearningCard(id: 'j20', name: 'گل‌فروش', emoji: '💐', sound: 'گل فروش'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰: ۱۵ شغل دیگر ──
  LearningCard(id: 'j21', name: 'دامپزشک', emoji: '🐾', sound: 'دام پزشک', fact: 'حیوان‌های بیمار را خوب می‌کند'),
  LearningCard(id: 'j22', name: 'آرایشگر', emoji: '💇', sound: 'آرایشگر', fact: 'موها را می‌بُرد و مرتب می‌کند'),
  LearningCard(id: 'j23', name: 'خیاط', emoji: '🧵', sound: 'خیاط', fact: 'با سوزن و نخ لباس می‌دوزد'),
  LearningCard(id: 'j24', name: 'صندوق‌دار', emoji: '🧾', sound: 'صندوق دار', fact: 'پول خرید را حساب می‌کند'),
  LearningCard(id: 'j25', name: 'حسابدار', emoji: '🧮', sound: 'حسابدار', fact: 'با عددها و پول‌ها کار می‌کند'),
  LearningCard(id: 'j26', name: 'نجار', emoji: '🪚', sound: 'نجار', fact: 'با چوب میز و صندلی می‌سازد'),
  LearningCard(id: 'j27', name: 'پستچی', emoji: '📬', sound: 'پستچی', fact: 'نامه و بسته را به خانه‌ها می‌رساند'),
  LearningCard(id: 'j28', name: 'وکیل', emoji: '⚖️', sound: 'وکیل', fact: 'از حقِ مردم دفاع می‌کند'),
  LearningCard(id: 'j29', name: 'کشاورز برنج', emoji: '🌾', sound: 'شالیزار', fact: 'در شمال ایران برنج می‌کارد'),
  LearningCard(id: 'j30', name: 'زنبوردار', emoji: '🍯', sound: 'زنبوردار', fact: 'از زنبورها مراقبت می‌کند و عسل می‌گیرد'),
  LearningCard(id: 'j31', name: 'مربی مهدکودک', emoji: '🧸', sound: 'مربی مهدکودک', fact: 'با بازی به بچه‌ها یاد می‌دهد'),
  LearningCard(id: 'j32', name: 'لوله‌کش', emoji: '🚰', sound: 'لوله کش', fact: 'آبِ خانه را درست می‌کند'),
  LearningCard(id: 'j33', name: 'خبرنگار', emoji: '🎙️', sound: 'خبرنگار', fact: 'خبرها را برای مردم می‌گوید'),
  LearningCard(id: 'j34', name: 'محیط‌بان', emoji: '🌲', sound: 'محیط بان', fact: 'از جنگل، حیوان‌ها و آب‌ها مراقبت می‌کند'),
  LearningCard(id: 'j35', name: 'شیرینی‌پز', emoji: '🧁', sound: 'شیرینی پز', fact: 'کیک و دسر می‌پزد'),
];

/// نام‌گذاری احساس، اولین مهارت هوش هیجانی است؛ ۸ احساس تازه_add
/// در هاب SEL هم با همین نام‌ها comes forward شده است.
const List<LearningCard> _emotionsCards = <LearningCard>[
  LearningCard(id: 'e1', name: 'شادی', emoji: '😄', sound: 'شادی'),
  LearningCard(id: 'e2', name: 'ناراحتی', emoji: '😢', sound: 'ناراحتی'),
  LearningCard(id: 'e3', name: 'خشم', emoji: '😠', sound: 'خشم'),
  LearningCard(id: 'e4', name: 'ترس', emoji: '😨', sound: 'ترس'),
  LearningCard(id: 'e5', name: 'تعجب', emoji: '😮', sound: 'تعجب'),
  LearningCard(id: 'e6', name: 'خستگی', emoji: '😪', sound: 'خستگی'),
  LearningCard(id: 'e7', name: 'عشق', emoji: '🥰', sound: 'عشق'),
  LearningCard(id: 'e8', name: 'آرامش', emoji: '😌', sound: 'آرامش'),

  // ── افزودهٔ بستهٔ محتوایی ۹.۰ ──
  LearningCard(id: 'e9', name: 'خجالت', emoji: '😳', sound: 'خجالت', fact: 'وقتی همه نگاهمان می‌کنند صورتمان گرم می‌شود'),
  LearningCard(id: 'e10', name: 'نگرانی', emoji: '😰', sound: 'نگرانی', fact: 'یک نفس عمیق، نگرانی را کوچک می‌کند'),
  LearningCard(id: 'e11', name: 'هیجان', emoji: '🤩', sound: 'هیجان', fact: 'وقتی هیجان داریم دلمان پروانه پر می‌کند'),
  LearningCard(id: 'e12', name: 'دلتنگی', emoji: '😔', sound: 'دلتنگی', fact: 'وقتی کسی نیست، دلمان برایش تنگ می‌شود؛ بگو تا بغلت کند'),
  LearningCard(id: 'e13', name: 'قدردانی', emoji: '🥹', sound: 'قدردانی', fact: 'وقتی کسی کمکمان می‌کند، تشکر می‌کنیم'),
  LearningCard(id: 'e14', name: 'اشتیاق', emoji: '🤗', sound: 'اشتیاق', fact: 'وقتی چیزی را خیلی دوست داریم، مشتاق می‌شویم'),
  LearningCard(id: 'e15', name: 'حسادت', emoji: '😒', sound: 'حسادت', fact: 'گاهی دلمان می‌خواهد مثل دوستمان باشد؛ طبیعی است و می‌توانی بگویی'),
  LearningCard(id: 'e16', name: 'پشیمانی', emoji: '😟', sound: 'پشیمانی', fact: 'با «ببخشید» و جبران، دل سبک می‌شود'),
];

/// ─────────────── فاز ۲۸ + بستهٔ ۹.۰: مفاهیم اولیه (۳۶) ───────────────
/// ۲۰ مفهومِ تازه از همان سرفصل‌های ریاضی و علوم اول دبستان:
/// جهت، زمان، دما، سرعت، مقدار و مقایسه.
const List<LearningCard> _conceptsCards = <LearningCard>[
  LearningCard(id: 'k1', name: 'بزرگ', emoji: '🐘', sound: 'بزرگ'),
  LearningCard(id: 'k2', name: 'کوچک', emoji: '🐜', sound: 'کوچک'),
  LearningCard(id: 'k3', name: 'روز', emoji: '☀️', sound: 'روز'),
  LearningCard(id: 'k4', name: 'شب', emoji: '🌙', sound: 'شب'),
  LearningCard(id: 'k5', name: 'بهار', emoji: '🌸', sound: 'بهار', fact: 'فصل شکوفه‌ها'),
  LearningCard(id: 'k6', name: 'تابستان', emoji: '🏖️', sound: 'تابستان', fact: 'فصل گرما'),
  LearningCard(id: 'k7', name: 'پاییز', emoji: '🍂', sound: 'پاییز', fact: 'برگ‌ها می‌ریزند'),
  LearningCard(id: 'k8', name: 'زمستان', emoji: '⛄', sound: 'زمستان', fact: 'فصل برف'),
  LearningCard(id: 'k9', name: 'آفتابی', emoji: '🌞', sound: 'هوای آفتابی'),
  LearningCard(id: 'k10', name: 'بارانی', emoji: '🌧️', sound: 'هوای بارانی'),
  LearningCard(id: 'k11', name: 'ابری', emoji: '☁️', sound: 'هوای ابری'),
  LearningCard(id: 'k12', name: 'برفی', emoji: '❄️', sound: 'هوای برفی'),
  LearningCard(id: 'k13', name: 'ساعت', emoji: '🕐', sound: 'ساعت'),
  LearningCard(id: 'k14', name: 'صبح', emoji: '🌅', sound: 'صبح'),
  LearningCard(id: 'k15', name: 'ظهر', emoji: '🌇', sound: 'ظهر'),
  LearningCard(id: 'k16', name: 'عصر', emoji: '🌆', sound: 'عصر'),

  // ── جهت ──
  LearningCard(id: 'k17', name: 'چپ', emoji: '⬅️', sound: 'چپ', fact: 'سمتِ چپ بدن؛ بعضی‌ها با همین دست می‌نویسند'),
  LearningCard(id: 'k18', name: 'راست', emoji: '➡️', sound: 'راست', fact: 'بیشتر آدم‌ها با دست راست می‌نویسند'),
  LearningCard(id: 'k19', name: 'بالا', emoji: '⬆️', sound: 'بالا', fact: 'جایی که ابرها هستند'),
  LearningCard(id: 'k20', name: 'پایین', emoji: '⬇️', sound: 'پایین', fact: 'جایی که ریشه‌ها هستند'),
  LearningCard(id: 'k21', name: 'جلو', emoji: '🔜', sound: 'جلو', fact: 'سمتی که به آن نگاه می‌کنیم'),
  LearningCard(id: 'k22', name: 'عقب', emoji: '🔙', sound: 'عقب', fact: 'سمتی که پشت سر ماست'),

  // ── زمان ──
  LearningCard(id: 'k23', name: 'دیروز', emoji: '⏪', sound: 'دیروز', fact: 'روزِ قبل از امروز'),
  LearningCard(id: 'k24', name: 'امروز', emoji: '📅', sound: 'امروز', fact: 'همین روزی که در آن هستیم'),
  LearningCard(id: 'k25', name: 'فردا', emoji: '⏩', sound: 'فردا', fact: 'روزِ بعد از امروز'),

  // ── دما ──
  LearningCard(id: 'k26', name: 'سرد', emoji: '🧊', sound: 'سرد', fact: 'مثل برف و آب یخ'),
  LearningCard(id: 'k27', name: 'گرم', emoji: '🔥', sound: 'گرم', fact: 'مثل چای و آفتاب'),
  LearningCard(id: 'k28', name: 'خنک', emoji: '🍃', sound: 'خنک', fact: 'نسیمِ بهار، خنک است'),

  // ── سرعت ──
  LearningCard(id: 'k29', name: 'تند', emoji: '🐆', sound: 'تند', fact: 'مثل دویدنِ یوزپلنگ'),
  LearningCard(id: 'k30', name: 'آهسته', emoji: '🐢', sound: 'آهسته', fact: 'مثل راه رفتنِ لاک‌پشت'),

  // ── وزن و مقدار ──
  LearningCard(id: 'k31', name: 'سنگین', emoji: '🪨', sound: 'سنگین', fact: 'سخت بلند می‌شود'),
  LearningCard(id: 'k32', name: 'سبک', emoji: '🪶', sound: 'سبک', fact: 'باد آن را آسان می‌برد'),
  LearningCard(id: 'k33', name: 'پُر', emoji: '🥤', sound: 'پر', fact: 'دیگر جایی ندارد'),
  LearningCard(id: 'k34', name: 'خالی', emoji: '🫙', sound: 'خالی', fact: 'چیزی داخلش نیست'),

  // ── اندازه ──
  LearningCard(id: 'k35', name: 'بلند', emoji: '🦒', sound: 'بلند', fact: 'مثل گردنِ زرافه'),
  LearningCard(id: 'k36', name: 'کوتاه', emoji: '🐇', sound: 'کوتاه', fact: 'مثل دمِ خرگوش'),
];

/// ثبت‌نام همه موضوعات — موتور بازی با همین فهرست کار می‌کند.
const List<LearningTopic> learningTopics = <LearningTopic>[
  LearningTopic(id: 'numbers', title: 'اعداد ۱ تا ۲۰', skill: 'counting', cards: _numbersCards),
  LearningTopic(id: 'colors', title: 'دنیای رنگ‌ها', skill: 'colors', cards: _colorsCards),
  LearningTopic(id: 'shapes', title: 'دنیای شکل‌ها', skill: 'shapes', cards: _shapesCards),
  LearningTopic(id: 'animals', title: 'حیوانات ایران', skill: 'animals', cards: _animalsCards),
  LearningTopic(id: 'fruits', title: 'میوه و سبزیجات', skill: 'fruits', cards: _fruitsCards),
  LearningTopic(id: 'body', title: 'اعضای بدن', skill: 'body', cards: _bodyCards),
  LearningTopic(id: 'jobs', title: 'شغل‌ها', skill: 'jobs', cards: _jobsCards),
  LearningTopic(id: 'emotions', title: 'احساسات', skill: 'emotions', cards: _emotionsCards),
  LearningTopic(id: 'concepts', title: 'مفاهیم اولیه', skill: 'concepts', cards: _conceptsCards),
];

LearningTopic? learningTopicById(String id) {
  for (final topic in learningTopics) {
    if (topic.id == id) return topic;
  }
  return null;
}
