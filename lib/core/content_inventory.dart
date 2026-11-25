import '../cartoons/cartoon_data.dart';
import '../content_access_policy.dart';
import '../growth/life_skills_data.dart';
import '../learning_content/children_stories_data.dart';
import '../learning_content/learning_topics.dart';
import '../learning_content/lullabies_data.dart';
import '../learning_content/poems_data.dart';
import '../learning_content/quran_data.dart';
import '../literacy/decodable_stories.dart';
import 'growth/persian_digits.dart';

/// مرجع شمارش محتوا برای متن‌های فروش و صفحهٔ «نسخهٔ کامل».
///
/// چرا یک فایل جدا؟ چون پیش از این، تعداد‌ها در دلِ متن‌های بازاریابی
/// (paywall، فروشگاه، توضیحی کافه‌بازار) دستی نوشته شده بودند. وقتی
/// محتوا زیاد شد، همان متن‌ها قدیمی و **نادرست** می‌ماندند — و یک عدد
/// غلط در صفحهٔ خرید، هم اعتماد والد را می‌شکند هم در بازارهای ایرانی
/// می‌تواند «تبلیغ مخالف واقعیت» تلقی شود.
///
/// حالا هر عدد از خودِ داده خوانده می‌شود؛ پس افزودن محتوا به‌طور
/// خودکار در صفحهٔ خرید درست دیده می‌شود.
abstract final class ContentInventory {
  static int get cartoons => CartoonData.allCartoons.length;
  static int get stories => ChildrenStoriesData.allStories.length;
  static int get decodableStories => DecodableStories.all.length;
  static int get lullabies => LullabiesData.all.length;
  static int get poems => PoemsData.all.length;
  static int get surahs => QuranData.all.length;
  static int get quranVerses => QuranData.totalVerses;
  static int get lifeSkillWorlds => LifeSkillsData.topics.length;
  static int get lifeSkillQuestions =>
      LifeSkillsData.topics.fold<int>(0, (n, t) => n + t.questions.length);

  /// تعداد کل کارت‌های آموزشی نه دنیای یادگیری.
  static int get learningCards =>
      learningTopics.fold<int>(0, (n, t) => n + t.cards.length);

  static int cardsOf(String topicId) =>
      learningTopicById(topicId)?.cards.length ?? 0;

  static int get animals => cardsOf('animals');
  static int get jobs => cardsOf('jobs');
  static int get concepts => cardsOf('concepts');
  static int get colors => cardsOf('colors');
  static int get shapes => cardsOf('shapes');
  static int get body => cardsOf('body');
  static int get fruits => cardsOf('fruits');
  static int get emotions => cardsOf('emotions');

  /// آیتم‌های قفل‌شدهٔ هر مجموعه — همان چیزی که کاربر با خرید باز می‌کند.
  static int get lockedCartoons => cartoons - ContentAccessPolicy.freeCartoonCount;
  static int get lockedStories => stories - ContentAccessPolicy.freeStoryCount;
  static int get lockedLullabies => lullabies - ContentAccessPolicy.freeLullabyCount;
  static int get lockedPoems => poems - ContentAccessPolicy.freePoemCount;
  static int get lockedWorlds =>
      lifeSkillWorlds - ContentAccessPolicy.freeLifeSkillCount;

  /// عددِ فارسی برای نمایش در UI (اپ همه‌جا رقم فارسی می‌خواهد).
  static String fa(int value) => PersianDigits.toFa(value);

  /// فهرستِ ارزش‌های قابل خرید، با اعدادِ زنده.
  ///
  /// ترتيب مهم است: اول چیزی که والد برایش پول می‌دهد (محتوای بیشتر برای
  /// همان بچه)، بعد آرامش خیال (آفلاین/بدون تبلیغ)، بعد پشتیبانی.
  static List<(String title, String emoji, String subtitle)> paywallBenefits() =>
      <(String, String, String)>[
        (
          'همهٔ ${fa(learningCards)} کارت آموزشی و ${fa(animals)} حیوان',
          '🎮',
          'اعداد، رنگ، شکل، حیوانات، شغل، مفاهیم و بدن — ${fa(cardsOf('animals') ~/ 2)} حیوان و ${fa(cardsOf('jobs') ~/ 2)} شغلِ قفل، باز می‌شود',
        ),
        (
          '${fa(lockedStories)} قصهٔ تازه + ${fa(lockedPoems)} شعر + ${fa(lockedLullabies)} لالایی',
          '📚',
          'قصه‌های مصور با کلمات طلایی و مسابقهٔ درک مطلب، همراه با خوانش صوتی',
        ),
        (
          '${fa(lockedCartoons)} کارتون دیگر در کارتون‌کده',
          '🎬',
          'با دروازهٔ شفافِ آنلاین — بقیهٔ جزیره ۱۰۰٪ آفلاین است',
        ),
        (
          '${fa(lockedWorlds)} دنیای مهارت زندگی (از ${fa(lifeSkillQuestions)} سؤال)',
          '🧭',
          'هفته و ماه ایرانی، تومان، ایمنی خانه و خیابان، آداب سفره، نوروز و یلدا',
        ),
        (
          '${fa(quranVerses)} آیهٔ قرآن کودک با معنی فارسی',
          '🕌',
          '${fa(surahs)} سورهٔ کوتاه جزء ۳۰ — همیشه رایگان، بدون هیچ قفل',
        ),
        ('بروزرسانی‌های آینده رایگان', '🎁', 'هر محتوای جدید بدون پرداخت دوباره'),
        ('پشتیبانی مستقیم', '💬', '@Parsaappsadmin — پاسخ در ۲۴ ساعت'),
      ];
}
