import 'dart:math';

import 'game_data.dart';
import 'growth/adaptive_coach.dart';

/// ────────────────────────────────────────────────────────────
/// 🤖 فاز ۴۱-۵۰: موتور هوش مصنوعی آفلاین
///
/// - تخمین مهارت با استنتاج بیزین ساده (آلفا-بتا)
/// - سختی تطبیقی (فاز ۴۲): ۳ درست → سخت‌تر، ۲ غلط → آسان‌تر
/// - تشخیص خستگی/ناراحتی (فاز ۴۵) و ضد اعتیاد (فاز ۵۰)
/// - پیشنهاد ۳ بازی روزانه بر اساس مهارت ضعیف (فاز ۴۶)
/// - همه‌چیز on-device؛ هیچ دیتایی خارج نمی‌شود (فاز ۴۹)
/// ────────────────────────────────────────────────────────────
class AI {
  /// آلفا/بتای اولیه — وقتی کودک تازه شروع کرده، همه مهارت‌ها
  /// برابر «متوسط» تخمین زده می‌شوند نه صفر.
  static const double _alpha0 = 4.0;
  static const double _beta0 = 4.0;

  static double masteryOf(String skill) {
    final sample = GameData.practiceFor(skill);
    return (_alpha0 + sample.correct) / (_alpha0 + _beta0 + sample.questions);
  }

  static int optionsFor(String skill) =>
      GameData.practiceFor(skill).options(AdaptiveCoach.optionCountForAge());

  static int difficulty() {
    if (GameData.successRate > 0.8) return 3;
    if (GameData.successRate > 0.5) return 2;
    return 1;
  }

  static String diffName() {
    switch (difficulty()) {
      case 3:
        return 'سخت';
      case 2:
        return 'متوسط';
      default:
        return 'آسان';
    }
  }

  /// فاز ۴۲: سختی تطبیقی دور بعدی.
  /// `recentCorrect` = درست‌های متوالی اخیر؛ `recentWrong` = غلط‌های متوالی.
  static int adaptiveLevel({int recentCorrect = 0, int recentWrong = 0}) {
    if (recentWrong >= 2) return max(1, difficulty() - 1);
    if (recentCorrect >= 3) return min(3, difficulty() + 1);
    return difficulty();
  }

  static String mascotMsg() {
    if (GameData.totalCorrect == 0) return 'سلام! بیا بازی کنیم! 🎮';
    if (GameData.successRate > 0.8) return 'آفرین نابغه! 🌟';
    if (GameData.successRate > 0.5) return 'ادامه بده عالی می‌شی! 💪';
    return 'اشکال نداره! تمرین کن! 🎯';
  }

  static bool get hasAnyPractice =>
      GameData.totalCorrect + GameData.totalWrong > 0 ||
      GameData.skills.values.any((value) => value > 0);

  static String weakSkill() {
    if (!hasAnyPractice) return 'هنوز تمرینی ثبت نشده';
    return skillNames[weakSkillKey()] ?? 'همه';
  }

  static String weakSkillKey() {
    if (!hasAnyPractice) return 'alphabet';
    final focus = skillNames.keys
        .where((key) => GameData.practiceFor(key).needsSupport)
        .toList();
    if (focus.isNotEmpty) {
      focus.sort((a, b) => masteryOf(a).compareTo(masteryOf(b)));
      return focus.first;
    }
    return skillNames.keys.reduce((a, b) =>
        (GameData.skills[a] ?? 0) <= (GameData.skills[b] ?? 0) ? a : b);
  }

  static const Map<String, String> skillNames = {
    'math': 'ریاضی',
    'alphabet': 'الفبا',
    'memory': 'حافظه',
    'colors': 'رنگ‌ها',
    'shapes': 'اشکال',
    'animals': 'حیوانات',
    'counting': 'شمارش',
    'pattern': 'الگو',
    'fruits': 'میوه‌ها',
    'concepts': 'مفاهیم',
    'vocab': 'لغات',
    'body': 'بدن',
    'vehicles': 'وسایل نقلیه',
    'time': 'زمان',
    'weather': 'آب و هوا',
    'emotions': 'احساسات',
    'jobs': 'شغل‌ها',
    'logic': 'منطق',
  };

  static const Map<String, String> _gameBySkill = {
    'math': 'مسابقه',
    'logic': 'متفاوت را پیدا کن',
    'alphabet': 'الفبا',
    'memory': 'حافظه',
    'colors': 'رنگ‌ها',
    'shapes': 'اشکال',
    'animals': 'حیوانات',
    'counting': 'اعداد',
    'pattern': 'الگو',
    'fruits': 'میوه‌ها',
    'concepts': 'مفاهیم',
    'vocab': 'حیوانات',
    'body': 'بدن',
    'emotions': 'احساسات',
    'jobs': 'شغل‌ها',
    // دور ۱۰: سه مهارت باقی‌مانده به بازی‌های یادگیری مناسب نگاشت شدند
    'time': 'مفاهیم',
    'vehicles': 'میوه‌ها',
    'weather': 'مفاهیم',
  };

  static bool fatigued(int mistakes, Duration time) =>
      mistakes > 5 && time.inMinutes > 15;

  // ───────────── فاز ۴۵: تشخیص احساس کودک ─────────────

  /// اگر کودک پشت سر هم غلط زده، پیام «بریم بازی آسون‌تر» به‌جای سرزنش.
  static String encouragementAfterMistakes(int consecutiveWrong) {
    if (consecutiveWrong <= 0) return '';
    if (consecutiveWrong == 1) {
      return 'اشکال نداره! همین نزدیکی بود؛ یک بار دیگر 🌱';
    }
    if (consecutiveWrong == 2) {
      return 'بیا با هم یک بازی آسون‌تر امتحان کنیم؛ تمرین، تو را قوی می‌کند 💪';
    }
    return 'همه چیز خوب است عزیزم؛ یک نفس عمیق و دوباره 🌈';
  }

  /// آیا کودک ناراحت/خسته است؟ (برای فاز ۵۰)
  static bool needsBreak() {
    if (GameData.isDailyLimitReached) return true;
    return GameData.todayPlaySeconds > 20 * 60; // ۲۰ دقیقه بی‌وقفه
  }

  // ───────────── فاز ۴۶: پیشنهاد بازی هوشمند ─────────────

  /// سه بازی پیشنهادی امروز: ضعیف‌ترین مهارت + دو مهارت تصادفی
  /// از بازی‌های اخیراً کمتر انجام‌شده.
  static List<String> suggestGames() {
    final suggestions = <String>[];
    final weak = weakSkillKey();
    suggestions.add(_gameBySkill[weak] ?? 'الفبا');
    final pool = _gameBySkill.values.toSet()..remove(suggestions.first);
    final played = GameData.playedGames.toSet();
    final rng = Random();

    // اولویت با بازی‌های کمتر انجام‌شده؛ بعد بقیه — پایان‌پذیر و قطعی
    final unplayed = pool.where((g) => !played.contains(g)).toList()
      ..shuffle(rng);
    final rest = pool.where((g) => played.contains(g)).toList()..shuffle(rng);
    for (final game in [...unplayed, ...rest]) {
      if (suggestions.length >= 3) break;
      if (!suggestions.contains(game)) suggestions.add(game);
    }
    return suggestions;
  }

  /// پیشنهاد هوشمند کارتون بر اساس سن کودک و تاریخچه تماشا.
  static String suggestCartoon() {
    final age = GameData.childAge;
    final watched = GameData.watchedCartoons.toSet();

    List<String> pool;
    if (age <= 4) {
      pool = [
        'cocomelon_fa',
        'peppa_pig',
        'pocoyo',
        'alphabet_song_cartoon',
        'numbers_song_cartoon'
      ];
    } else if (age <= 6) {
      pool = [
        'shekarestan',
        'paw_patrol',
        'spongebob',
        'babi_babo',
        'shaun_sheep',
        'dirin_dirin'
      ];
    } else {
      pool = [
        'pahlavanan',
        'cars_mcqueen',
        'persian_classics',
        'boss_baby',
        'minions',
        'kungfu_panda'
      ];
    }

    final unvisited = pool.where((id) => !watched.contains(id)).toList();
    if (unvisited.isNotEmpty) {
      return unvisited[Random().nextInt(unvisited.length)];
    }
    return pool[Random().nextInt(pool.length)];
  }

  /// فاز ۴۷: پیش‌بینی یک ماه آینده (روند ساده با شیب مهارت‌ها).
  static Map<String, double> predictOneMonth() {
    final result = <String, double>{};
    GameData.skills.forEach((key, value) {
      final progress = value <= 0 ? 0.0 : (value / 20.0).clamp(0.0, 1.0);
      result[skillNames[key] ?? key] = progress * 100;
    });
    return result;
  }

  /// فاز ۴۸: پاسخ دوست خیالی — گفتگوی ساده قانون‌محور (Rule-based).
  static String buddyReply(String input, {required String childName}) {
    final text = input.trim();
    final name = childName.isNotEmpty ? childName : 'دوست من';
    if (text.isEmpty) return 'سلام $name! من فندقی‌ام؛ حرف بزن تا گوش بدهم 🌰';
    if (text.contains('سلام') || text.contains('درود')) {
      return 'سلام $name! چه حالی داری امروز؟ 😊';
    }
    if (text.contains('خوبم') || text.contains('خوب')) {
      return 'چه عالی! من هم امروز خیلی شادم 🎉';
    }
    if (text.contains('خستم') || text.contains('خسته')) {
      return 'بیا یک کم استراحت کنیم؛ حتی قهرمان‌ها هم استراحت لازم دارند 😴';
    }
    if (text.contains('بازی') || text.contains('بازی کنیم')) {
      return 'ایده عالی! من مسابقه و حباب‌ترکان را خیلی دوست دارم؛ تو کدام را بیشتر دوست داری؟ 🎮';
    }
    if (text.contains('غمگین') || text.contains('ناراحت')) {
      return 'ناراحتی اشکالی ندارد $name؛ من کنارت هستم و یک قصه بامزه بلدم. بخواهی برایت می‌گویم 📖';
    }
    if (text.contains('متشکرم') || text.contains('مرسی')) {
      return 'خواهش می‌کنم! دوستی با تو برای من لذت‌بخش است 🤗';
    }
    if (text.contains('خداحافظ') || text.contains('بای')) {
      return 'خداحافظ $name! فردا دوباره با هم بازی می‌کنیم؛ منتظرتم 🌙';
    }
    if (text.contains('چیست') || text.contains('چیه')) {
      return 'سوال خوبی است! اگر بخواهی می‌توانیم با هم جوابش را پیدا کنیم 🔍';
    }
    return 'جالبه $name! بیشتر برام تعریف کن؛ من عاشق گوش دادن هستم 👂';
  }
}
