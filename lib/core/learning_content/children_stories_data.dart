import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════════════
/// 📚 CHILDREN STORIES DATA — قصه‌خانه مصور و آموزشی کودکان (نسخه پیشرفته)
/// ۲۶ داستان کامل با کلمات طلایی و مسابقه درک مطلب (۱۰ داستان اولیه + ۱۶ افزوده)
/// ═══════════════════════════════════════════════════════════════

enum StoryCategoryType {
  all,
  friendship,
  nature,
  adventure,
  morals,
}

class StoryCategoryInfo {
  final StoryCategoryType type;
  final String title;
  final String emoji;
  final Color color;

  const StoryCategoryInfo({
    required this.type,
    required this.title,
    required this.emoji,
    required this.color,
  });
}

class StoryVocabularyWord {
  final String word;
  final String emoji;
  final String meaning;

  const StoryVocabularyWord({
    required this.word,
    required this.emoji,
    required this.meaning,
  });
}

class StoryQuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const StoryQuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class ChildrenStoryPage {
  final int pageNumber;
  final String title;
  final String text;
  final String? imageAsset;
  final String fallbackEmoji;
  final String interactiveQuestion;
  final List<StoryVocabularyWord> goldenWords;

  const ChildrenStoryPage({
    required this.pageNumber,
    required this.title,
    required this.text,
    this.imageAsset,
    required this.fallbackEmoji,
    required this.interactiveQuestion,
    this.goldenWords = const [],
  });
}

class ChildrenStory {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String coverEmoji;
  final String? coverAsset;
  final StoryCategoryType category;
  final String categoryLabel;
  final String readingTime;
  final String moralMessage;
  final Color themeColor;
  final LinearGradient gradient;
  final List<ChildrenStoryPage> pages;
  final List<StoryQuizQuestion> quizQuestions;
  final bool isFeatured;

  const ChildrenStory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.coverEmoji,
    this.coverAsset,
    required this.category,
    required this.categoryLabel,
    required this.readingTime,
    required this.moralMessage,
    required this.themeColor,
    required this.gradient,
    required this.pages,
    required this.quizQuestions,
    this.isFeatured = false,
  });
}

class ChildrenStoriesData {
  static const List<StoryCategoryInfo> categories = [
    StoryCategoryInfo(
      type: StoryCategoryType.all,
      title: 'همه داستان‌ها',
      emoji: '📚',
      color: Color(0xFF5C6BC0),
    ),
    StoryCategoryInfo(
      type: StoryCategoryType.friendship,
      title: 'دوستی و مهربانی',
      emoji: '🤝',
      color: Color(0xFF7E57C2),
    ),
    StoryCategoryInfo(
      type: StoryCategoryType.nature,
      title: 'طبیعت و حیوانات',
      emoji: '🌲',
      color: Color(0xFF43A047),
    ),
    StoryCategoryInfo(
      type: StoryCategoryType.adventure,
      title: 'ماجراجویی و شجاعت',
      emoji: '🚀',
      color: Color(0xFFFB8C00),
    ),
    StoryCategoryInfo(
      type: StoryCategoryType.morals,
      title: 'پند و اخلاق',
      emoji: '🌟',
      color: Color(0xFFE91E63),
    ),
  ];

  static const List<ChildrenStory> allStories = [
    // ──────────────────────────────────────────────
    // ۱. فندقی و خرس کوچولوی مهربان
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_bear_friendship',
      title: 'فندقی و خرس کوچولوی مهربان',
      subtitle: 'ماجرای ساختن پل دوستی در جنگل سبز',
      description: 'فندقی در یک روز آفتابی در جنگل با خرس کوچولویی آشنا می‌شود که می‌خواهد از رودخانه خروشان عبور کند. آن‌ها با همکاری هم پلی زیبا می‌سازند.',
      coverEmoji: '🐻',
      coverAsset: 'assets/stories/story_1_page_1.webp',
      category: StoryCategoryType.friendship,
      categoryLabel: 'دوستی و مهربانی',
      readingTime: '۴ دقیقه',
      moralMessage: 'همکاری و کمک به دوستان، کارهای سخت را آسان و شیرین می‌کند.',
      themeColor: Color(0xFF8D6E63),
      gradient: LinearGradient(
        colors: [Color(0xFF6D4C41), Color(0xFFA1887F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'دیدار در کنار رودخانه خروشان',
          text: 'یک روز صبح زود، وقتی خورشید طلایی تازه به درختان جنگل تابیده بود، فندقی کوله‌پشتی کوچکش را برداشت تا در جنگل قدم بزند. صدای آواز پرندگان و عطر گل‌های وحشی همه‌جا را پر کرده بود. ناگهان در کنار رودخانه، خرس کوچولویی به نام «پشمالو» را دید که ناراحت نشسته است. پشمالو گفت: «فندقی جان! کندوی عسل من آن طرف رودخانه است، اما آب رودخانه خیلی تند و عمیق است و من نمی‌توانم عبور کنم!» فندقی لبخندی زد و گفت: «نگران نباش، ما با هم یک راه خوب پیدا می‌کنیم.»',
          imageAsset: 'assets/stories/story_1_page_1.webp',
          fallbackEmoji: '🐻',
          interactiveQuestion: 'اگر تو جای فندقی بودی، چه پیشنهادی به خرس کوچولو می‌دادی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'خروشان', emoji: '🌊', meaning: 'آب تند، پر سر و صدا و پرقدرت'),
            StoryVocabularyWord(word: 'کوله‌پشتی', emoji: '🎒', meaning: 'کیفی که روی شانه و پشت قرار می‌گیرد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'ساختن پل چوبی با همکاری هم',
          text: 'فندقی و پشمالو تصمیم گرفتند با شاخه‌های خشک و محکم درختان افتاده، یک پل قوی بسازند. فندقی شاخه‌های کوچک‌تر را جمع می‌کرد و پشمالو با دست‌های قوی خود تنه‌های بزرگ را کنار هم قرار می‌داد. آن‌ها با بندهای گیاهی شاخه‌ها را محکم به هم گره زدند. هر بار که خسته می‌شدند، به هم امید می‌دادند و می‌خندیدند. بعد از یک ساعت تلاش، پل چوبی و زیبای آن‌ها آماده شد. پرندگان جنگل روی شاخه‌ها نشستند و برای کار گروهی آن‌ها آواز خواندند.',
          imageAsset: 'assets/stories/story_1_page_2.webp',
          fallbackEmoji: '🪵',
          interactiveQuestion: 'چرا کار کردن با دوستان، سریع‌تر از کار تنهایی پیش می‌رود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'همکاری', emoji: '🤝', meaning: 'کار کردن با هم برای رسیدن به یک هدف مشترک'),
            StoryVocabularyWord(word: 'امیدواری', emoji: '🌟', meaning: 'باور داشتن به اینکه اتفاق‌های خوب می‌افتد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'جشن عسل و شیرینی دوستی',
          text: 'پشمالو با خوشحالی و آرامش از روی پل عبور کرد و کندوی عسل تازه و معطرش را آورد. او به فندقی گفت: «بدون کمک و فکر عالی تو، هرگز نمی‌توانستم به اینجا برسم! این عسل شیرین هدیه دوستی ماست.» فندقی و پشمالو زیر سایه درخت بلوط نشستند و با هم عسل خوردند. فندقی فهمید که شیرین‌ترین چیز در دنیا، داشتن یک دوست خوب و کمک کردن به دیگران است.',
          imageAsset: 'assets/stories/story_1_page_3.webp',
          fallbackEmoji: '🍯',
          interactiveQuestion: 'آخرین باری که به یکی از دوستان یا خانواده‌ات کمک کردی کی بود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'معطر', emoji: '🌸', meaning: 'خوشبو و دارای عطر شیرین'),
            StoryVocabularyWord(word: 'هدیه', emoji: '🎁', meaning: 'چیزی که با عشق به کسی می‌دهیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'فندقی و خرس کوچولو برای عبور از رودخانه چه چیزی ساختند؟',
          options: ['یک پل چوبی 🪵', 'یک قایق کاغذی ⛵', 'یک بادکنک بزرگ 🎈'],
          correctIndex: 0,
          explanation: 'آفرین! آن‌ها با هم از شاخه‌ها و تنه‌های درخت یک پل چوبی محکم ساختند.',
        ),
        StoryQuizQuestion(
          question: 'پشمالو به عنوان هدیه دوستی چه چیزی به فندقی داد؟',
          options: ['هویج تازه 🥕', 'عسل شیرین 🍯', 'سیب سرخ 🍎'],
          correctIndex: 1,
          explanation: 'دقیقا! پشمالو کندوی عسل شیرین و خوشمزه‌اش را با فندقی تقسیم کرد.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۲. سفر پروانه طلایی به باغ گل‌ها
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_golden_butterfly',
      title: 'سفر پروانه طلایی به باغ گل‌ها',
      subtitle: 'قصه شجاعت و صبر یک کرم ابریشم کوچک',
      description: 'کرم ابریشم کوچکی به نام «حنا» آرزو داشت پرواز کند. او با صبر در برابر باران و باد مقاومت کرد تا روزی به پروانه‌ای درخشان تبدیل شد.',
      coverEmoji: '🦋',
      coverAsset: 'assets/stories/story_2_page_3.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'با صبر و تلاش، بزرگ‌ترین آرزوها هم به حقیقت تبدیل می‌شوند.',
      themeColor: Color(0xFFAB47BC),
      gradient: LinearGradient(
        colors: [Color(0xFF8E24AA), Color(0xFFCE93D8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'آرزوی بزرگ حنا کوچولو',
          text: 'حنا، کرم ابریشم سبز و کوچکی بود که روی برگ‌های پهن درخت توت زندگی می‌کرد. او هر روز به پرندگان و زنبورها نگاه می‌کرد که آزادانه در آسمان آبی پرواز می‌کردند. حنا با خودش می‌گفت: «چقدر شگفت‌انگیز است که بتوانی باغ‌های دوردست را از بالا ببینی!» بعضی از حشره‌ها به او می‌گفتند: «تو خیلی کوچکی، همیشه روی همین برگ‌ها خواهی ماند.» اما حنا در قلبش می‌دانست که روزی نوبت پرواز او هم می‌رسد.',
          imageAsset: 'assets/stories/story_2_page_1.webp',
          fallbackEmoji: '🐛',
          interactiveQuestion: 'بزرگ‌ترین آرزوی تو چیست که دوست داری به آن برسی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'آرزو', emoji: '✨', meaning: 'خواستن یک اتفاق زیبا برای آینده'),
            StoryVocabularyWord(word: 'شگفت‌انگیز', emoji: '🤩', meaning: 'بسیار جالب و هیجان‌انگیز'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'مقاومت در روز بارانی و سرد',
          text: 'یک روز عصر، باران بهاری و باد شدیدی شروع به وزیدن کرد. قطره‌های درشت باران برگ‌ها را تکان می‌دادند. حنا با شجاعت خودش را به ساقه درخت چسباند و یک پیله ابریشمی گرم و نرم دور خودش بافت. درون پیله تاریک و ساکت بود، اما حنا نمی‌ترسید. او با صبر انتظار کشید و می‌دانست که برای بزرگ شدن و تغییر کردن، گاهی باید صبور بود و سختی‌ها را تحمل کرد.',
          imageAsset: 'assets/stories/story_2_page_2.webp',
          fallbackEmoji: '🌧️',
          interactiveQuestion: 'وقتی با یک کار سخت یا انتظار طولانی روبرو می‌شوی چه کار می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پیله', emoji: '🧶', meaning: 'خانه‌ای کوچک و ابریشمی برای رشد کردن'),
            StoryVocabularyWord(word: 'صبور', emoji: '🧘', meaning: 'کسی که آرامش دارد و عجله نمی‌کند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'پرواز به سوی گل‌های رز',
          text: 'چند روز بعد، خورشید گرم و مهربان دوباره تابید. پیله حنا آرام‌آرام باز شد و او بال‌های طلایی و زیبایش را باز کرد. حنا دیگر کرم ابریشم کوچک نبود؛ او به یک پروانه طلایی خیره‌کننده تبدیل شده بود! وقتی به پرواز درآمد، نسیم او را به سمت باغ گل‌های رز و نیلوفر برد. گل‌ها با شادی به حنا خوش‌آمد گفتند. حنا فهمید که صبر و امیدواری، زیباترین پاداش‌ها را به همراه دارد.',
          imageAsset: 'assets/stories/story_2_page_3.webp',
          fallbackEmoji: '🦋',
          interactiveQuestion: 'چرا صبر کردن باعث موفقیت‌های بزرگ می‌شود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'خیره‌کننده', emoji: '🌟', meaning: 'بسیار زیبا و درخشان'),
            StoryVocabularyWord(word: 'نسیم', emoji: '🍃', meaning: 'باد ملایم، خنک و دلنشین'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'حنا در ابتدای داستان چه حیوانی بود؟',
          options: ['یک کرم ابریشم سبز 🐛', 'یک کفشدوزک قرمز 🐞', 'یک زنبور عسل 🐝'],
          correctIndex: 0,
          explanation: 'آفرین! حنا یک کرم ابریشم کوچک و بااراده بود.',
        ),
        StoryQuizQuestion(
          question: 'حنا بعد از صبر کردن در پیله به چه چیزی تبدیل شد؟',
          options: ['یک پرنده کوچک 🐦', 'یک پروانه طلایی 🦋', 'یک گل نیلوفر 🌸'],
          correctIndex: 1,
          explanation: 'دقیقا! او بال‌های طلایی درآورد و تبدیل به پروانه‌ای زیبا شد.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۳. موش‌موشی و راز دانه هلو
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_peach_seed',
      title: 'موش‌موشی و راز دانه هلو',
      subtitle: 'داستان مراقبت از زمین و درختکاری',
      description: 'موش‌موشی دانه صورتی یک هلو را در دشت پیدا می‌کند. او به جای دور انداختن، آن را می‌کارد و با مهر از آن مراقبت می‌کند.',
      coverEmoji: '🍑',
      coverAsset: 'assets/stories/story_3_page_3.webp',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'مراقبت از طبیعت و کاشتن درخت، زمین را برای همه زیباتر می‌کند.',
      themeColor: Color(0xFF43A047),
      gradient: LinearGradient(
        colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'پیدا کردن دانه جادویی در دشت',
          text: 'موش‌موشی در حال بازی در دشت سرسبز بود که ناگهان چشمش به یک دانه درشت و چوبی افتاد. دانه، هسته یک هلوی شیرین بود که کسی آن را جا گذاشته بود. موش‌موشی دانه را بو کرد و با خودش گفت: «اگر این دانه را زیر خاک پنهان کنم و به آن آب بدهم، شاید یک روز درخت زیبایی شود!» او با پنجه‌های کوچکش گودالی نرم کند و دانه را با مهربانی در دل خاک گذاشت.',
          imageAsset: 'assets/stories/story_3_page_1.webp',
          fallbackEmoji: '🌱',
          interactiveQuestion: 'آیا تا به حال دانه یا گلی را در گلدان یا باغچه کاشته‌ای؟',
          goldenWords: [
            StoryVocabularyWord(word: 'هسته', emoji: '🌰', meaning: 'دانه سفت وسط میوه‌ها مثل هلو و زردآلو'),
            StoryVocabularyWord(word: 'گودال', emoji: '🕳️', meaning: 'چاله‌ای کوچک که در خاک کنده می‌شود'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'آبیاری روزانه و انتظار سبز',
          text: 'هر روز صبح، موش‌موشی با آب‌پاش کوچکش به سراغ باغچه می‌رفت. او آب تازه چشمه را پای خاک می‌ریخت و حتی برای دانه کوچک شعر می‌خواند. روزها گذشت؛ ابتدا هیچ خبری نبود، اما یک روز صبح، دو جوانه سبز و کوچک از زیر خاک بیرون آمدند! موش‌موشی از خوشحالی فریاد زد: «سلام جوانه کوچولو! به دنیا خوش آمدی.» او اطراف جوانه را تمیز کرد تا نور خورشید به خوبی به آن برسد.',
          imageAsset: 'assets/stories/story_3_page_2.webp',
          fallbackEmoji: '🌿',
          interactiveQuestion: 'گیاهان برای رشد کردن به چه چیزهایی نیاز دارند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'آبیاری', emoji: '💧', meaning: 'آب دادن به گیاهان و درخت‌ها'),
            StoryVocabularyWord(word: 'جوانه', emoji: '🌱', meaning: 'برگ و ساقه تازه و کوچکی که از خاک بیرون می‌آید'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'درخت پربار و شادی حیوانات جنگل',
          text: 'با گذشت زمان، آن جوانه کوچک به درختی تنومند با شکوفه‌های صورتی و سپس هلوهای آبدار و شیرین تبدیل شد! موش‌موشی همه دوستانش؛ سنجاب، خرگوش و پرنده‌ها را دعوت کرد تا از میوه‌های درخت بخورند. درختی که با محبت و صبر موش‌موشی کاشته شده بود، اکنون سایه و خوراکی همه حیوانات شده بود. همه از موش‌موشی به خاطر کار ارزشمندش تشکر کردند.',
          imageAsset: 'assets/stories/story_3_page_3.webp',
          fallbackEmoji: '🍑',
          interactiveQuestion: 'کاشتن درخت چه فایده‌هایی برای حیوانات و انسان‌ها دارد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تنومند', emoji: '🌳', meaning: 'بزرگ، قوی و محکم'),
            StoryVocabularyWord(word: 'شکوفه', emoji: '🌸', meaning: 'گل‌های زیبای درختان میوه در فصل بهار'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'موش‌موشی در دشت چه دانه‌ای را پیدا کرد؟',
          options: ['هسته یک هلو 🍑', 'دانه هندوانه 🍉', 'دانه گندم 🌾'],
          correctIndex: 0,
          explanation: 'آفرین! او هسته یک هلوی شیرین را پیدا کرد و در خاک کاشت.',
        ),
        StoryQuizQuestion(
          question: 'موش‌موشی برای رشد کردن جوانه چه کارهایی کرد؟',
          options: ['هر روز به آن آب داد و مراقبت کرد 💧', 'آن را در تاریکی گذاشت 🌑', 'فراموش کرد به آن سر بزند ❌'],
          correctIndex: 0,
          explanation: 'دقیقا! او هر روز آب تازه چشمه را پای جوانه می‌ریخت و با مهربانی مواظبش بود.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۴. سنجاب کوچولو و گردوهای گمشده
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_squirrel_walnuts',
      title: 'سنجاب کوچولو و گردوهای گمشده',
      subtitle: 'داستان راستگویی و امانت‌داری',
      description: 'سنجاب کوچولو سبدی پر از گردوهای طلایی پیدا می‌کند. او با اینکه خیلی گرسنه است، تصمیم می‌گیرد صاحب واقعی آن را پیدا کند.',
      coverEmoji: '🐿️',
      coverAsset: 'assets/stories/story_4_page_1.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'راستگویی و امانت‌داری، حس اعتماد و دوستی را در دل‌ها ایجاد می‌کند.',
      themeColor: Color(0xFFD84315),
      gradient: LinearGradient(
        colors: [Color(0xFFBF360C), Color(0xFFFF7043)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'سبد پر از گردو در پاییز رنگارنگ',
          text: 'فصل پاییز بود و برگ‌های زرد و نارنجی جنگل را پوشانده بودند. «فندق‌چه»، سنجاب کوچک و باهوش، به دنبال آذوقه زمستانی می‌گشت. ناگهان زیر درخت کهنسال افرا، سبدی کوچک پر از گردوهای درشت و طلایی دید! شکم فندق‌چه غارغار می‌کرد و دلش می‌خواست همه گردوها را به خانه ببرد. اما ایستاد و فکر کرد: «این گردوها مال من نیست. حتماً کسی با زحمت زیاد آن‌ها را جمع کرده است.»',
          imageAsset: 'assets/stories/story_4_page_1.webp',
          fallbackEmoji: '🐿️',
          interactiveQuestion: 'وقتی چیزی پیدا می‌کنی که مال تو نیست، بهترین کار چیست؟',
          goldenWords: [
            StoryVocabularyWord(word: 'آذوقه', emoji: '🌰', meaning: 'غذایی که برای زمستان یا روزهای بعد ذخیره می‌شود'),
            StoryVocabularyWord(word: 'کهنسال', emoji: '🌳', meaning: 'درخت یا موجودی که بسیار قدیمی و باسابقه است'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'جستجو برای پیدا کردن صاحب سبد',
          text: 'فندق‌چه سبد را برداشته و در سراسر جنگل راه افتاد. او از دارکوب پرسید: «آیا شما سبد گردو گم کرده‌اید؟» دارکوب گفت: «نه عزیزم، غذای من حشرات درختان است.» سپس از خرگوش پرسید، اما خرگوش هم گفت که دنبال هویج است. سرانجام به خانه جغد پیر دانا رسید. جغد پیر با دیدن سبد اشک در چشمانش جمع شد و گفت: «اوه! این گردوها غذای زمستانی من بود که وقتی بالم درد می‌کرد اینجا جا گذاشتم.»',
          fallbackEmoji: '🦉',
          interactiveQuestion: 'چرا فندق‌چه تسلیم نشد و به پرسیدن ادامه داد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'صاحب', emoji: '🏡', meaning: 'کسی که وسیله یا چیزی متعلق به اوست'),
            StoryVocabularyWord(word: 'دانا', emoji: '🦉', meaning: 'فرد باهوش و با تجربه که چیزهای زیادی می‌داند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'پاداش صداقت و قلب مهربان',
          text: 'جغد پیر از صداقت و امانت‌داری سنجاب کوچولو آن‌قدر خوشحال شد که نیمی از گردوها را به عنوان پاداش به او هدیه داد و گفت: «تو درستکارترین سنجاب جنگل هستی!» از آن روز به بعد، جغد دانا و فندق‌چه دوستان صمیمی شدند و همه حیوانات جنگل به فندق‌چه اعتماد کامل داشتند. راستگویی باعث شد او هم غذا به دست آورد و هم یک دوست عالی پیدا کند.',
          fallbackEmoji: '🌰',
          interactiveQuestion: 'چه حسی به آدم دست می‌دهد وقتی کار درست را انجام می‌دهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'صداقت', emoji: '💖', meaning: 'راستگو بودن و کار درست را انجام دادن'),
            StoryVocabularyWord(word: 'امانت‌داری', emoji: '🤝', meaning: 'مواظبت کردن از وسایل دیگران و پس دادن به موقع'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'صاحب واقعی سبد گردوها چه کسی بود؟',
          options: ['جغد پیر و دانا 🦉', 'خرگوش سفید 🐰', 'دارکوب پرنده 🐦'],
          correctIndex: 0,
          explanation: 'آفرین! سبد گردوها متعلق به جغد پیر بود که وقتی بالش درد می‌کرد آن را جا گذاشته بود.',
        ),
        StoryQuizQuestion(
          question: 'جغد پیر بعد از پس گرفتن گردوها چه کاری انجام داد؟',
          options: ['نصف گردوها را به سنجاب هدیه داد 🎁', 'هیچ چیزی نگفت ❌', 'ناراحت شد 🙁'],
          correctIndex: 0,
          explanation: 'دقیقا! جغد از صداقت سنجاب خوشحال شد و نیمی از گردوها را به عنوان پاداش به او داد.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۵. جشن بزرگ حیوانات در جنگل شکرستان
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_forest_party',
      title: 'جشن بزرگ حیوانات در جنگل شکرستان',
      subtitle: 'قصه کار تیمی و همدلی حیوانات',
      description: 'حیوانات جنگل شکرستان تصمیم می‌گیرند جشن پاییزی برگزار کنند. هرکدام با استعداد ویژه خود در آماده‌سازی جشن شرکت می‌کنند.',
      coverEmoji: '🎉',
      coverAsset: 'assets/stories/story_5_page_1.webp',
      category: StoryCategoryType.friendship,
      categoryLabel: 'دوستی و مهربانی',
      readingTime: '۴ دقیقه',
      moralMessage: 'هر کسی استعداد خاصی دارد و با اتحاد، کارهای شگفت‌انگیزی انجام می‌شود.',
      themeColor: Color(0xFFE91E63),
      gradient: LinearGradient(
        colors: [Color(0xFFC2185B), Color(0xFFF06292)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'جلسه برنامه‌ریزی جشن پاییزی',
          text: 'در قلب جنگل شکرستان، همه حیوانات دور هم جمع شدند تا جشن سالانه پاییز را برگزار کنند. گوزن گفت: «ما به تزیینات، غذای خوشمزه و موسیقی زنده نیاز داریم!» خرگوش کوچولو گفت: «اما چطور این همه کار را تا غروب انجام دهیم؟» فندقی جلو آمد و گفت: «اگر هر کس کاری که در آن ماهر است را انجام دهد، جشن ما بی‌نظیر می‌شود.» همه حیوانات با هیجان موافقت کردند.',
          imageAsset: 'assets/stories/story_5_page_1.webp',
          fallbackEmoji: '🦌',
          interactiveQuestion: 'تو در چه کاری مهارت داری که می‌توانی به دوستانت کمک کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'سالانه', emoji: '📅', meaning: 'جشن یا اتفاقی که هر سال یک بار برگزار می‌شود'),
            StoryVocabularyWord(word: 'ماهر', emoji: '⭐', meaning: 'کسی که کاری را خیلی خوب و حرفه‌ای بلد است'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'تقسیم کار و تلاش هماهنگ',
          text: 'سنجاب‌ها با سرعت ریسه‌های گل و میوه را روی درختان آویزان کردند. خرس مهربان میزهای بزرگ چوبی را چید و سبدهای تمشک را روی آن‌ها گذاشت. پرنده‌ها نت‌های موسیقی را تمرین کردند و کرم‌های شب‌تاب قول دادند که شب جشن، نور کافی برای رقص و شادی ایجاد کنند. هیچ کس بیکار نبود و همه با لبخند و انرژی برای خوشحالی جمع تلاش می‌کردند.',
          imageAsset: 'assets/stories/story_5_page_2.webp',
          fallbackEmoji: '🎨',
          interactiveQuestion: 'چرا تقسیم کار باعث می‌شود کسی خسته نشود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'ریسه', emoji: '🎉', meaning: 'چراغ‌ها یا گل‌های رنگارنگی که برای تزیین آویزان می‌کنند'),
            StoryVocabularyWord(word: 'شب‌تاب', emoji: '✨', meaning: 'حشره‌های کوچکی که شب‌ها از خودشان نور می‌دهند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'شبی پر از خنده، نور و آواز',
          text: 'وقتی شب فرا رسید، جنگل شکرستان مانند یک سرزمین رؤیایی می‌درخشید. حیوانات دست در دست هم دور آتش رقصیدند و آواز خواندند. همه فهمیدند که هیچ حیوانی به تنهایی نمی‌توانست چنین جشن بزرگی را برپا کند، اما وقتی همه با هم همدل و متحد باشند، شادترین لحظات ساخته می‌شود. آن شب تا مدت‌ها در یاد همه حیوانات جنگل ماند.',
          imageAsset: 'assets/stories/story_5_page_3.webp',
          fallbackEmoji: '🌟',
          interactiveQuestion: 'بهترین جشنی که تا به حال با خانواده یا دوستانت داشته‌ای چه بود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'همدل', emoji: '💖', meaning: 'کسانی که با مهربانی با هم هم‌فکر و دوست هستند'),
            StoryVocabularyWord(word: 'متحد', emoji: '🤝', meaning: 'کسانی که دست به دست هم می‌دهند تا موفق شوند'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'کرم‌های شب‌تاب چه مسئولیتی در جشن بر عهده گرفتند؟',
          options: ['ایجاد نور برای رقص و شادی شبانه ✨', 'چیدن میزهای میوه 🍇', 'خواندن آواز 🎶'],
          correctIndex: 0,
          explanation: 'آفرین! کرم‌های شب‌تاب با نور درخشان خود جنگل را برای جشن روشن کردند.',
        ),
        StoryQuizQuestion(
          question: 'راز موفقیت حیوانات در برگزاری جشن بزرگ چه بود؟',
          options: ['تقسیم کار و همکاری با هم 🤝', 'اینکه یک نفر تنهایی همه کارها را کرد ❌', 'عجله کردن و دعوا 🙁'],
          correctIndex: 0,
          explanation: 'دقیقا! هر حیوان کاری را که در آن ماهر بود انجام داد و با هم یک جشن عالی ساختند.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۶. اردک کوچولو که می‌خواست پرواز کند
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_duck_swim',
      title: 'اردک کوچولو که می‌خواست پرواز کند',
      subtitle: 'داستان خودشناسی و پذیرش توانایی‌ها',
      description: 'اردک زرد کوچکی به نام «حنایی» غصه می‌خورد که چرا مثل عقاب پرواز نمی‌کند، تا اینکه استعداد بی‌نظیرش در شنا را کشف کرد.',
      coverEmoji: '🦆',
      coverAsset: 'assets/stories/story_6_page_3.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'هر موجودی توانایی منحصربه‌فرد خودش را دارد؛ خودت را با دیگران مقایسه نکن.',
      themeColor: Color(0xFF0288D1),
      gradient: LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF29B6F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'نگاه به آسمان و آرزوی پرواز بلند',
          text: 'حنایی، جوجه‌اردک زرد و بامزه‌ای بود که در کنار برکه زندگی می‌کرد. او هر روز عقاب‌ها و شاهین‌ها را می‌دید که در اوج آسمان پرواز می‌کردند. حنایی بال‌های کوتاهش را تکان می‌داد، اما فقط چند قدم بالاتر از زمین می‌پرید و بعد می‌افتاد. او غمگین کنار برکه نشست و گفت: «چرا من نمی‌توانم مثل پرنده‌های بزرگ پرواز کنم؟ آیا من پرنده ضعیفی هستم؟»',
          imageAsset: 'assets/stories/story_6_page_1.webp',
          fallbackEmoji: '🦆',
          interactiveQuestion: 'آیا تا به حال دوست داشته‌ای کاری را انجام دهی که دیگران انجام می‌دهند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'برکه', emoji: '🌊', meaning: 'حوضچه یا استخر طبیعی آب در دل طبیعت'),
            StoryVocabularyWord(word: 'اوج', emoji: '🦅', meaning: 'بالاترین نقطه آسمان'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'گفتگو با قو دانای برکه',
          text: 'قو سفید و دانای برکه آرام به سوی حنایی شنا کرد و گفت: «حنایی جان، آسمان جای زیبای عقاب است، اما آیا تا به حال دیده‌ای عقاب بتواند در آب‌های زلال شنا کند و زیر آب شیرجه بزند؟ خداوند به هر کدام از ما استعدادی داده است.» سپس از حنایی خواست که همراه او وارد برکه آبی و آرام شود.',
          imageAsset: 'assets/stories/story_6_page_2.webp',
          fallbackEmoji: '🦢',
          interactiveQuestion: 'به نظر تو چه تفاوتی بین اردک و عقاب وجود دارد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'زلال', emoji: '💧', meaning: 'آب بسیار تمیز، شفاف و روشن'),
            StoryVocabularyWord(word: 'استعداد', emoji: '⭐', meaning: 'توانایی ویژه‌ای که در وجود هر نفر قرار دارد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'رقص در آب و شادی کشف استعداد',
          text: 'حنایی وارد برکه شد و پاهای پرده‌دارش را تکان داد. او مثل یک قایق کوچک و سریع روی آب سر خورد! او می‌توانست به راحتی شیرجه بزند و نیلوفرهای آبی را تماشا کند. حنایی خندید و فهمید که شاید در آسمان بلند نپرد، اما در برکه بهترین و سریع‌ترین شناگر است! او یاد گرفت که خودش را دوست داشته باشد و به توانایی‌هایش افتخار کند.',
          imageAsset: 'assets/stories/story_6_page_3.webp',
          fallbackEmoji: '🌊',
          interactiveQuestion: 'تو چه ویژگی خاصی داری که تو را منحصر‌به‌فرد می‌کند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پرده‌دار', emoji: '🦆', meaning: 'پاهایی مثل اردک که برای شنا کردن در آب عالی هستند'),
            StoryVocabularyWord(word: 'افتخار', emoji: '🏆', meaning: 'حس سربلندی و خوشحالی از توانایی‌ها و کارهای خوب'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چه کسی به حنایی کمک کرد تا استعداد اصلی‌اش را بشناسد؟',
          options: ['قو سفید و دانای برکه 🦢', 'عقاب آسمان 🦅', 'سنجاب جنگل 🐿️'],
          correctIndex: 0,
          explanation: 'آفرین! قو مهربان او را به داخل برکه برد تا شیرجه زدن و شنا کردنش را ببیند.',
        ),
        StoryQuizQuestion(
          question: 'حنایی چه استعدادی داشت که عقاب‌ها نداشتند؟',
          options: ['شنا کردن سریع و شیرجه زدن در آب زلال 🌊', 'دویدن روی کوه 🏔️', 'خوابیدن روی درخت 🌲'],
          correctIndex: 0,
          explanation: 'دقیقا! حنایی بهترین شناگر برکه بود و با شادی در آب شنا می‌کرد.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۷. آوازخوان کوچولوی شهر پرنده‌ها
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_singer_bird',
      title: 'آوازخوان کوچولوی شهر پرنده‌ها',
      subtitle: 'غلبه بر خجالت و ابراز هنر',
      description: 'سار کوچولو صدای بسیار زیبایی داشت اما از خواندن در جمع خجالت می‌کشید. دوستانش به او اعتماد به نفس دادند تا در کنسرت جنگل بخواند.',
      coverEmoji: '🐦',
      coverAsset: 'assets/stories/story_7_page_3.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'اعتماد به نفس و باور به خود، زیبایی‌های درونی ما را به دنیا نشان می‌دهد.',
      themeColor: Color(0xFFF57C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFB74D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'آواز پنهانی روی شاخه شکوفه‌ها',
          text: 'در شهر پرنده‌ها، «ساراک» پرنده کوچک و سرخ‌رنگی بود که وقتی تنها بود، زیباترین آوازهای جنگل را می‌خواند. اما به محض اینکه پرنده‌های دیگر نزدیک می‌شدند، او ساکت می‌شد و پشت برگ‌ها پنهان می‌شد. او می‌ترسید که صدایش به اندازه کافی خوب نباشد یا دیگران به او بخندند. فندقی آواز ساراک را شنید و گفت: «صدای تو مثل باران بهاری دلنشین است!»',
          imageAsset: 'assets/stories/story_7_page_1.webp',
          fallbackEmoji: '🎶',
          interactiveQuestion: 'آیا تا به حال از نشان دادن نقاشی یا هنرت به دیگران خجالت کشیده‌ای؟',
          goldenWords: [
            StoryVocabularyWord(word: 'دلنشین', emoji: '🌸', meaning: 'چیزی که بسیار شیرین و خوشایند قلب است'),
            StoryVocabularyWord(word: 'پنهان', emoji: '🍃', meaning: 'مخفی شدن و در دید دیگران نبودن'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'دعوت به کنسرت بزرگ جنگل',
          text: 'جشنواره موسیقی جنگل نزدیک بود. فندقی از ساراک خواست تا به عنوان خواننده ویژه در صحنه حاضر شود. ساراک اول گفت: «نه، قلبم تند می‌تپد و می‌ترسم!» اما فندقی به او گفت: «ترسیدن طبیعی است، اما وقتی چشمانت را ببندی و با عشق بخوانی، همه با تو همراه می‌شوند. ما همه تشویقت می‌کنیم.»',
          imageAsset: 'assets/stories/story_7_page_2.webp',
          fallbackEmoji: '🎤',
          interactiveQuestion: 'چطور می‌توانیم به دوستی که خجالت می‌کشد امید و شجاعت بدهیم؟',
          goldenWords: [
            StoryVocabularyWord(word: 'جشنواره', emoji: '🎪', meaning: 'مراسم شاد و بزرگی که هنرمندان هنر خود را نشان می‌دهند'),
            StoryVocabularyWord(word: 'شجاعت', emoji: '🦁', meaning: 'انجام دادن کار درست حتی وقتی کمی می‌ترسیم'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'تشویق پرشور حیوانات و شادی ساراک',
          text: 'روز کنسرت فرا رسید. ساراک روی شاخه اصلی ایستاد؛ ابتدا نفس عمیقی کشید و سپس شروع به خواندن کرد. صدای دلنشین او در تمام جنگل پیچید. همه حیوانات ساکت شدند و با شگفتی گوش کردند. در پایان آواز، صدای دست زدن و تشویق حیوانات آسمان را پر کرد! ساراک با خوشحالی تعظیم کرد و فهمید که شجاعت یعنی غلبه بر ترس.',
          imageAsset: 'assets/stories/story_7_page_3.webp',
          fallbackEmoji: '👏',
          interactiveQuestion: 'چه احساسی داری وقتی دوستانت تو را تشویق می‌کنند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تشویق', emoji: '👏', meaning: 'دست زدن و تحسین کردن کارهای خوب دیگران'),
            StoryVocabularyWord(word: 'تعظیم', emoji: '🌟', meaning: 'خم شدن مؤدبانه برای تشکر از بینندگان'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا ساراک در ابتدا آواز نمی‌خواند؟',
          options: ['خجالت می‌کشید و می‌ترسید دیگران به او بخندند 🙈', 'صدایش را دوست نداشت 🙁', 'خوابش می‌آمد 😴'],
          correctIndex: 0,
          explanation: 'آفرین! ساراک پرنده خجالتی بود، اما با کمک فندقی شجاعت پیدا کرد.',
        ),
        StoryQuizQuestion(
          question: 'وقتی ساراک در کنسرت آواز خواند حیوانات چه کار کردند؟',
          options: ['با شگفتی گوش دادند و او را پرشور تشویق کردند 👏', 'از جنگل رفتند ❌', 'ساکت ماندند 🙁'],
          correctIndex: 0,
          explanation: 'دقیقا! همه حیوانات با دست زدن و شادی از صدای زیبای او تشکر کردند.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۸. فندقی و راز سیاره الماس
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_diamond_planet',
      title: 'فندقی و راز سیاره الماس',
      subtitle: 'سفر فضایی شگفت‌انگیز برای کشف دانایی',
      description: 'فندقی با موشک مقوایی و تخیل قوی خود به سیاره‌های دور سفر می‌کند و کشف می‌کند که ارزشمندترین الماس جهان، دانش و مهربانی است.',
      coverEmoji: '🚀',
      coverAsset: 'assets/stories/story_8_page_1.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'دانش، یادگیری و کتاب خواندن، ارزشمندترین گنج‌های جهان هستند.',
      themeColor: Color(0xFF3949AB),
      gradient: LinearGradient(
        colors: [Color(0xFF1A237E), Color(0xFF5C6BC0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'ساخت موشک فضایی در اتاق بازی',
          text: 'یک شب پرستاره، فندقی با جعبه‌های مقوایی، چسب و رنگ‌های درخشان یک موشک فضایی ساخت. او کلاه فضانوردی‌اش را گذاشت و گفت: «شماره معکوس: ۳، ۲، ۱... پرتاب!» با قدرت تخیل، موشک فندقی به سوی آسمان شب و میان ستارگان چشمک‌زن پرواز کرد. او از کنار ماه نقره‌ای و سیارک‌های رنگارنگ عبور کرد تا به سیاره‌ای ناشناخته رسید.',
          imageAsset: 'assets/stories/story_8_page_1.webp',
          fallbackEmoji: '🌌',
          interactiveQuestion: 'اگر یک موشک فضایی داشتی، دوست داشتی به کدام سیاره سفر کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تخیل', emoji: '💭', meaning: 'تصور کردن چیزهای زیبا و شگفت‌انگیز در ذهن'),
            StoryVocabularyWord(word: 'سیارک', emoji: '☄️', meaning: 'سنگ‌های فضایی کوچک که در آسمان حرکت می‌کنند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'فرود روی سیاره درخشان و عجیب',
          text: 'سیاره جدید پر از کوه‌های بلوری و نورهای رنگین‌کمانی بود. فندقی ربات مهربانی به نام «بیت‌بیت» را دید. بیت‌بیت گفت: «به سیاره الماس خوش آمدی! آیا می‌دانی بزرگ‌ترین گنج این سیاره کجاست؟» فندقی فکر کرد شاید گنج، سنگ‌های الماس درخشان باشد، اما بیت‌بیت او را به یک کتابخانه بزرگ بلوری راهنمایی کرد.',
          fallbackEmoji: '💎',
          interactiveQuestion: 'به نظر تو چرا کتابخانه را گنجینه می‌نامند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'بلوری', emoji: '💎', meaning: 'درخشان و شفاف مثل الماس و شیشه'),
            StoryVocabularyWord(word: 'گنجینه', emoji: '👑', meaning: 'جایی که باارزش‌ترین گنج‌ها نگهداری می‌شود'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'کشف ارزشمندترین گنجینه جهان',
          text: 'بیت‌بیت کتاب‌های پر از علم، داستان‌های شگفت‌انگیز و نقشه‌های ستارگان را به فندقی نشان داد و گفت: «الماس‌های واقعی، دانستنی‌هایی هستند که در قلب و ذهن ما می‌درخشند و هیچ‌کس نمی‌تواند آن‌ها را از ما بگیرد.» فندقی با خوشحالی کتابی جدید خواند و با کوله‌باری از دانایی به خانه برگشت تا آموخته‌هایش را با دوستانش به اشتراک بگذارد.',
          fallbackEmoji: '📖',
          interactiveQuestion: 'کدام کتاب یا داستان را بیشتر از همه دوست داری و چرا؟',
          goldenWords: [
            StoryVocabularyWord(word: 'دانایی', emoji: '🧠', meaning: 'یاد گرفتن علم و آگاهی از جهان اطراف'),
            StoryVocabularyWord(word: 'اشتراک', emoji: '🤝', meaning: 'قسمت کردن علم و شادی‌ها با دوستان'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'بزرگ‌ترین گنج در سیاره الماس چه بود؟',
          options: ['کتاب‌ها و دانایی در کتابخانه بلوری 📖', 'سنگ‌های طلا 💰', 'اسباب‌بازی‌های برقی 🤖'],
          correctIndex: 0,
          explanation: 'آفرین! بیت‌بیت به فندقی یاد داد که دانش و کتاب خواندن باارزش‌ترین گنج است.',
        ),
        StoryQuizQuestion(
          question: 'فندقی موشک فضایی‌اش را با چه وسایلی ساخت؟',
          options: ['جعبه‌های مقوایی، رنگ و تخیل قوی 🚀', 'آهن و بنزین ⛽', 'چوب درخت 🪵'],
          correctIndex: 0,
          explanation: 'دقیقا! او با خلاقیت و جعبه‌های مقوایی به آسمان‌ها سفر کرد.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۹. قطره باران مهربان و گل سرخ تشنه
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_raindrop_rose',
      title: 'قطره باران مهربان و گل سرخ تشنه',
      subtitle: 'داستان ایثار، بخشندگی و چرخه طبیعت',
      description: 'قطره باران کوچکی از ابر بالا صدای تشنگی گل سرخ را می‌شنود. او برای کمک به زمین می‌بارد و باغ را شاداب می‌کند.',
      coverEmoji: '💧',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'بخشندگی و ایثار، شادی را به زندگی دیگران هدیه می‌دهد.',
      themeColor: Color(0xFF00ACC1),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF4DD0E1)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'زندگی روی ابر پنبه‌ای و سفید',
          text: '«چک‌چک» قطره باران شفاف و بازیگوشی بود که همراه دوستانش روی یک ابر سفید و نرم در آسمان زندگی می‌کرد. آن‌ها همراه باد به شهرهای مختلف سفر می‌کردند و دشت‌ها را از بالا تماشا می‌کردند. یک روز گرم تابستان، وقتی ابر از روی باغی عبور می‌کرد، چک‌چک صدای ضعیفی از زمین شنید.',
          fallbackEmoji: '☁️',
          interactiveQuestion: 'به نظر تو ابرها چگونه در آسمان تشکیل می‌شوند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'شفاف', emoji: '💧', meaning: 'روشن و زلال که نور از آن عبور می‌کند'),
            StoryVocabularyWord(word: 'بازیگوش', emoji: '😄', meaning: 'شاد، پرانرژی و دوست‌دار بازی'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'صدای گل سرخ تشنه در باغچه',
          text: 'چک‌چک به پایین نگاه کرد و گل سرخ زیبایی را دید که برگ‌هایش از شدت گرما و تشنگی خم شده بودند. گل سرخ گفت: «ای کاش قطره بارانی می‌بارید تا دوباره شاداب شوم.» بعضی قطره‌ها می‌گفتند: «اگر بباریم، دیگر روی ابر راحت نیستیم.» اما چک‌چک گفت: «من می‌روم تا به گل سرخ زندگی بدهم!»',
          fallbackEmoji: '🌹',
          interactiveQuestion: 'چرا کمک کردن به گیاهان و موجودات زنده مهم است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'شاداب', emoji: '🌹', meaning: 'تازه، سرزنده و زیبا'),
            StoryVocabularyWord(word: 'ایثار', emoji: '💖', meaning: 'گذشتن از راحتی خود برای کمک به دیگران'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'بارش شادی و پیدایش رنگین‌کمان',
          text: 'چک‌چک با مهربانی به سمت زمین پرید و روی گلبرگ گل سرخ نشست. گل سرخ آب تازه را نوشید و با شادابی گلبرگ‌های زیبایش را باز کرد. خورشید که مهربانی چک‌چک را دید، نورش را تاباند و یک رنگین‌کمان هفت‌رنگ و باشکوه در آسمان ایجاد کرد. چک‌چک فهمید که بخشیدن و کمک به دیگران، زیباترین لحظات را می‌سازد.',
          fallbackEmoji: '🌈',
          interactiveQuestion: 'رنگین‌کمان از چه رنگ‌هایی درست شده است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'باشکوه', emoji: '🌈', meaning: 'بسیار بزرگ، باعظمت و خیره‌کننده'),
            StoryVocabularyWord(word: 'بخشندگی', emoji: '🌟', meaning: 'هدیه دادن شادی به دیگران با قلب مهربان'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چک‌چک برای کمک به گل سرخ چه کاری کرد؟',
          options: ['از ابر پایین پرید و به گل سرخ آب داد 💧', 'روی ابر خوابید 😴', 'از باغ دور شد ❌'],
          correctIndex: 0,
          explanation: 'آفرین! او با شجاعت و مهربانی بارید و گل سرخ را شاداب کرد.',
        ),
        StoryQuizQuestion(
          question: 'بعد از بارش چک‌چک و تابش خورشید چه چیزی در آسمان پدیدار شد؟',
          options: ['یک رنگین‌کمان هفت‌رنگ و باشکوه 🌈', 'برف سنگین ❄️', 'باد طوفانی 🌪️'],
          correctIndex: 0,
          explanation: 'دقیقا! خورشید نورش را تاباند و یک رنگین‌کمان زیبا در آسمان درخشید.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // ۱۰. لاک‌پشت دانا و مسابقه جنگل
    // ──────────────────────────────────────────────
    ChildrenStory(
      id: 'story_turtle_race',
      title: 'لاک‌پشت دانا و مسابقه جنگل',
      subtitle: 'قصه پشتکار، تمرکز و ناامید نشدن',
      description: 'لاک‌پشت دانا در مسابقه دویدن با حیوانات سریع شرکت می‌کند. او با تمرکز، قدم‌های پیوسته و ناامید نشدن موفق می‌شود.',
      coverEmoji: '🐢',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'پشتکار و ادامه دادن مسیر حتی با قدم‌های کوچک، رمز رسیدن به هدف است.',
      themeColor: Color(0xFF689F38),
      gradient: LinearGradient(
        colors: [Color(0xFF33691E), Color(0xFF8BC34A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'ثبت‌نام در مسابقه بزرگ جنگل سبز',
          text: 'مسابقه سالانه دویدن در جنگل سبز برگزار می‌شد. خرگوش سریع، آهو و روباه در خط شروع ایستاده بودند. وقتی «سبزک»، لاک‌پشت آرام و دانا هم ثبت‌نام کرد، بعضی حیوانات با تعجب گفتند: «سبزک! تو خیلی آرام حرکت می‌کنی، چطور می‌خواهی تا بالای تپه برسی؟» سبزک با لبخند گفت: «مهم این است که با تمام توانم تلاش کنم و هرگز در میانه راه ناامید نشوم.»',
          fallbackEmoji: '🏁',
          interactiveQuestion: 'به نظر تو آیا فقط برنده شدن در مسابقه مهم است یا تلاش کردن؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پشتکار', emoji: '🐢', meaning: 'ادامه دادن تلاش و ناامید نشدن از کارها'),
            StoryVocabularyWord(word: 'استقامت', emoji: '💪', meaning: 'توانایی مقاومت و ادامه دادن در مسیرهای طولانی'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'قدم‌های استوار و تمرکز روی مسیر',
          text: 'سوت مسابقه زده شد و دوندگان سریع مثل باد دور شدند. در میانه راه، خرگوش که مطمئن بود برنده می‌شود، زیر درخت خوابید تا استراحت کند. روباه هم حواسش به تمشک‌های جنگلی پرت شد. اما سبزک بدون اینکه حواسش پرت شود یا خسته شود، قدم‌به‌قدم با آرامش و استقامت به مسیر ادامه داد.',
          fallbackEmoji: '🐢',
          interactiveQuestion: 'چرا حواس‌پرتی باعث می‌شود از هدفمان دور شویم؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تمرکز', emoji: '🎯', meaning: 'حواس خود را روی یک هدف مهم جمع کردن'),
            StoryVocabularyWord(word: 'استوار', emoji: '🌟', meaning: 'محکم، ثابت‌قدم و امیدوار'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'عبور افتخارآمیز از خط پایان و تشویق همه',
          text: 'وقتی حیوانات متوجه شدند، سبزک با همان قدم‌های آرام اما پیوسته، به خط پایان نزدیک شده بود! همه تماشاگران برای تشویق او ایستادند و دست زدند. سبزک از خط پایان عبور کرد و نشان استقامت جنگل را گرفت. او به همه یاد داد که موفقیت به سرعت نیست؛ بلکه به پشتکار، امید و ادامه دادن است.',
          fallbackEmoji: '🏆',
          interactiveQuestion: 'چه کاری هست که با تمرین و صبر توانسته‌ای در آن موفق شوی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پیوسته', emoji: '🔄', meaning: 'بدون وقفه، مرتب و ادامه‌دار'),
            StoryVocabularyWord(word: 'افتخارآمیز', emoji: '🏆', meaning: 'کاری که باعث خوشحالی و سربلندی همه می‌شود'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا خرگوش در مسابقه از لاک‌پشت عقب افتاد؟',
          options: ['زیر درخت خوابش برد و حواسش پرت شد 😴', 'تند دوید و برنده شد 🐰', 'مسابقه را فراموش کرد ❌'],
          correctIndex: 0,
          explanation: 'آفرین! خرگوش مغرور شد و خوابید، اما لاک‌پشت بدون وقفه به مسیر ادامه داد.',
        ),
        StoryQuizQuestion(
          question: 'مهم‌ترین درس لاک‌پشت دانا در مسابقه چه بود؟',
          options: ['پشتکار و ناامید نشدن مهم‌تر از سرعت است 🐢', 'همیشه باید سریع دوید 🏃', 'نباید در مسابقه شرکت کرد ❌'],
          correctIndex: 0,
          explanation: 'دقیقا! با قدم‌های کوچک اما پیوسته و با امیدواری می‌توان به هر هدفی رسید.',
        ),
      ],
    ),

    // ──────────────────────────────────────────────
    // بستهٔ محتوایی ۹.۰ — قصه‌های تازه (۱۱ تا ۲۶)
    // این قصه‌ها نیمهٔ «نسخهٔ کامل» را پر می‌کنند: هر قصه ۳ صفحه، ۶ واژهٔ
    // طلایی و ۲ سؤال درک مطلب دارد و پیام تربیتی مشخصی دارد.
    // ──────────────────────────────────────────────
    // ۱۱. جوجه‌خرس و اولین بغل
    ChildrenStory(
      id: 'story_bear_hug',
      title: 'جوجه‌خرس و اولین بغل',
      subtitle: 'قصه مهربانی و احترام به حریم دیگران',
      description: 'جوجه‌خرس عاشق بغل کردن است، اما نمی‌داند بعضی دوستانش دوست ندارند ناگهان بغل شوند. او یاد می‌گیرد که قبل از محبت، اجازه بپرسد.',
      coverEmoji: '🐻',
      coverAsset: 'assets/stories/story_bear_hug.webp',
      category: StoryCategoryType.friendship,
      categoryLabel: 'دوستی و مهربانی',
      readingTime: '۴ دقیقه',
      moralMessage: 'مهربانی واقعی وقتی است که به خواسته و راحتی دوستمان هم فکر کنیم.',
      themeColor: Color(0xFF6D4C41),
      gradient: LinearGradient(
        colors: [Color(0xFF4E342E), Color(0xFFA1887F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'جوجه‌خرسی که دست‌وپای باز داشت',
          text: 'یک روز صبح، «جوجه‌خرس» کوچولو از خواب بیدار شد و تصمیم گرفت به همهٔ دوستانش محبت کند. اول دوستش خرگوش را دید و محکم بغلش کرد. خرگوش تعادلش به هم خورد و عینکش افتاد روی چمن. جوجه‌خرس ناراحت شد. او نمی‌دانست چرا دوستش لبخند نزد وقتی او این‌قدر مهربان بود.',
          fallbackEmoji: '🐻',
          interactiveQuestion: 'تو اگر بغل ناگهانی دریافت کنی، چه حسی داری؟',
          goldenWords: [
            StoryVocabularyWord(word: 'محبت', emoji: '💛', meaning: 'مهربانی و توجه به دیگران'),
            StoryVocabularyWord(word: 'تعادل', emoji: '⚖️', meaning: 'حالتی که بدن راست و ثابت بماند و نیفتد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'مشورت با فندقی دانا',
          text: 'جوجه‌خرس پیش «فندقی» رفت و پرسید: «چرا دوست‌هایم از بغل کردن من خوشحال نمی‌شوند؟» فندقی گفت: «بعضی‌ها با بغل خوشحال می‌شوند و بعضی‌ها نه. قبل از محبت، اجازه بپرس. یک سؤال ساده: می‌تونم بغلت کنم؟ این کار نه تو را کوچک می‌کند، نه دوستت را.»',
          fallbackEmoji: '🌰',
          interactiveQuestion: 'چه کارهای دیگری هست که قبل از انجام دادنش باید اجازه بپرسیم؟',
          goldenWords: [
            StoryVocabularyWord(word: 'اجازه', emoji: '🙋', meaning: 'پرسیدن از کسی که اجازهٔ کاری را بدهد'),
            StoryVocabularyWord(word: 'سؤال', emoji: '❓', meaning: 'پرسشی که برای فهمیدن می‌پرسیم'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'بغل‌های اجازه‌گرفته‌شده',
          text: 'روز بعد، جوجه‌خرس پیش هر دوستی رفت و اول پرسید: «بغل؟» موش کوچولو گفت «اره!» و خوشحال شد. لاک‌پشت گفت «نه، ممنون» و جوجه‌خرس برایش دست تکان داد و با او بازی کرد. فهمید که «نه» شنیدن، دوستی را خراب نمی‌کند. آن شب با دلِ شاد خوابید، چون یاد گرفته بود محبت را درست نشان بدهد.',
          fallbackEmoji: '🤗',
          interactiveQuestion: 'اگر دوستت گفت «نه»، تو چه کاری می‌توانی بکنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'حق', emoji: '✋', meaning: 'هر کسی روی بدن و وسایلش تصمیم می‌گیرد'),
            StoryVocabularyWord(word: 'شاد', emoji: '😊', meaning: 'وقتی دلمان خوب است و می‌خندیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'جوجه‌خرس چه چیزی یاد گرفت؟',
          options: ['قبل از بغل کردن اجازه بپرسد 🙋', 'دیگر با دوست‌هایش حرف نزند 🤐', 'هرکس را محکم‌تر بغل کند 💪'],
          correctIndex: 0,
          explanation: 'آفرین! پرسیدن یک سؤال ساده، مهربانی را درست می‌کند.',
        ),
        StoryQuizQuestion(
          question: 'وقتی لاک‌پشت گفت «نه»، جوجه‌خرس چه کرد؟',
          options: ['دست تکان داد و با او بازی کرد 👋', 'قهر کرد 😠', 'گریه کرد 😢'],
          correctIndex: 0,
          explanation: 'دقیقا! «نه» شنیدن دوستی را خراب نمی‌کند.',
        ),
      ],
    ),

    // ۱۲. کبک شب‌تاب
    ChildrenStory(
      id: 'story_firefly_light',
      title: 'نور کوچولوی شب',
      subtitle: 'قصهٔ باارزش بودنِ کارهای کوچک',
      description: 'کبک شب‌تاب کوچولو فکر می‌کند نورش هیچ کاری نمی‌کند، تا شبی که با همان نور کم‌قدرتش گم‌شدگان جنگل را نجات می‌دهد.',
      coverEmoji: '✨',
      coverAsset: 'assets/stories/story_firefly_light.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'هیچ کار خوبی کوچک نیست؛ حتی یک نور کم هم می‌تواند راه را نشان بدهد.',
      themeColor: Color(0xFF1A237E),
      gradient: LinearGradient(
        colors: [Color(0xFF0D1440), Color(0xFFFFD54F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'نورِ کم‌جانِ «سرابک»',
          text: 'سرابک یک کبک شب‌تاب بود که هر شب، چراغ سبزِ کوچک روی شکمش مثل یک ستاره‌ی کم‌نور روشن می‌شد. او با حسرت به ماه نگاه می‌کرد و می‌گفت: «نورِ ماه همه‌جا را روشن می‌کند، اما نورِ من به دردِ هیچ‌کاری نمی‌خورد.» آن شب، سرابک تصمیم گرفت دیگر نورش را روشن نکند و لای برگ‌ها بخوابد.',
          fallbackEmoji: '✨',
          interactiveQuestion: 'تا حالا شده فکر کنی کارت کوچک است؟ بعدش چه شد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'حسرت', emoji: '😔', meaning: 'دلخواه چیزی بودن که نداریم'),
            StoryVocabularyWord(word: 'کم‌نور', emoji: '🕯️', meaning: 'نورش زیاد نیست اما هنوز روشن است'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'صدای ضعیف زیرِ پل',
          text: 'نیمه‌های شب، صدای گریه‌ی بچه‌مورچه‌ها آمد: «کمک! راه خانه را گم کرده‌ایم!» مسیر آن‌ها از کنار جوی تاریک می‌گذشت و ماه پشت ابر سیاه پنهان شده بود. هیچ‌کس راه را نمی‌دید. لانه‌ی مورچه‌ها در آن تاریکی شبیه یک نقطه‌ی کوچک بود. بچه‌مورچه‌ها ترسیده بودند و به هم چسبیده بودند.',
          fallbackEmoji: '🐜',
          interactiveQuestion: 'تو در تاریکی، چه چیزی بهت آرامش می‌دهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'جوی', emoji: '💧', meaning: 'آبِ باریکی که از کنار جنگل رد می‌شود'),
            StoryVocabularyWord(word: 'پنهان', emoji: '🌥️', meaning: 'قایم شده و دیده نمی‌شود'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'یک ستاره‌ی سبز، سه جان',
          text: 'سرابک بال‌هایش را باز کرد و نورش را روشن کرد. نور کم بود، اما کافی بود! جلو جلو پرواز کرد و سه بچه‌مورچه را راه انداخت تا لبه‌ی جوی را نبینند و نیفتند. وقتی به تپه‌ی لانه رسیدند، مادرشان با اشکِ شوق گفت: «تو نورِ کوچکِ ما بودی، قهرمان.» آن شب سرابک فهمید که لازم نیست ماه باشد؛ همان اندازه‌ای که دارد، به دردِ کسی می‌خورد.',
          fallbackEmoji: '🌟',
          interactiveQuestion: 'با همان کاری که خوب بلدی، چطور می‌توانی به کسی کمک کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'قهرمان', emoji: '🦸', meaning: 'کسی که کار شجاعانه می‌کند'),
            StoryVocabularyWord(word: 'کافی', emoji: '👌', meaning: 'اندازه‌اش می‌رسد، بیشتر لازم نیست'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا نورِ سرابک در آن شب لازم شد؟',
          options: ['چون ماه پشت ابر بود و هیچ‌کس راه را نمی‌دید 🌥️', 'چون نورش از ماه بیشتر بود 🌕', 'چون می‌خواست بخوابد 😴'],
          correctIndex: 0,
          explanation: 'آفرین! در تاریکی، همان نور کم هم راه‌گشا شد.',
        ),
        StoryQuizQuestion(
          question: 'سرابک چه درسی گرفت؟',
          options: ['هیچ کار خوبی کوچک نیست 🌟', 'نباید شب‌ها پرواز کرد 🌙', 'باید منتظر ماه بمانیم 🐌'],
          correctIndex: 0,
          explanation: 'دقیقا! ارزش کار به اندازه‌اش نیست، به نیازی است که برطرف می‌کند.',
        ),
      ],
    ),

    // ۱۳. باغ مادربزرگ
    ChildrenStory(
      id: 'story_grandma_garden',
      title: 'باغ مادربزرگ',
      subtitle: 'قصهٔ صبر و رسیدن به نتیجه',
      description: 'فندقی یک دانه‌ی سیب می‌کارند و هر روز آن را نگاه می‌کند تا رشد کند. مادربزرگ صبر کردن را به او یاد می‌دهد و چند ماه بعد، درخت کوچولو بار می‌دهد.',
      coverEmoji: '🍏',
      coverAsset: 'assets/stories/story_grandma_garden.webp',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'ارزشمندترین چیزها با صبر، مراقبت و زمان بزرگ می‌شوند.',
      themeColor: Color(0xFF2E7D32),
      gradient: LinearGradient(
        colors: [Color(0xFF1B5E20), Color(0xFFA5D6A7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'دانه‌ای که هیچ‌چیز نشد',
          text: 'فندقی یک دانه‌ی سیب را در گلدانِ قرمزِ مادربزرگ کاشت و خاکش را خیس کرد. صبح دوید سراغ گلدان: هیچی! روز دوم هم هیچی. روز سوم، فندقی عصبانی شد و گفت: «این دانه خراب است. من بازم نمی‌کارم.» مادربزرگ خندید و گفت: «عزیزم، زیرِ خاک دارد کار می‌کند، فقط تو نمی‌بینی.»',
          fallbackEmoji: '🪴',
          interactiveQuestion: 'وقتی چیزی زود درست نمی‌شود، چه کار می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'ریشه', emoji: '🌱', meaning: 'قسمت زیرِ خاکِ گیاه که آب می‌مکد'),
            StoryVocabularyWord(word: 'خراب', emoji: '🚫', meaning: 'آن‌چه دیگر کار نمی‌کند و بی‌استفاده شده'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'نه! یک روز، یک کاری',
          text: 'مادربزرگ به فندقی یاد داد هر روز یک کار کوچک انجام دهد: صبح‌ها کمی آب، گاهی نرم کردنِ خاک، و آفتاب. فندقی روی گلدان یک برچسب گذاشت و هر روز که مراقبت کرد، یک تیک زد. هفته‌ی سوم، یک برگِ سبزِ کوچولو از خاک بیرون آمد، مثل یک انگشتِ سبز که می‌گوید: «سلام!» فندقی آن‌قدر خوشحال شد که دستش را گذاشت روی دهانش تا جیغ نزند.',
          fallbackEmoji: '🌿',
          interactiveQuestion: 'برای انجام یک کار طولانی، چه برنامه‌ای می‌توانی بریزی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'مراقبت', emoji: '🤲', meaning: 'آرام و منظم از چیزی نگه‌داری کردن'),
            StoryVocabularyWord(word: 'جوانه', emoji: '🌱', meaning: 'سرِ کوچولویی که از دانه بیرون می‌زند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'اولین سیب، کوچک اما واقعی',
          text: 'ماه‌ها گذشت. درخت کوچولو قد کشید و گل‌های صورتی داد. بعد از گل‌ها، یک سیبِ قرمز نشست روی شاخه. فندقی منتظر ماند تا بزرگ شود، بعد با کمک مادربزرگ چیدش و نصف کرد. مادر، پدر و همسایه هم یک تکه بردند. فندقی فهمید طعم چیزی که برایش صبر کرده، با چیزهایی که زود به دست می‌آید فرق دارد.',
          fallbackEmoji: '🍎',
          interactiveQuestion: 'چقدر طول کشید تا به خواسته‌ات رسیدی و ارزشش چه بود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'شاخه', emoji: '🌳', meaning: 'قسمت‌های باریک درخت که برگ دارد'),
            StoryVocabularyWord(word: 'چیدن', emoji: '🧺', meaning: 'برداشتن میوه از درخت'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا فندقی روز سوم عصبانی شد؟',
          options: ['چون هنوز چیزی از خاک بیرون نیامده بود 🪴', 'چون مادربزرگ گلدان را شکست 🏺', 'چون باران آمد 🌧️'],
          correctIndex: 0,
          explanation: 'آفرین! رشد زیرِ خاک ادامه داشت، فقط دیده نمی‌شد.',
        ),
        StoryQuizQuestion(
          question: 'مادربزرگ چه راهی به فندقی یاد داد؟',
          options: ['هر روز یک کارِ کوچک و منظم انجام دهد ✅', 'هر روز دو بار آب بریزد 💦', 'گلدان را جابه‌جا کند 🪴'],
          correctIndex: 0,
          explanation: 'دقیقا! صبر یعنی کاری را هر روز، اندازه، ادامه دادن.',
        ),
      ],
    ),

    // ۱۴. بادکنک گم‌شده
    ChildrenStory(
      id: 'story_lost_balloon',
      title: 'بادکنکِ آبیِ گم‌شده',
      subtitle: 'قصهٔ راست‌گفتن و جبران کردن',
      description: 'فندقی با بادکنک برادر کوچکترش بازی می‌کند و بادکنک پرواز می‌کند. او اول می‌خواهد چیزی نگفت، اما بعد راست می‌گوید و راه جبران پیدا می‌کند.',
      coverEmoji: '🎈',
      coverAsset: 'assets/stories/story_lost_balloon.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'راست‌گفتن زودتر دل را سبک می‌کند؛ و جبران، اعتماد را برمی‌گرداند.',
      themeColor: Color(0xFF0277BD),
      gradient: LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF4FC3F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'یه لحظه، یه باد، یه آسمون',
          text: '«نبی» برادر کوچک فندقی بود و بادکنک آبی‌اش را مثل گنج دوست داشت. یک روز فندقی گفت «من نگهش می‌دارم» و بادکنک را گرفت. بادی آمد و نخ از دستش رها شد. بادکنک رفت بالا، از کنار پرنده‌ها رد شد و بعد دیگر نقطه‌اش هم دیده نشد. فندقی یک لحظه فکر کرد: «نباشد بهتره، شاید نفهمه.»',
          fallbackEmoji: '🎈',
          interactiveQuestion: 'وقتی اشتباهی می‌کنی، اولین فکرت چه می‌شود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'رها', emoji: '🕊️', meaning: 'آزاد شده و رفته'),
            StoryVocabularyWord(word: 'پنهان', emoji: '🙈', meaning: 'قایم کردنِ چیزی که شده'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'دلِ سنگین',
          text: 'عصبانیتِ نبی نیامد، اما دلِ فندقی سنگین شد. موقع خواب، وقتی برادرش با چشم‌های خواب‌آلود گفت «کجا رفت بادکنکم؟»، فندقی نتوانست دروغ بگوید. نفس عمیق کشید و گفت: «بخاطرِ من رفت. من نگهش داشتم و رها شد. متأسفم.» بعد از گفتن، دلش سبک‌تر شد، انگار سنگی را از رویش برداشته باشد.',
          fallbackEmoji: '😔',
          interactiveQuestion: 'دروغ گفتن دل را سبک می‌کند یا سنگین؟ چرا؟',
          goldenWords: [
            StoryVocabularyWord(word: 'جبران', emoji: '🔧', meaning: 'کاری کردن تا خرابی درست شود'),
            StoryVocabularyWord(word: 'پشیمانی', emoji: '🥺', meaning: 'بدحسلی بعد از انجام دادن کارِ اشتباه'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'یه بادکنک، دو تا بادکنک',
          text: 'فندقی سکه‌های پس‌اندازش را برداشت. یک بادکنک آبی خرید و یکی هم به‌آن اضافه کرد و رویش با ماژیک نوشت: «برای نبی، از فندقی». با برادرش رفتن پارک و بادکنک‌ها را به دو بچه‌ی غمگین که بادکنک‌شان رفته بود هدیه دادند. نبی گفت: «دادنِ بادکنک به بقیه از خودِ بادکنک قشنگ‌تره.» آن روز برادری‌شان یک درجه بالاتر رفت.',
          fallbackEmoji: '🎁',
          interactiveQuestion: 'برای جبرانِ یک اشتباه، تو چه کاری انجام می‌دهی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پس‌انداز', emoji: '🪙', meaning: 'نگه‌داشتن پول برای بعد'),
            StoryVocabularyWord(word: 'هدیه', emoji: '🎁', meaning: 'چیزی که برای خوشحال کردن کسی می‌دهیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'فندقی اول چه فکری کرد؟',
          options: ['چیزی نگفت و خواست پنهان کند 🙈', 'فوراً راست گفت 🗣️', 'گریه کرد 😢'],
          correctIndex: 0,
          explanation: 'آفرین! اما دلش سنگین شد و بعد راست گفت.',
        ),
        StoryQuizQuestion(
          question: 'بهترین کارِ بعد از اشتباه چه بود؟',
          options: ['راست گفتن و جبران کردن ✅', 'سکوت کردن 🤐', 'سرِ دیگری را شلوغ کردن 👉'],
          correctIndex: 0,
          explanation: 'دقیقا! راست‌گفتن و جبران، اعتماد را برمی‌گرداند.',
        ),
      ],
    ),

    // ۱۵. اولین روز مهدکودک
    ChildrenStory(
      id: 'story_turtle_school',
      title: 'اولین روز مهدکودکِ پرتقال',
      subtitle: 'قصهٔ ترس از چیزهای نو',
      description: 'لاک‌پشت کوچولو اولین روز می‌رود مهدکودک و هیچ‌کس را نمی‌شناسد. با یک نفس عمیق و یک لبخند، روزِ ترسناک تبدیل می‌شود به روزِ دوست‌یافتن.',
      coverEmoji: '🐢',
      coverAsset: 'assets/stories/story_turtle_school.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'هر چیزِ تازه، اول سخت است؛ بعد از آن آسان می‌شود.',
      themeColor: Color(0xFF00695C),
      gradient: LinearGradient(
        colors: [Color(0xFF004D40), Color(0xFF4DB6AC)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'کیسه‌ای که دو بار بسته شد',
          text: 'پرتقال لاک‌پشت، کیسه‌اش را دو بار بست و باز کرد تا مطمئن شود مدادهاش ریخته نیست. دلش مثل یک طبل کوچک تندتند می‌زد. کنار درِ مهدکودک ایستاد و هیچ‌کس را نمی‌شناخت. بچه‌ها می‌خندیدند و بازی می‌کردند و او فقط محکم‌تر رفت داخل لاکش، تا وقتی که کسی صداش کند.',
          fallbackEmoji: '🐢',
          interactiveQuestion: 'اولین روزِ مهد یا مدرسهٔ تو چطور بود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'اضطراب', emoji: '😬', meaning: 'نگرانی و بی‌قراریِ دل'),
            StoryVocabularyWord(word: 'آشنایی', emoji: '👋', meaning: 'شناختنِ آدم‌ها و جاها'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'یک نفس، سه‌تا شمار',
          text: 'مربی «خانمِ کبوتر» کنارش نشست و گفت: «دلِ تند خیلی‌ها این‌جوری است. سه شمردن با یک نفس عمیق کمک می‌کند.» پرتقال نفس کشید: یک… دو… سه… خانم کبوتر یک صندلی کنار «جوجه‌تیغی» گذاشت. جوجه‌تیغی مدادِ قرمزش را برداشت و گفت: «می‌خوای با هم خونه بکشیم؟» پرتقال سرش را تکان داد و همین یک «اره» یخ را شکست.',
          fallbackEmoji: '🕊️',
          interactiveQuestion: 'وقتی استرس داری چه کاری حالت را خوب می‌کند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'نفس عمیق', emoji: '🌬️', meaning: 'هوای زیاد را آرام برداشتن و بیرون دادن برای آروم شدن دل'),
            StoryVocabularyWord(word: 'شروع', emoji: '🚪', meaning: 'اولین قدم در یک کار'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'لاکی که فقط برای استراحت است',
          text: 'پرتقال فهمید لاکش جای قایم‌شدن همیشگی نیست؛ جای استراحت است. تا ظهر با جوجه‌تیغی سه تا نقاشی کشیدند و با یک توله‌خرگوش بلاک خانه‌سازی کردند. وقتی مامان آمد، پرتقال گفت: «فکر می‌کردم نخواهم شد. اما خوب شد.» فردا، کیسه‌اش را بست و این‌بار بدون دل‌تپیدن رفت.',
          fallbackEmoji: '🎒',
          interactiveQuestion: 'چه کاری را یک‌بار امتحان کردی و بعد فهمیدی آسان است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تجربه', emoji: '🧪', meaning: 'انجام دادن یک کار برای فهمیدنش'),
            StoryVocabularyWord(word: 'دوست', emoji: '🤝', meaning: 'کسی که با او بازی و هم‌بازی می‌شوی'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'خانم کبوتر چه کمکی به پرتقال کرد؟',
          options: ['نفس عمیق و سه‌شمردن را یاد داد 🌬️', 'برایش نقاشی کشید 🖍️', 'کیسه‌اش را بست 🎒'],
          correctIndex: 0,
          explanation: 'آفرین! یک نفس عمیق، دلِ تند را آرام می‌کند.',
        ),
        StoryQuizQuestion(
          question: 'چطور دوست پیدا شد؟',
          options: ['با پیشنهاد «بیا با هم خونه بکشیم» 🏠', 'با گریه کردن 😢', 'با قایم شدن در لاک 🐢'],
          correctIndex: 0,
          explanation: 'دقیقا! اولین «بیا با هم» کلید دوستی است.',
        ),
      ],
    ),

    // ۱۶. هویج‌های دزدی
    ChildrenStory(
      id: 'story_carrot_share',
      title: 'هویج‌های باغِ نارنجی',
      subtitle: 'قصهٔ تقسیم کردن و سیر شدن دل',
      description: 'خرگوش باغش پر از هویج شده و می‌خواهد همه را برای خودش نگه دارد، اما دوست‌های گرسنه‌ی جنگل را هم می‌بیند.',
      coverEmoji: '🥕',
      coverAsset: 'assets/stories/story_carrot_share.webp',
      category: StoryCategoryType.friendship,
      categoryLabel: 'دوستی و مهربانی',
      readingTime: '۴ دقیقه',
      moralMessage: 'تقسیم کردن چیزی که داریم، نه کم‌ترمان می‌کند، تنها؛ بلکه بیشترمان می‌کند.',
      themeColor: Color(0xFFEF6C00),
      gradient: LinearGradient(
        colors: [Color(0xFFE65100), Color(0xFFFFB74D)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'باغی که پر شد',
          text: 'پاییز بود و باغِ «نارنجی» خرگوش پر شده بود از هویج‌های درشت. او آن‌ها را یکی‌یکی چید و توی انبار کوچکِ خانگی‌اش ریخت و در را قفل کرد: «همه‌اش مالِ منه. به هیچ‌کس نمی‌دهم.» اما بیرون از باغ، از پنجره دو تا موش کوچولو را دید که دانه‌ای برای زمستان نداشتند و به باغ نگاه می‌کردند.',
          fallbackEmoji: '🥕',
          interactiveQuestion: 'وقتی یک اسباب‌بازی تازه داری، چقدرش را با بقیه تقسیم می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'انبار', emoji: '🏠', meaning: 'جایی که غذا را برای بعد نگه می‌دارند'),
            StoryVocabularyWord(word: 'درشت', emoji: '📏', meaning: 'بزرگ و قلمی، اندازه‌ای حسابی'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'زمستان زودتر از فکر آمد',
          text: 'اولین برف، یک هفته زودتر آمد. راه جنگل سفید و بسته شد و چیزی پیدا نمی‌شد. نارنجی به سبدهای پُرِ خودش نگاه کرد: هویج زیاد داشت. اما آن دو موش کوچولو دو روز بود چیزی نخورده بودند و از سرما می‌لرزیدند. نارنجی یک سبدِ کوچک برداشت، در انبار را باز کرد و ده تا هویجِ متوسط گذاشت توش.',
          fallbackEmoji: '❄️',
          interactiveQuestion: 'تو اگر زیاد داشتی و کسی نیاز، چه می‌کردی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'نیاز', emoji: '🆘', meaning: 'چیزی که آدم باید داشته باشد تا خوب شود'),
            StoryVocabularyWord(word: 'سبد', emoji: '🧺', meaning: 'ظرفی که برای حمل چیزها استفاده می‌شود'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'سبدهای برگشتی',
          text: 'فردا صبح، جلوی در خانه‌اش یک سبدِ کوچک بود توش سه تا خشکبار و یک برگ نوشته‌شده: «ممنون، برمی‌گردانیم». آن زمستان، موش‌ها هر هفته یک کار کوچک برای نارنجی کردند؛ یکی یخِ مسیر را شکست، یکی در انبار را محکم کرد. اسفند، باغِ نارنجی دیگر تنها نبود. سبدِ هویج تمام شد، اما دوست‌ها تمام نشدند.',
          fallbackEmoji: '🧺',
          interactiveQuestion: 'وقتی کمک می‌کنی بعدش چه حسی داری؟',
          goldenWords: [
            StoryVocabularyWord(word: 'خشکبار', emoji: '🌰', meaning: 'غذاهای خشک مانند مغز و میوه‌ی خشک'),
            StoryVocabularyWord(word: 'قدردانی', emoji: '🙏', meaning: 'تشکر کردن و قدر دانستن'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا نارنجی در انبار را قفل کرده بود؟',
          options: ['می‌خواست همهٔ هویج‌ها برای خودش باشد 🔒', 'ترس داشت دزد بیاید 🦹', 'قفل بازی بود 🔑'],
          correctIndex: 0,
          explanation: 'آفرین! اما بعد فهمید تقسیم کردن بهتر است.',
        ),
        StoryQuizQuestion(
          question: 'موش‌ها چطور تشکر کردند؟',
          options: [' هر هفته با یک کارِ کوچک 🤝', 'با گرفتن هویج بیشتر 🥕', 'با رفتن از جنگل 🚪'],
          correctIndex: 0,
          explanation: 'دقیقا! قدردانی با کارهای کوچک نشان داده می‌شود.',
        ),
      ],
    ),

    // ۱۷. ماهی گرفتن ستاره
    ChildrenStory(
      id: 'story_star_fishing',
      title: 'ماهی‌گیریِ ستاره',
      subtitle: 'قصهٔ هدف‌گذاری و قدم‌به‌قدم رفتن',
      description: 'فندقی می‌خواهد به ستاره‌ی بالای تپه برسد و هر شب یک قدم کوچک برمی‌دارد تا بفهمد بزرگ‌ترین آرزوها با کارهای کوچک ممکن می‌شوند.',
      coverEmoji: '🌠',
      coverAsset: 'assets/stories/story_star_fishing.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'برای رسیدن به هدف، نقشه و قدم‌های کوچک لازم است، نه فقط آرزو.',
      themeColor: Color(0xFF283593),
      gradient: LinearGradient(
        colors: [Color(0xFF1A237E), Color(0xFF9FA8DA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'ستاره‌ای که افتاده بود تو برکه',
          text: 'شب بود و فندقی کنار برکه نشست. تصویرِ یک ستاره روی آب می‌درخشید. خواست بگیردش؛ دستش را کرد تو آب و ستاره شکست به ده تکه و رفت. فندقی خیس و خسته نشست و گفت: «کاش می‌شد ستاره را داشت.» پیرمردِ ماهیگیر از کنار کوه صدایش کرد: «آبرو! تو را گرفتم که بیایم بالا؟ نه! باید بفهمی کجاست و خودت را برسانی.»',
          fallbackEmoji: '🌠',
          interactiveQuestion: 'آرزوی بزرگی داری؟ چه قدم‌هایی دارد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'برکه', emoji: '💧', meaning: 'آبِ کم‌عمق و آرام'),
            StoryVocabularyWord(word: 'انکسار', emoji: '🔦', meaning: 'شکستنِ نور روی آب'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'سه تا قدم، یک هدف',
          text: 'فندقی یک کاغذ برداشت و نوشت: «می‌خواهم به بالای تپه برسم تا ستاره‌ها را از نزدیک ببینم.» قدم اول: پیدا کردنِ مسیر؛ قدم دوم: درست کردنِ یه طنابِ کوچک از مو؛ قدم سوم: بالا رفتن. هر شب فقط یک قدم برداشت. بعضی شب‌ها خسته بود یا ترسیده بود، اما همان یک قدم را انجام داد و کنارش تیک زد.',
          fallbackEmoji: '🗺️',
          interactiveQuestion: 'وقتی خسته‌ای، چه کار می‌کنی که کارت را نصفه نگذاری؟',
          goldenWords: [
            StoryVocabularyWord(word: 'مسیر', emoji: '🛣️', meaning: 'راهی که باید بروی تا برسی'),
            StoryVocabularyWord(word: 'قدم', emoji: '👣', meaning: 'یک کارِ کوچک از کارهای بزرگ'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'ستاره‌ها از بالای تپه',
          text: 'بعد از ده شب، فندقی به بالای تپه رسید. آنجا دست‌هاش را باز کرد؛ آسمان پر بود از ستاره‌های بزرگ و نزدیک. فهمید ستاره که روی آب نبود؛ اما او به جای آن، آسمان را گرفته بود. با خودش گفت: «دفعهٔ بعد، هم ستاره‌ی روی آب را نگاه می‌کنم، هم یه هدفِ تازه می‌گذارم.» و خوابش برد در گرمِ موفقیت.',
          fallbackEmoji: '⛰️',
          interactiveQuestion: 'وقتی به هدفت رسیدی، هدفِ بعدی‌ات چیست؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تپه', emoji: '⛰️', meaning: 'بلندی کوچک‌تر از کوه'),
            StoryVocabularyWord(word: 'موفقیت', emoji: '🏅', meaning: 'رسیدن به کاری که می‌خواستیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا فندقی نتوانست ستاره را از آب بگیرد؟',
          options: ['چون آن تصویرِ ستاره بود، نه خودِ ستاره 🌠', 'چون ستاره سنگین بود 🪨', 'چون آب سرد بود 🧊'],
          correctIndex: 0,
          explanation: 'آفرین! تصویر روی آب، خودِ چیز نیست.',
        ),
        StoryQuizQuestion(
          question: 'فندقی چطور به هدفش رسید؟',
          options: ['هر شب یک قدم کوچک برداشت 👣', 'یک‌شب همه را انجام داد 🌙', 'فقط آرزو کرد 🙏'],
          correctIndex: 0,
          explanation: 'دقیقا! هدف بزرگ با قدم‌های کوچک ممکن می‌شود.',
        ),
      ],
    ),

    // ۱۸. بادبادک روی درخت
    ChildrenStory(
      id: 'story_kite_tree',
      title: 'بادبادکِ روی درخت',
      subtitle: 'قصهٔ فکر کردن و کمک خواستن',
      description: 'بادبادک فندقی روی شاخهٔ بلند گیر می‌کند. او تنها نمی‌خواهد جانش را به خطر بیندازد و یاد می‌گیرد با همفکری، راهِ امن پیدا کند.',
      coverEmoji: '🪁',
      coverAsset: 'assets/stories/story_kite_tree.webp',
      category: StoryCategoryType.adventure,
      categoryLabel: 'ماجراجویی و شجاعت',
      readingTime: '۴ دقیقه',
      moralMessage: 'برای کارهای خطرناک، تنهایی اقدام نکن؛ از بزرگ‌ترها کمک بخواه و اول فکر کن.',
      themeColor: Color(0xFF00838F),
      gradient: LinearGradient(
        colors: [Color(0xFF006064), Color(0xFF80DEEA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'باد، بادبادک، و یک شاخه',
          text: 'یک روز بادی، فندقی بادبادکِ کاغذی‌اش را برداشت و دوید وسط دشت. باد آن‌قدر قوی بود که بادبادک رفت بالا و بالاتر، تا اینکه روی شاخهٔ بلندِ چنار گیر کرد. فندقی پرید، دستش نرسید. خواست مثل سنجاب از تنه بالا برود، اما یادش آمد که بارها فندقیِ بزرگ‌تر به او گفته بود: «جایی که پایت محکم نیست، نرو.»',
          fallbackEmoji: '🪁',
          interactiveQuestion: 'وقتی چیزی دست‌نیافتنی می‌شود، چه کار می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'بادبادک', emoji: '🪁', meaning: 'اسباب‌بازی کاغذی که با باد پرواز می‌کند'),
            StoryVocabularyWord(word: 'محکم', emoji: '💪', meaning: 'ثابت و استوار، که تکان نمی‌خورد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'سه تا پیشنهاد روی چمن',
          text: 'فندقی سه پیشنهاد را روی چمن نوشت. اول: بالا رفتن از درخت. دوم: تکان دادنِ تنه. سوم: صدا کردنِ دارکوب. دو اول خطر داشت؛ بادبادک پاره می‌شد یا شاخه می‌شکست. اما دارکوب نوکِ بلند و دقیق داشت و می‌توانست نخ را آزاد کند. فندقی فهمید هر ماموریتی، ابزار و یارِ خودش را می‌خواهد.',
          fallbackEmoji: '🐦',
          interactiveQuestion: 'تو چه کاری را با کمکِ یک دوستِ ماهر بهتر انجام می‌دهی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پیشنهاد', emoji: '💡', meaning: 'ایده‌ای برای درست کردن یک کار'),
            StoryVocabularyWord(word: 'ابزار', emoji: '🛠️', meaning: 'چیزی که با آن کاری را انجام می‌دهیم'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'نوکِ دارکوب، نخِ فندقی',
          text: 'دارکوب آمد و با نوکش گرهٔ نخ را شل کرد. بادبادک آرام پایین آمد. پاره نشده بود، فقط کمی خاکی شد. فندقی تشکر کرد و گفت: «فکر می‌کردم تنهایی می‌تونم، اما فهمیدم کمک خواستن هم یک مهارته.» آن شب، بادبادک را روی میز گذاشت و برای اولین بار، به‌جای پرواز، یک قصه برایش تعریف کرد.',
          fallbackEmoji: '🤝',
          interactiveQuestion: 'کمک خواستن را مهارت می‌داني یا سختی؟ چرا؟',
          goldenWords: [
            StoryVocabularyWord(word: 'مهارت', emoji: '🎓', meaning: 'کاری که با تمرین خوب بلد هستیم'),
            StoryVocabularyWord(word: 'تشکر', emoji: '🙏', meaning: 'حرفِ قدردانی وقتی کسی کمکمان می‌کند'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا فندقی از درخت بالا نرفت؟',
          options: ['چون جای امنی نبود و می‌توانست بیفتد ⚠️', 'چون درخت کوتah بود 🌳', 'چون خسته بود 😴'],
          correctIndex: 0,
          explanation: 'آفرین! وقتی پایمان محکم نیست، کمک خواستن بهتر از خطر کردن است.',
        ),
        StoryQuizQuestion(
          question: 'چه کسی بادبادک را نجات داد؟',
          options: ['دارکوب با نوکِ دقیقش 🐦', 'خرگوش با پریدن 🐰', 'باد با شدت بیشتر 💨'],
          correctIndex: 0,
          explanation: 'دقیقا! هر کاری یار و ابزارِ خودش را می‌خواهد.',
        ),
      ],
    ),

    // ۱۹. گوسفندهای شمارشی
    ChildrenStory(
      id: 'story_sheep_count',
      title: 'گوسفندهای خواب‌آلود',
      subtitle: 'قصهٔ شمارش و آرام شدن پیش از خواب',
      description: 'برای خوابش بردن، فندقی باید گوسفندها را از نرده رد کند و بشمارد؛ اما یکی از گوسفندها شیطنت می‌کند و شمارش خراب می‌شود.',
      coverEmoji: '🐑',
      coverAsset: 'assets/stories/story_sheep_count.webp',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'شمارش و کارهای آرام قبل از خواب، به بدن و ذهن کمک می‌کند خواب بروند.',
      themeColor: Color(0xFF5C6BC0),
      gradient: LinearGradient(
        colors: [Color(0xFF283593), Color(0xFF9FA8DA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'شب و نردهٔ چوبی',
          text: 'شب شده بود و فندقی خوابش نمی‌برد. پیرمردِ گله گفت: «گوسفندها را از نرده رد کن و بشمار. هر عدد که آرام‌تر بگویی، چشم‌های تو سنگین‌تر می‌شود.» فندقی روی تپه نشست. یک گوسف، دو گوسف، سه گوسف… پشم‌های سفید مثل ابرهای کوچولو یکی‌یکی پر می‌کشیدند بالا.',
          fallbackEmoji: '🐑',
          interactiveQuestion: 'قبل از خواب چه کاری به تو آرامش می‌دهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'گله', emoji: '🐑', meaning: 'گروهی از حیوانات که با هم زندگی می‌کنند'),
            StoryVocabularyWord(word: 'شمارش', emoji: '🔢', meaning: 'با ترتیب عدد گفتن و شمردن'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'گوسفولای شیطون',
          text: 'تا عدد هفت همه‌چیز درست بود که یک برهٔ کوچولو، به‌جای پریدن از نرده، رفت دورِ درخت و پنهان شد. فندقی گفت: «هشت… نُه…» اما بعد شک کرد: «صبر کن! یکی نبود که!» شمارش خراب شد و چشم‌هایش دیگر خواب‌آلود نبود. خندید و رفت سراغ بره. آن‌قدر بامزه بود که نتوانست ناراحتش باشد.',
          fallbackEmoji: '🌳',
          interactiveQuestion: 'وقتی وسطِ کاری چیزی عوض می‌شود، چه کار می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'بره', emoji: '🐑', meaning: 'بچهٔ گوسفند'),
            StoryVocabularyWord(word: 'دوباره', emoji: '🔁', meaning: 'از نو شروع کردن'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'بیست تا، با صدای آروم',
          text: 'فندقی و پیرمرد، بره را با یک تکه علوفه از پشت درخت بیرون آوردند. بعد از اول شمردند؛ آروم‌آروم، تا بیست. وقتی به «بیست» رسید، صدای فندقی کش آمد و خمیازه‌ای بلند کشید. سرش روی زانوهای پیرمرد گذاشت و خوابید. خوابِ خوب، پاداشِ شمارشِ آهسته بود.',
          fallbackEmoji: '😴',
          interactiveQuestion: 'صدای آرام چه فرقی با صدای بلند دارد؟ کی بهتر است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'علوفه', emoji: '🌾', meaning: 'گیاهی که حیوانات می‌خورند'),
            StoryVocabularyWord(word: 'خمیازه', emoji: '🥱', meaning: 'دهان باز کردن وقتی خواب‌آلودیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا شمارش خراب شد؟',
          options: ['یک بره رفت دور درخت پنهان شد 🌳', 'باد شماره‌ها را برد 💨', 'فندقی عدد هشت را بلد نبود 🔢'],
          correctIndex: 0,
          explanation: 'آفرین! یکی از گوسفندها جا ماند و شمارش به هم ریخت.',
        ),
        StoryQuizQuestion(
          question: 'فندقی چطور خوابش برد؟',
          options: ['با شمردنِ آرامِ یک تا بیست 🔢', 'با دویدن روی تپه 🏃', 'با خوردن شام 🍚'],
          correctIndex: 0,
          explanation: 'دقیقا! صدای آرام و شمارش، ذهن را برای خواب آماده می‌کند.',
        ),
      ],
    ),

    // ۲۰. نون و سکه
    ChildrenStory(
      id: 'story_bread_market',
      title: 'سه سکه و یک نون',
      subtitle: 'قصهٔ پس‌انداز و قدرِ نعمت',
      description: 'فندقی با سه سکه‌اش به بازار می‌رود و باید انتخاب کند: یک بار خریدِ زیاد یا دو روز نونِ تازه. یاد می‌گیرد که اندازه بخرد.',
      coverEmoji: '🥖',
      coverAsset: 'assets/stories/story_bread_market.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'اندازه خریدن و پس‌انداز کردن، هم از اسراف جلوگیری می‌کند، هم دل را آرام.',
      themeColor: Color(0xFF8D6E63),
      gradient: LinearGradient(
        colors: [Color(0xFF4E342E), Color(0xFFD7CCC8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'سه سکه تو جیب',
          text: 'فندقی سه سکه‌ی درخشانی که از مأموریت‌های روزانه جمع کرده بود را در کیسه‌ی کوچولو گذاشت و رفت نونواییِ جنگل. بوی نونِ گرم تا درِ مغازه آمده بود. نونوا گفت: «یک نون دو سکه است. با سه سکه‌ات می‌توانی یک نونِ بزرگ و یک مربا هم بخری، یا دو تا نونِ کوچک برای امروز و فردا.»',
          fallbackEmoji: '🥖',
          interactiveQuestion: 'وقتی پول زیادی نداری، چطور انتخاب می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'نونوا', emoji: '👨‍🍳', meaning: 'کسی که نون می‌پزد'),
            StoryVocabularyWord(word: 'انتخاب', emoji: '🤔', meaning: 'درست کردن یک چیز بین چند چیز'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'چیزی که فقط امروز قشنگ است',
          text: 'فندقی اول دلش مربا می‌خواست. اما دید یک بچه‌مورچه جلوی نونوایی نشسته و هیچ چیزی ندارد. با خودش فکر کرد: «اگه مربا بخرم، فقط من خوشحال می‌شم؛ اگه یک نون اضافه بگیرم، دو تا خوشحال می‌شن.» سه سکه‌اش را داد و دو نونِ کوچک و یک لیوان آب‌انگور گرفت.',
          fallbackEmoji: '🐜',
          interactiveQuestion: 'تقسیم کردن، از چه چیزهایی کمتر می‌کند و چه چیزهایی بیشتر؟',
          goldenWords: [
            StoryVocabularyWord(word: 'سکه', emoji: '🪙', meaning: 'پولِ فلزیِ گرد'),
            StoryVocabularyWord(word: 'مهربانی', emoji: '💗', meaning: 'کارِ خوب برای خوشحالی دیگران'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'نونِ دوم، خوشمزه‌تر',
          text: 'فندقی یک نون را همان روز با مادر خورد و دیگری را فردا. نونِ دوم کمی سفت شده بود، اما وقتی آن را در چایِ گرم زد، نرم و عالی شد. در راه خانه با خودش گفت: «پس‌انداز یعنی همین: چیزی را برای بعد نگه داری.» آن شب، کیسه‌ی خالی‌اش را شست تا دفعه‌ی بعد با افتخار پرش کند.',
          fallbackEmoji: '🍵',
          interactiveQuestion: 'چرا گاهی خوب است چیزی را برای فردا نگه داریم؟',
          goldenWords: [
            StoryVocabularyWord(word: 'پس‌انداز', emoji: '🏦', meaning: 'نگه‌داشتن اندازه‌ای از پول یا چیزها برای بعد'),
            StoryVocabularyWord(word: 'اسراف', emoji: '🚱', meaning: 'بیش از نیاز مصرف کردن'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'فندقی با سه سکه چه خرید؟',
          options: ['دو نونِ کوچک و یک لیوان آب‌انگور 🥖', 'یک نونِ بزرگ و مربا 🍯', 'هیچ چیزی 🚫'],
          correctIndex: 0,
          explanation: 'آفرین! او اندازه خرید تا برای فردا هم بماند.',
        ),
        StoryQuizQuestion(
          question: 'چرا نونِ دوم خوشمزه شد؟',
          options: ['چون در چایِ گرم زده شد 🍵', 'چون مربا داشت 🍯', 'چون تازه‌تر بود 🥖'],
          correctIndex: 0,
          explanation: 'دقیقا! صبر و اندازه‌نگه‌داشتن، خوشی را طولانی می‌کند.',
        ),
      ],
    ),

    // ۲۱. چراغ‌های خیابان
    ChildrenStory(
      id: 'story_crossing_duck',
      title: 'خط‌کشی و سه چراغ',
      subtitle: 'قصهٔ ایمنی در خیابان',
      description: 'اردک کوچولو می‌خواهد از خیابان رد شود و می‌آموزد که قبل از رد شدن، به چراغ و خط‌کشی نگاه کند و دست بزرگ‌ترها را بگیر.',
      coverEmoji: '🚦',
      coverAsset: 'assets/stories/story_crossing_duck.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'از خط‌عبور و با چراغ سبز رد شو؛ همیشه دست یک بزرگ‌تر را بگیر.',
      themeColor: Color(0xFFEF5350),
      gradient: LinearGradient(
        colors: [Color(0xFFB71C1C), Color(0xFFFFCDD2)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'پلی که نبود',
          text: 'مدرسه‌ی جنگل از خیابان آن طرف بود. اردک کوچولو عجله داشت چون قرار بود نوبتش در نمایش شود. خواست همان‌جا از وسط خیابان رد شود که «لاک‌پشت مربی» آرام گفت: «صبر کن عزیزم. اینجا پل نیست، اما جایِ امن دارد: خط‌کشی‌های سفید.» اردک نفس عمیق کشید و ایستاد.',
          fallbackEmoji: '🚸',
          interactiveQuestion: 'قبل از رد شدن از خیابان چه کاری باید انجام دهیم؟',
          goldenWords: [
            StoryVocabularyWord(word: 'خط‌کشی', emoji: '🛣️', meaning: 'خط‌های سفیدی که جای رد شدنِ عابر است'),
            StoryVocabularyWord(word: 'عجله', emoji: '⏱️', meaning: 'می‌خواهیم کار زود انجام شود'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'قرمز یعنی بایست',
          text: 'سه چراغ بالای خیابان روشن بود. اولی قرمز؛ لاک‌پشت گفت: «قرمز یعنی بایست، حتی اگر هیچ ماشینی نبینی.» چراغ زرد شد: «آماده شو.» و چراغ سبز که روشن شد، اردک دست مربی را گرفت، اول به چپ نگاه کرد، بعد به راست، و بعد آرام از روی خط‌ها رد شد. ماشین‌ها جلوی او ایستاده بودند، چون او قانون را رعایت کرده بود.',
          fallbackEmoji: '🚦',
          interactiveQuestion: 'وقتی چراغ قرمز است و خیابان خالی، چه کار می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'قرمز', emoji: '🔴', meaning: 'رنگِ بایست در چراغ راهنمایی'),
            StoryVocabularyWord(word: 'قانون', emoji: '📋', meaning: 'کارهایی که همه باید رعایت کنند تا امن بمانیم'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'نمایش با یک دقیقه تأخیر',
          text: 'وقتی رسیدند، نمایش شروع شده بود و دو تا صندلی خالی مانده بود. اردک کمی ناراحت شد. اما لاک‌پشت گفت: «تو امروز جانِ خودت را نگه داشتی؛ این از هر نمایشی مهم‌تر است.» فردا، اردک به همه‌ی بچه‌ها یاد داد که با چراغ سبز رد شوند و دست هم را بگیرند. او دیگر عجله نکرد.',
          fallbackEmoji: '🦆',
          interactiveQuestion: 'به نظر تو چرا امن بودن از زود رسیدن مهم‌تر است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تأخیر', emoji: '⌛', meaning: 'دیرتر از وقتِ لازم رسیدن'),
            StoryVocabularyWord(word: 'مراقبت', emoji: '🧡', meaning: 'دقت کردن تا چیزی خراب نشود'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'وقتی چراغ قرمز است چه کار می‌کنیم؟',
          options: ['می‌ایستیم، حتی اگر خیابان خالی باشد 🛑', 'زود رد می‌شویم 🏃', 'راه می‌رویم با عجله 🚶'],
          correctIndex: 0,
          explanation: 'آفرین! قرمز یعنی بایست.',
        ),
        StoryQuizQuestion(
          question: 'مربی لاک‌پشت چه چیزی را مهم‌تر دانست؟',
          options: ['نگه داشتن جانِ اردک 🧡', 'رسیدن به نمایش 🎭', 'برنده شدن در بازی 🏆'],
          correctIndex: 0,
          explanation: 'دقیقا! هیچ کاری مهم‌تر از امن بودن نیست.',
        ),
      ],
    ),

    // ۲۲. ماهِ خواب‌آلود
    ChildrenStory(
      id: 'story_sleepy_moon',
      title: 'ماه و کارهای قبل از خواب',
      subtitle: 'قصهٔ برنامهٔ خواب و بهداشت',
      description: 'ماه امشب نمی‌تواند بخوابد چون بچه‌ها هنوز کارهای کوچکِ قبل از خواب را انجام نداده‌اند. فندقی با او قرارداد می‌بندد: مسواک، لباسِ خواب و یک قصه کوتاه.',
      coverEmoji: '🌙',
      coverAsset: 'assets/stories/story_sleepy_moon.webp',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'هر شب همین چهار کارِ کوچک، خواب را آسان و صبح را شاد می‌کند.',
      themeColor: Color(0xFF3949AB),
      gradient: LinearGradient(
        colors: [Color(0xFF1A237E), Color(0xFF7986CB)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: true,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'ماه چشمهایش باز ماند',
          text: 'ساعت نه شد و ماه بالای آسمان ایستاد، اما چشمانش باز بود. ماه با خودش گفت: «تا وقتی بچه‌های جنگل خواب نروند، من نمی‌تونم خاموش شم.» پایین را نگاه کرد: فندقی هنوز توی حیاط بود، با موهای بهم‌ریخته و دست‌های گلی، در حالی که خرگوش داشت با ماشینِ اسباب‌بازی‌اش بازی می‌کرد.',
          fallbackEmoji: '🌙',
          interactiveQuestion: 'شب‌ها قبل از خواب چه کارهایی انجام می‌دهی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'خاموش', emoji: '🌑', meaning: 'بی‌نور و تاریک شدن'),
            StoryVocabularyWord(word: 'بهم‌ریخته', emoji: '💇', meaning: 'نامرتب، مثل موهای بعد از بازی'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'چهار تا کارِ کوچک',
          text: 'فندقی یک کاغذ برداشت و چهار کار را نوشت: دست‌وشو، مسواک، لباسِ خواب، و یک قصه‌ی کوتاه. هر کدام را که انجام می‌داد، یک تیک قرمز می‌زد. دست‌وشو که کرد، گلی‌ها از کفِ دستش رفت. مسواک که زد، حباب‌های سفید دهانش مثل برف شد. لباسِ خوابِ آبی‌اش را پوشید و رفت پیش مادر: «یه قصه، فقط یه قصه!»',
          fallbackEmoji: '🛁',
          interactiveQuestion: 'کدام یک از این کارها برای تو سخت‌تر است؟',
          goldenWords: [
            StoryVocabularyWord(word: 'مسواک', emoji: '🪥', meaning: 'ابزاری برای تمیز کردنِ دندان‌ها'),
            StoryVocabularyWord(word: 'قرار', emoji: '🤝', meaning: 'چیزی که قول می‌دهیم انجام دهیم'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'ماه نفس عمیق کشید',
          text: 'وقتی تیکِ چهارم هم خورد، فندقی چراغ خواب ستاره‌ای‌اش را روشن کرد و چشم‌هایش بسته شد. ماه بالای پنجره لبخند زد، نفس عمیق کشید و مثل یک لامپِ کم‌نور، آرام خاموش شد. صبح، آفتاب به جای ماه آمد و به فندقی گفت: «دیشب تو خوابت برد، پس من هم راحت استراحت کردم.»',
          fallbackEmoji: '⭐',
          interactiveQuestion: 'چرا خواب رفتنِ بچه‌ها به ماه هم آرامش می‌دهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'چراغ خواب', emoji: '💡', meaning: 'نورِ کم و گرم برای خوابیدن'),
            StoryVocabularyWord(word: 'استراحت', emoji: '😌', meaning: 'آرام بودن و انرژی گرفتن دوباره'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'کدام کار جزو چهار کارِ قبل از خواب نبود؟',
          options: ['بازی با ماشین اسباب‌بازی 🚗', 'مسواک زدن 🪥', 'لباس خواب پوشیدن 👕'],
          correctIndex: 0,
          explanation: 'آفرین! بازی را باید کنار گذاشت تا چشم‌ها خواب‌آلود شوند.',
        ),
        StoryQuizQuestion(
          question: 'ماه کی توانست بخوابد؟',
          options: ['وقتی فندقی چشم‌هایش بسته شد 😴', 'وقتی آفتاب آمد ☀️', 'هرگز 🌙'],
          correctIndex: 0,
          explanation: 'دقیقا! با خوابِ بچه‌ها، ماه هم آرام گرفت.',
        ),
      ],
    ),

    // ۲۳. اولین ویزیت دکتر
    ChildrenStory(
      id: 'story_doctor_visit',
      title: 'دکترِ مهربان جنگل',
      subtitle: 'قصهٔ ترس از دکتر و تزریق',
      description: 'فندقی سرما خورده و باید پیش دکتر برود. او می‌ترسد، اما می‌فهمد که دکتر دشمن نیست؛ و یک نفس عمیق، سوزن را کوچک می‌کند.',
      coverEmoji: '🩺',
      coverAsset: 'assets/stories/story_doctor_visit.webp',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۴ دقیقه',
      moralMessage: 'رفتن پیش دکتر یعنی مواظب خود بودن؛ ترس را با یک نفس عمیق و حرف زدن کم کن.',
      themeColor: Color(0xFF00897B),
      gradient: LinearGradient(
        colors: [Color(0xFF00695C), Color(0xFF80CBC4)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'گلوی دردناک و یک قرار',
          text: 'فندقی دو روز بود گلوی‌اش درد می‌کرد و موقع سرفه، مثل بچه‌گربه صدا درمی‌آورد. مامان گفت: «امشب باید بریم پیش دکتر.» فندقی بالش را گرفت جلوی صورتش و گفت: «نمی‌رم. دکتر آمپول می‌زنه.» قلبش تندتند می‌زد و دلش پر از پروانه شده بود.',
          fallbackEmoji: '🤒',
          interactiveQuestion: 'وقتی می‌ترسی، بدنت چه پیامی به تو می‌دهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'ویزیت', emoji: '🩺', meaning: 'رفتن پیش دکتر برای معاینه شدن'),
            StoryVocabularyWord(word: 'تزریق', emoji: '💉', meaning: 'دارو زدن با سرنگ، خیلی سریع'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'دکتری که توضیح داد',
          text: 'توی مطب، دکتر جغدِ عینکی با لبخند گفت: «اول معاینه می‌کنم، هیچ کاری سخت نیست. دهنت رو باز کن و بگو آآآ.» بعد گفت: «گلوت قرمز شده. یک شربت داریم و اگر شربت کافی نبود، یک آمپولِ کوچک. امشب فقط شربت.» فندقی پرسید: «سوزن داره؟» دکتر گفت: «مثل یک نیشِ پشه، یک لحظه. تو می‌تونی حواست رو پرت کنی: نفس عمیق، یا عدد شمردن.»',
          fallbackEmoji: '🦉',
          interactiveQuestion: 'چرا خوب است دکتر کارش را برایمان توضیح بدهد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'معاینه', emoji: '🔍', meaning: 'نگاه کردن و بررسی کردنِ بدن'),
            StoryVocabularyWord(word: 'شربت', emoji: '🥄', meaning: 'داروی شیرین و مایع'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'یه نیش، یه برچسب',
          text: 'فردا، وقتی نوبت آمپول شد، فندقی چشم‌هایش را بست و تا سه نفس عمیق کشید: یک… دو… سه… یک ضربه‌ی کوچک، مثل نیش پشه، و تمام. دکتر یک برچسبِ ستاره‌ای روی بازوش چسباند و گفت: «تو شجاع بودی.» فندقی در راه خانه با تعجب گفت: «مامان؟ فکر می‌کردم خیلی سخت‌تره.» و فردایش با شربتِ خوشمزه‌اش، سرفه‌ها هم رفتند.',
          fallbackEmoji: '⭐',
          interactiveQuestion: 'تو برای گذردن یک کارِ سخت چه حيله‌ای داری؟',
          goldenWords: [
            StoryVocabularyWord(word: 'شجاع', emoji: '🦁', meaning: 'با ترس، کار درست را انجام دادن'),
            StoryVocabularyWord(word: 'برچسب', emoji: '🏷️', meaning: 'کاغذِ کوچولویی که می‌چسبانیم'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'چرا فندقی نمی‌خواست برود پیش دکتر؟',
          options: ['چون از سوزن می‌ترسید 💉', 'چون دکتر بد بود 😠', 'چون بازی داشت 🧸'],
          correctIndex: 0,
          explanation: 'آفرین! ترس او طبیعی بود، اما با توضیح و نفس عمیق کم شد.',
        ),
        StoryQuizQuestion(
          question: 'دکتر جغد چه راهی برای ترس به او داد؟',
          options: ['نفس عمیق و حواس‌پرتی آرام 🌬️', 'گریه کردن 😢', 'دویدن 🏃'],
          correctIndex: 0,
          explanation: 'دقیقا! کارِ سخت با یک نفس عمیق کوچک‌تر می‌شود.',
        ),
      ],
    ),

    // ۲۴. چترِ مشترک
    ChildrenStory(
      id: 'story_sharing_umbrella',
      title: 'چترِ دو نفره',
      subtitle: 'قصهٔ همدلی و خیسی در باران',
      description: 'باران بی‌موقع می‌بارد و فندقی یک چتر بیشتر ندارد. او باید انتخاب کند: خود خشک بماند یا یکی از دوست‌هایش را هم زیر چتر بگیرد.',
      coverEmoji: '☔',
      coverAsset: 'assets/stories/story_sharing_umbrella.webp',
      category: StoryCategoryType.friendship,
      categoryLabel: 'دوستی و مهربانی',
      readingTime: '۴ دقیقه',
      moralMessage: 'همدلی یعنی خودت را جای دوستت بگذاری؛ نصف چتر، دوستی را دو برابر می‌کند.',
      themeColor: Color(0xFF0288D1),
      gradient: LinearGradient(
        colors: [Color(0xFF01579B), Color(0xFF4FC3F7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'آسمان یکدفعه گریه کرد',
          text: 'فندقی از مدرسه برمی‌گشت که ابرها سیاه شدند و باران تند شروع شد. خوشحال شد چون چترِ زردِ کوچکش را همراه داشت. چند قدم آن‌طرف‌تر، «جوجه‌تیغی» زیر برگِ بزرگ یک درخت ایستاده بود و تیغ‌هایش خیس و سنگین شده بود. برگ نمی‌توانست جوجه‌تیغی خشک نگه دارد. فندقی چتر را نگاه کرد، بعد جوجه‌تیغی را.',
          fallbackEmoji: '🌧️',
          interactiveQuestion: 'وقتی دوستت مشکلی دارد، اول چه کاری می‌کنی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'چتر', emoji: '☂️', meaning: 'ابزاری که جلوی باران را می‌گیرد'),
            StoryVocabularyWord(word: 'همدلی', emoji: '💗', meaning: 'خود را جای کسی دیگر گذاشتن'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'چترِ گرد، دو تا سر',
          text: 'فندقی دوید و گفت: «بیا زیر چترم.» چتر کوچک بود و سَرِ تیغ‌دارِ جوجه‌تیغی، پارچهٔ چتر را کمی فرورفته کرد. هر دو خندیدند. جوجه‌تیغی گفت: «بخاطرِ تیغ‌هام شونه‌ات خیس شد.» فندقی گفت: «عیبی نداره، من خشک‌شدن رو بلدم، تو اما نه!» آن‌ها آهسته‌آهسته رفتند، و باران روی چتر آهنگ می‌زد.',
          fallbackEmoji: '☂️',
          interactiveQuestion: 'اگر دوستت ناخواسته زحمتی ایجاد کرد، چه می‌گویی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'عیبی نداره', emoji: '🙌', meaning: 'ناراحت نشو، مشکلی نیست'),
            StoryVocabularyWord(word: 'آهسته', emoji: '🐢', meaning: 'آرام و بی‌عجله'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'یه چتر، دو تا خانه',
          text: 'جلوی خانه جوجه‌تیغی، او گفت: «فردا من هم با دوچرخه‌ام می‌ام پیش تو تا توی باران خیس نشی.» فندقی خشک و خوشحال رفت تو خانه و به مامان گفت: «امشب شونه‌ام خیس شد، اما دلم خشک بود.» مامان خندید و حوله‌ی گرم آورد. آن شب، صدای باران روی پشت‌بام، قشنگ‌ترین صدای دنیا بود.',
          fallbackEmoji: '🏠',
          interactiveQuestion: 'چرا گاهی کمک کردن، برای خودمان هم خوشحالی می‌آورد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'حوله', emoji: '🛁', meaning: 'پارچه‌ی بزرگ و نرم برای خشک کردن'),
            StoryVocabularyWord(word: 'قدردانی', emoji: '🙏', meaning: 'تشکر کردن با حرف یا کار'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'فندقی با چترِ کوچکش چه کرد؟',
          options: ['جوجه‌تیغی را هم زیر چتر گرفت ☂️', 'خودش تند تند رفت 🏃', 'چتر را داد و خیس شد 🌧️'],
          correctIndex: 0,
          explanation: 'آفرین! او خودش را جای دوستش گذاشت.',
        ),
        StoryQuizQuestion(
          question: 'جوجه‌تیغی چه جبرانی کرد؟',
          options: ['فردا با دوچرخه‌اش آمد تا فندقی خیس نشود 🚲', 'چتر نو خرید ☂️', 'ناراحت شد و رفت 😠'],
          correctIndex: 0,
          explanation: 'دقیقا! مهربانی، معمولاً برمی‌گردد.',
        ),
      ],
    ),

    // ۲۵. خرگوش و ماه کامل
    ChildrenStory(
      id: 'story_moon_rabbit',
      title: 'خرگوش و ماه کامل',
      subtitle: 'قصهٔ همدلی و کمک خواستن در شب',
      description: 'خرگوش کوچکی به نام «سفید» هر شب به ماه کامل نگاه می‌کرد و دلش می‌خواست از نزدیک آن را ببیند. او از دوستانش کمک خواست و با هم نردبان ساختند. سفید آن شب فهمید که با کمک دوستان، آرزوهای بزرگ آسان‌تر می‌شوند.',
      coverEmoji: '🐇',
      category: StoryCategoryType.nature,
      categoryLabel: 'طبیعت و حیوانات',
      readingTime: '۴ دقیقه',
      moralMessage: 'وقتی از دوستانمان کمک بخواهیم، کارهای بزرگ آسان‌تر می‌شوند.',
      themeColor: Color(0xFF78909C),
      gradient: LinearGradient(
        colors: [Color(0xFF546E7A), Color(0xFF90A4AE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'آرزوی سفید',
          text: 'در دشتِ سبزِ کنارِ جنگل، خرگوشِ کوچکی به نام «سفید» زندگی می‌کرد. هر شب از لانه‌اش بیرون می‌آمد و به ماهِ کامل نگاه می‌کرد. سفید آرزو داشت یک بار از نزدیک ماه را ببیند، اما ماه آن‌قدر بالا بود که هرچه می‌پرید به آن نمی‌رسید.',
          fallbackEmoji: '🐇',
          interactiveQuestion: 'اگر به چیزی دور نگاه می‌کردی و به آن نمی‌رسیدی، چه کار می‌کردی؟',
          goldenWords: [
            StoryVocabularyWord(word: 'آرزو', emoji: '🌠', meaning: 'چیزی که دلمان می‌خواهد روزی به آن برسیم'),
            StoryVocabularyWord(word: 'ماه کامل', emoji: '🌕', meaning: 'ماهی که تمام صورتش روشن است و گرد به نظر می‌رسد'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'نردبانِ دوستان',
          text: 'سفید تصمیم گرفت از دوستانش کمک بگیرد. لاک‌پشتِ دانا به او گفت: «تو تنها نمی‌توانی به ماه برسی، اما با هم شاید بتوانیم بالاتر برویم.» پس خرگوش، سنجاب، جوجه‌تیغی و لاک‌پشت کنار هم ایستادند و از شاخه‌های خشک، یک نردبانِ محکم ساختند. هر کدام شاخه‌ای آورد و با خنده و تلاش آن را روی هم گذاشتند.',
          fallbackEmoji: '🪜',
          interactiveQuestion: 'دوستانِ سفید چطور توانستند نردبان بسازند؟',
          goldenWords: [
            StoryVocabularyWord(word: 'همکاری', emoji: '🤝', meaning: 'انجام دادن یک کار با کمک همدیگر تا زودتر تمام شود'),
            StoryVocabularyWord(word: 'نردبان', emoji: '🪜', meaning: 'ابزاری با پله‌های زیاد برای بالا رفتن از بلندی'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'ماه در آب',
          text: 'وقتی نردبان آماده شد، سفید از آن بالا رفت و باز هم ماه در آسمان بود. همان موقع در برکه‌ای کنار دشت، تصویر ماه روی آب افتاد. سفید با تعجب دید که ماه آن‌جا نزدیک‌تر است. دوستانش خندیدند و گفتند: «ماه را نمی‌توان به خانه آورد، اما می‌توانیم با هم زیر نور آن بنشینیم.» سفید خوشحال شد و فهمید که رسیدن به آرزو با کمک دوستان، شیرین‌تر است.',
          fallbackEmoji: '🌙',
          interactiveQuestion: 'سفید در پایان قصه چه چیزی یاد گرفت؟',
          goldenWords: [
            StoryVocabularyWord(word: 'تصویر', emoji: '💧', meaning: 'شکلی که از یک چیز روی آب یا در آینه دیده می‌شود'),
            StoryVocabularyWord(word: 'دوستی', emoji: '💛', meaning: 'پیوند مهربانی و همراهی میان دو یا چند نفر'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'سفید برای دیدن ماه از چه کسی کمک خواست؟',
          options: ['از دوستانش 🤝', 'از باد 🌬️', 'از هیچ‌کس 🚶'],
          correctIndex: 0,
          explanation: 'آفرین! سفید از دوستانش کمک خواست و با هم نردبان ساختند.',
        ),
        StoryQuizQuestion(
          question: 'تصویر ماه در کدام جا دیده شد؟',
          options: ['روی برکهٔ آب 💧', 'در دل جنگل 🌳', 'در کلبهٔ چوبی 🏠'],
          correctIndex: 0,
          explanation: 'درست است! تصویر ماه روی آب برکه افتاد.',
        ),
      ],
    ),

    // ۲۶. بذر کوچک و باران
    ChildrenStory(
      id: 'story_patience_seed',
      title: 'بذر کوچک و باران',
      subtitle: 'قصهٔ صبر و کاشتن',
      description: 'بذر کوچکی در دل خاک خوابیده بود و دلش می‌خواست روزی درخت شود. باد و باران و خورشید یکی‌یکی به کمکش آمدند و بذر صبر کرد تا جوانه زد و به درختی پر از میوه تبدیل شد.',
      coverEmoji: '🌱',
      category: StoryCategoryType.morals,
      categoryLabel: 'پند و اخلاق',
      readingTime: '۳ دقیقه',
      moralMessage: 'صبر کردن و امید داشتن، ما را به روزهای زیبا می‌رساند.',
      themeColor: Color(0xFF8BC34A),
      gradient: LinearGradient(
        colors: [Color(0xFF689F38), Color(0xFF9CCC65)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      isFeatured: false,
      pages: [
        ChildrenStoryPage(
          pageNumber: 1,
          title: 'بذر در دل خاک',
          text: 'در گوشهٔ یک باغ، بذرِ کوچکی زیر خاک افتاده بود. اطرافش تاریک و ساکت بود و بذر کمی نگران شد. اما بارانِ مهربان از آسمان آمد و خاک را خیس کرد. بذر آرام گفت: «نمی‌دانم چه زمانی سر از خاک بیرون می‌آورم، فقط می‌دانم امروز باید صبر کنم.»',
          fallbackEmoji: '🌰',
          interactiveQuestion: 'بذر چرا زیر خاک نگران شده بود؟',
          goldenWords: [
            StoryVocabularyWord(word: 'صبر', emoji: '🐢', meaning: 'آرام ماندن و منتظر شدن تا کار درست انجام شود'),
            StoryVocabularyWord(word: 'خاک', emoji: '🌍', meaning: 'لایهٔ نرم و تیره‌ای که گیاهان در آن می‌رویند'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 2,
          title: 'جوانهٔ سبز',
          text: 'چند روز گذشت. خورشید گرم تابید و خاکِ نمناک، خانهٔ بذر را گرم و نرم کرد. یک صبح، بذر حس کرد که ریشه‌های کوچکی از زیر تنش بیرون زده‌اند. با کمی تلاش، جوانهٔ سبزی سر از خاک بیرون آورد و اولین پرتو نور را دید. بذر خندید و گفت: «چقدر این صبر کردن ارزشش را داشت!»',
          fallbackEmoji: '🌱',
          interactiveQuestion: 'چه چیزهایی به بذر برای جوانه زدن کمک کرد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'جوانه', emoji: '🌿', meaning: 'ساقهٔ بسیار کوچک و تازه که از دانه بیرون می‌آید'),
            StoryVocabularyWord(word: 'پرتو', emoji: '☀️', meaning: 'نورِ باریک و ملایمی که از خورشید می‌آید'),
          ],
        ),
        ChildrenStoryPage(
          pageNumber: 3,
          title: 'درختِ پر از میوه',
          text: 'روزها گذشت و جوانه به درختِ کوچکی تبدیل شد. در پایان تابستان، شاخه‌هایش پر از میوه‌های شیرین شد. پرنده‌ها روی شاخه‌ها نشستند، آواز خواندند و از میوه‌ها خوردند. بذر که حالا یک درخت بود با خود گفت: «اگر آن روزهای تاریک صبر نکرده بودم، امروز این همه زیبایی را نمی‌دیدم.»',
          fallbackEmoji: '🍎',
          interactiveQuestion: 'درخت در پایان قصه چه چیزی به پرنده‌ها داد؟',
          goldenWords: [
            StoryVocabularyWord(word: 'شاخه', emoji: '🌿', meaning: 'قسمت باریکی از درخت که برگ‌ها و میوه‌ها روی آن می‌رویند'),
            StoryVocabularyWord(word: 'آواز', emoji: '🎵', meaning: 'صدای زیبایی که پرنده‌ها و آدم‌ها می‌خوانند'),
          ],
        ),
      ],
      quizQuestions: [
        StoryQuizQuestion(
          question: 'بذر برای جوانه زدن چه کرد؟',
          options: ['صبر کرد و امید داشت 🌱', 'دنبال آب دوید 🏃', 'زیر خاک خوابید و ناامید شد 😴'],
          correctIndex: 0,
          explanation: 'آفرین! صبر و امید، بذر را به درختی پر از میوه رساند.',
        ),
        StoryQuizQuestion(
          question: 'بذر در آخر به چه چیزی تبدیل شد؟',
          options: ['درختِ پر از میوه 🍎', 'یک سنگِ کوچک 🪨', 'یک پرندهٔ آبی 🐦'],
          correctIndex: 0,
          explanation: 'درست است! بذر با صبر، درختی پر از میوه شد.',
        ),
      ],
    ),
  ];

  static List<ChildrenStory> getByCategory(StoryCategoryType category) {
    if (category == StoryCategoryType.all) {
      return allStories;
    }
    return allStories.where((s) => s.category == category).toList();
  }

  static ChildrenStory? getStoryById(String id) {
    for (final story in allStories) {
      if (story.id == id) return story;
    }
    return null;
  }

  static List<ChildrenStory> getFeaturedStories() {
    return allStories.where((s) => s.isFeatured).toList();
  }
}
