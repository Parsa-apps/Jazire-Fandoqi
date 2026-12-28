import 'dart:math';

/// Original, deterministic offline story combinations. No network, profile,
/// free-text child data or AI API is required.
enum StoryHero {
  fandoghi(
      'فندقی', '🐿️', 'به اطراف نگاه کرد، چون دوست داشت راه‌های تازه پیدا کند'),
  rabbit('خرگوش کوچولو', '🐰', 'یک لحظه ایستاد تا پیش از دویدن خوب فکر کند'),
  hedgehog('جوجه‌تیغی', '🦔', 'با دقت گوش داد و با خودش گفت عجله‌ای نیست'),
  owl('جغد کوچولو', '🦉', 'از بالای شاخه به اطراف نگاه کرد تا راهی پیدا کند');

  const StoryHero(this.label, this.emoji, this.behaviour);
  final String label, emoji, behaviour;
}

enum StoryPlace {
  forest('جنگل پاییزی', '🍂', 'برگ‌های طلایی زیر پا خش‌خش می‌کردند',
      'بلوط‌های رنگارنگ'),
  river('کنار رودخانه', '🌿', 'صدای آرام آب میان نی‌ها می‌پیچید',
      'سنگ‌های صاف و زیبا'),
  garden('باغچه فندقی', '🌻', 'گل‌های کوچک کنار مسیر تکان می‌خوردند',
      'برگ‌های سبز و گلبرگ‌ها'),
  meadow('دشت گل‌ها', '🌼', 'پروانه‌ها میان گل‌ها پرواز می‌کردند',
      'برگ‌های افتاده');

  const StoryPlace(this.label, this.emoji, this.scene, this.material);
  final String label, emoji, scene, material;
}

enum StoryMission {
  kindness('مهربانی', '💛'),
  teamwork('همکاری', '🤝'),
  curiosity('کنجکاوی', '🔎'),
  patience('صبر و تلاش', '🌱'),
  honesty('راست‌گویی', '💎');

  const StoryMission(this.label, this.emoji);
  final String label, emoji;
}

class FamilyStory {
  const FamilyStory(
      {required this.title,
      required this.pages,
      required this.question,
      required this.options,
      required this.correctIndex,
      required this.parentPrompt});
  final String title;
  final List<String> pages;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String parentPrompt;
}

abstract final class FamilyStoryBook {
  static FamilyStory create(
      StoryHero hero, StoryPlace place, StoryMission mission) {
    final name = hero.label;
    final opening =
        'صبحِ یک روز قشنگ، $name به ${place.label} رفت. ${place.scene}. $name ${hero.behaviour}.';
    late final String title,
        middle,
        ending,
        question,
        answer,
        wrong1,
        wrong2,
        prompt;
    switch (mission) {
      case StoryMission.kindness:
        title = 'هدیه کوچکِ $name';
        middle =
            'دوستی کنار راه نشسته بود و دلش گرفته بود. $name پرسید: «دوست داری کنار هم باشیم؟» با چند تا از ${place.material} یک یادگاری کوچک درست کردند.';
        ending =
            'دوستش لبخند زد. هر دو فهمیدند برای مهربان بودن لازم نیست هدیه بزرگی داشته باشند؛ گاهی گوش دادن بهترین هدیه است.';
        question = '$name برای دوستش چه کار کرد؟';
        answer = 'کنارش نشست و به او گوش داد';
        wrong1 = 'بدون حرف زدن از کنارش رفت';
        wrong2 = 'هدیه را برای خودش پنهان کرد';
        prompt = 'اگر یکی از دوستانت ناراحت باشد، دوست داری چطور کنارش باشی؟';
        break;
      case StoryMission.teamwork:
        title = 'نقشه مشترکِ $name';
        middle =
            'دوستش می‌خواست راهی رنگی تا محل بازی بسازد، اما به‌تنهایی دستش نمی‌رسید. $name پیشنهاد کرد یکی ${place.material} جمع کند و دیگری مسیر را بچیند. بعد نقش‌ها را عوض کردند.';
        ending =
            'وقتی مسیر آماده شد، هر دو به نوبت از آن گذشتند و خندیدند. کار گروهی باعث شد نقشه‌ای که دشوار بود به یک بازی شاد تبدیل شود.';
        question = 'چطور مسیر را آماده کردند؟';
        answer = 'کارها را تقسیم کردند و نوبت گرفتند';
        wrong1 = 'فقط یک نفر همه کارها را انجام داد';
        wrong2 = 'هر کدام وسایل دیگری را پنهان کرد';
        prompt = 'با هم یک کار کوچک انتخاب کنید و نقش‌ها را تقسیم کنید.';
        break;
      case StoryMission.curiosity:
        title = 'کشف رنگ‌های $name';
        middle =
            '$name دید ${place.material} شکل‌ها و رنگ‌های گوناگون دارند. اول دو نمونه را کنار هم گذاشت. بعد پرسید: «کدام روشن‌تر است؟ کدام شبیه هم است؟» دوستش هم نمونه‌های تازه‌ای پیدا کرد.';
        ending =
            'آن‌ها سه گروه از چیزهای شبیه هم ساختند و بدون آسیب به طبیعت، همه را همان‌جا گذاشتند. حالا با نگاه دقیق‌تر، دنیای اطرافشان برایشان تازه شده بود.';
        question = 'در پایان کشف چه کردند؟';
        answer = 'چیزها را مقایسه کردند و سر جایشان گذاشتند';
        wrong1 = 'همه چیز را بدون نگاه کردن به خانه بردند';
        wrong2 = 'گروه‌هایشان را به هم ریختند';
        prompt = 'سه شیء بی‌خطر در خانه پیدا کنید؛ چه شباهت و تفاوتی دارند؟';
        break;
      case StoryMission.patience:
        title = 'راه تازهٔ $name';
        middle =
            '$name می‌خواست با ${place.material} یک شکل زیبا بسازد. شکل اول درست نشد. کمی استراحت کرد، از دوستش کمک گرفت و دوباره با آرامش امتحان کرد.';
        ending =
            'این بار شکل تازه‌ای ساختند. حتی اگر دقیقاً شبیه نقشه نبود، از تلاششان خوشحال بودند و کارشان را به هم نشان دادند.';
        question = 'وقتی کار اول درست نشد، چه کرد؟';
        answer = 'استراحت کرد و دوباره با کمک امتحان کرد';
        wrong1 = 'همه چیز را دور ریخت';
        wrong2 = 'دوستش را سرزنش کرد';
        prompt = 'درباره کاری که با تمرین یاد گرفتی حرف بزن.';
        break;
      case StoryMission.honesty:
        title = 'قول کوچکِ $name';
        middle =
            '$name و دوستش با ${place.material} یک نشان درست کردند. ناخواسته نشان خراب شد. $name گفت: «من اشتباه کردم؛ بیا با هم درستش کنیم.»';
        ending =
            'دوستش از راست‌گویی او خوشحال شد. با هم نشان دیگری ساختند و یاد گرفتند اشتباه را می‌توان با گفت‌وگو و کمک جبران کرد.';
        question = '$name بعد از اشتباهش چه کرد؟';
        answer = 'راستش را گفت و برای جبران کمک کرد';
        wrong1 = 'گفت کار دوستش بوده است';
        wrong2 = 'نشان خراب را پنهان کرد';
        prompt = 'با هم درباره یک اشتباه کوچک و راه جبران آن حرف بزنید.';
        break;
    }
    final options = [answer, wrong1, wrong2];
    // Deterministic shuffle so the correct position is not always first.
    options.shuffle(Random(hero.index * 31 + place.index * 7 + mission.index));
    return FamilyStory(
      title: title,
      pages: List.unmodifiable([opening, middle, ending]),
      question: question,
      options: List.unmodifiable(options),
      correctIndex: options.indexOf(answer),
      parentPrompt: prompt,
    );
  }
}
