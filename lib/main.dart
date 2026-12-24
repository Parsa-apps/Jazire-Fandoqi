import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jazireh_fandoghi/app/app_fonts.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/parsa_brand.dart';
import 'app/theme_controller.dart';
import 'core/audio_service.dart';
import 'core/background_music_observer.dart';
import 'core/content_access_policy.dart';
import 'core/fandoghi_coach.dart';
import 'core/game_data.dart';
import 'core/game_launch.dart';
import 'core/island_level_watcher.dart';
import 'core/growth/growth.dart';
import 'core/logger_service.dart';
import 'core/startup/startup_coordinator.dart';
import 'core/xp_system.dart';
import 'features/about/about_screen.dart';
import 'features/about/privacy_policy_screen.dart';
import 'features/buddy/buddy_chat_screen.dart';
import 'features/cartoons/cartoon_hub_screen.dart';
import 'features/cartoons/cartoon_player_screen.dart';
import 'features/cartoons/online_cartoon_gate.dart';
import 'core/cartoons/cartoon_data.dart';
import 'features/gateway/app_gateway_screen.dart';
import 'features/splash/fandoghi_intro.dart';
import 'features/growth/island_milestone_celebration.dart';
import 'features/games/alphabet_academy/alphabet_academy_game.dart';
import 'features/games/bubble_pop/bubble_pop_game.dart';
import 'features/games/drawing/drawing_game.dart';
import 'features/games/drawing/drawing_album_screen.dart';
import 'features/games/body_parts/body_parts_game.dart';
import 'features/games/island_builder/island_builder_game.dart';
import 'features/games/math_race/math_race_game.dart';
import 'features/games/pattern/pattern_game.dart';
import 'features/games/puzzle/puzzle_game.dart';
import 'features/games/sound_match/sound_match_game.dart';
import 'features/games/academy/academy_game.dart';
import 'features/games/colors_lab/colors_lab_game.dart';
import 'features/games/learning_quiz/learning_quiz_game.dart';
import 'features/games/memory_match/memory_match_game.dart';
import 'features/games/star_catch/star_catch_game.dart';
import 'features/games/stories/story_screen.dart';
import 'features/stories/stories_hub_screen.dart';
import 'features/stories/story_reader_screen.dart';
import 'core/learning_content/children_stories_data.dart';
import 'core/literacy/decodable_stories.dart';
import 'features/lullabies/lullaby_hub_screen.dart';
import 'features/lullabies/lullaby_player_screen.dart';
import 'core/learning_content/lullabies_data.dart';
import 'core/learning_content/poems_data.dart';
import 'core/learning_content/quran_data.dart';
import 'features/poems/poems_hub_screen.dart';
import 'features/poems/poem_reader_screen.dart';
import 'features/quran/quran_hub_screen.dart';
import 'features/quran/quran_reader_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/sticker_album_screen.dart';
import 'features/animals/animal_encyclopedia_screen.dart';
import 'features/concepts/concepts_hub_screen.dart';
import 'features/jobs/jobs_hub_screen.dart';
import 'features/numbers/numbers_hub_screen.dart';
import 'features/sel/sel_hub_screen.dart';
import 'features/gateway/learning_library_screen.dart';
import 'features/stage_map/stage_map_screen.dart';
import 'features/parent/parent_hub.dart';
import 'core/account/parent_account_api.dart';
import 'features/splash/splash_screen.dart';
import 'features/tutorial/app_tutorial_screen.dart';
import 'features/shop/game_access_gate.dart';
import 'features/games/math/tally_marks_game.dart';
import 'features/games/math/place_value_game.dart';
import 'features/games/math/number_line_game.dart';
import 'features/games/math/symmetry_game.dart';
import 'features/games/math/ten_frame_game.dart';
import 'features/games/math/compare_crocodile_game.dart';
import 'features/games/math/clock_hour_game.dart';
import 'features/games/math/add_subtract_game.dart';
import 'features/garden/garden.dart';
import 'features/games/alphabet_academy/dictation_game.dart';
// ── نسخه ۷: شهر بازی‌های تازه (۱۰ بازی جدید) ──
import 'features/games/mini_games/games_carnival_screen.dart';
import 'features/games/mini_games/first_letter_game.dart';
import 'features/games/mini_games/word_builder_game.dart';
import 'features/games/mini_games/counting_fun_game.dart';
import 'features/games/mini_games/visual_math_game.dart';
import 'features/games/mini_games/big_small_game.dart';
import 'features/games/mini_games/shape_match_game.dart';
import 'features/games/mini_games/color_mix_game.dart';
import 'features/games/mini_games/number_order_game.dart';
import 'features/games/mini_games/odd_one_out_game.dart';
import 'features/games/mini_games/sort_basket_game.dart';
import 'features/growth/catalog_search_screen.dart';
import 'features/growth/certificates_screen.dart';
import 'features/growth/growth_app_shell.dart';
import 'features/growth/life_skills_game.dart';
import 'features/growth/life_skills_hub_screen.dart';
import 'features/growth/parent_booklet_screen.dart';
import 'features/growth/vocabulary_screen.dart';
import 'features/growth/weekly_report_screen.dart';
import 'features/growth/whats_new_screen.dart';
import 'features/security/tamper_block_screen.dart';
import 'shared/widgets/fandoghi_coach.dart';

/// جزیره فندقی - Jazireh Fandoghi
/// آفلاین، فارسی و طراحی‌شده برای یادگیری امن کودکان.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // گوشی ۱GB بازار هدف: سقف کش تصویر موتور را پایین بیاور تا OOM ندهد.
  PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;
  PaintingBinding.instance.imageCache.maximumSize = 80;

  // فاز ۸ (+H2): ثبت خطاها *قبل* از هر کار async نصب می‌شود، وگرنه خطای
  // داخل راه‌اندازی حافظه یا صدا در هیچ لاگی ثبت نمی‌شد.
  FlutterError.onError = (details) {
    LoggerService.reportCrash(
      details.exception,
      details.stack ?? StackTrace.current,
      source: 'flutter',
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    LoggerService.reportCrash(error, stackTrace, source: 'async');
    return true; // جلوگیری از کرش پیش‌فرض
  };

  // Never leave a child staring at a blank white screen.
  ErrorWidget.builder = (_) => const _FirstFrameErrorScreen();

  // ✅ فیکس عمیق فاز ۲: تنظیم امن فونت‌ها برای آفلاین — دیگر کرش سفید نمی‌دهد
  // اگر فونت کش نشده باشد، AppFonts به fallback می‌رود
  AppFonts.configure();

  // ⏱️ همهٔ کارهای سنگینِ راه‌اندازی (Hive، پروفایل بازیکن، تنظیمات
  // خانواده و بررسی امنیتی) به StartupCoordinator منتقل شده‌اند و
  // *هم‌زمان با* انیمیشن اسپلش اجرا می‌شوند. بنابراین اولین فریم فوراً
  // رسم می‌شود؛ نه صفحهٔ سفید، نه انتظارِ طولانی روی اسپلش سیستمی.
  // تا وقتی این مراحل تمام نشوند، اسپلش اجازهٔ ورود به برنامه را نمی‌دهد.
  runApp(const ProviderScope(child: JazirehFandoghiApp()));

  // فاز H2: راه‌اندازی صدا (۸ پلیر native + bind شدن به موتور TTS سیستم)
  // گران‌ترین کار startup بود و هیچ صدایی در اسپلش پخش نمی‌شود؛ پس بعد از
  // اولین فریم انجام می‌شود. متدهای پخش خودشان منتظر پایان آن می‌مانند،
  // بنابراین حتی اگر کودک فوراً دکمه‌ای بزند صدا از دست نمی‌رود.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(AudioService.init());
  });
}

class JazirehFandoghiApp extends StatefulWidget {
  const JazirehFandoghiApp({
    super.key,
    this.securityBlocked = false,
    this.startupCoordinator,
  });

  /// اگر release دستکاری‌شده باشد، فقط صفحهٔ مسدود امنیتی نمایش داده می‌شود.
  final bool securityBlocked;

  /// فقط برای تست: هماهنگ‌کنندهٔ آماده‌سازی تزریق می‌شود.
  final StartupCoordinator? startupCoordinator;

  @override
  State<JazirehFandoghiApp> createState() => _JazirehFandoghiAppState();
}

class _JazirehFandoghiAppState extends State<JazirehFandoghiApp>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  /// ⭐ نسخهٔ ۷.۱: کلید ناوبری سراسری — کال‌بک نگهبانِ سطح جزیره به
  /// BuildContext دسترسی ندارد؛ با این کلید، جشن گواهی نقاط عطف از هر
  /// صفحه‌ای (حین هر بازی) قابل نمایش است.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  final ThemeController _themeController = ThemeController();
  final BackgroundMusicObserver _backgroundMusicObserver =
      BackgroundMusicObserver();

  /// آماده‌سازی واقعی برنامه؛ درصدِ نوار پیشرفت اسپلش از همین می‌آید.
  late final StartupCoordinator _startup;

  /// پردهٔ سیاهِ ورود: بعد از اسپلش کنار می‌رود تا صفحهٔ اصلی نرم
  /// و آرام نمایان شود (و تعویض مسیر زیر آن دیده نشود).
  late final AnimationController _reveal;
  bool _revealStarted = false;
  bool _accountRouteOpen = false;
  bool _accountLinkBusy = false;
  static const _accountLinks = MethodChannel('kudake_iran/parent_account_link');

  /// ⭐ نسخه ۷: جشن سراسری ارتقای «سطح جزیره» — در هر صفحه‌ای که
  /// کودک پیشرفت کند (بازی‌های قدیمی و جدید) یک‌بار جشن گرفته می‌شود.
  late final IslandLevelWatcher _islandLevelWatcher;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startup = widget.startupCoordinator ?? StartupCoordinator();
    if (ParentAccountApi.configured && !widget.securityBlocked) {
      _accountLinks.setMethodCallHandler((call) async {
        if (call.method == 'open') await _openPendingParentAccount();
        return null;
      });
    }
    _reveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1,
    );
    _islandLevelWatcher = IslandLevelWatcher(
      onLevelUp: (from, to) {
        unawaited(AudioService.levelUp());
        FandoghiCoach.celebrate(
          'هورا! به ${XpSystem.levelLabel(to)} رسیدی! 🎉🌰',
        );
        // ⭐ نسخهٔ ۷.۱: در نقاط عطف (سطح ۳/۵/۷/۹) گواهی افتخار با نام
        // کودک جشن گرفته می‌شود. بعد از پایان فریم نمایش داده می‌شود تا
        // با انیمیشن صفحهٔ در حال ساخت تداخلی پیش نیاید.
        if (IslandMilestoneCelebration.isMilestone(to)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final dialogContext = navigatorKey.currentContext;
            if (dialogContext != null) {
              unawaited(
                IslandMilestoneCelebration.show(dialogContext, level: to),
              );
            }
          });
        }
      },
    );
    GameData.changes.addListener(_onGameDataChanged);
    // بعد از اولین فریم مسلح می‌شود تا پرشِ حین بارگذاری/مهاجرت
    // هیچ‌وقت جشن نگیرد.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _islandLevelWatcher.arm();
    });
  }

  void _onGameDataChanged() {
    if (!mounted) return;
    _islandLevelWatcher.handleChange();
  }

  /// اسپلش پیش از جانشینی مسیر این را صدا می‌زند: پرده سیاه می‌شود
  /// (همان لحظه‌ای که اسپلش کاملاً محو شده) و بعد آهسته کنار می‌رود.
  void _beginReveal() {
    if (_revealStarted) return;
    // 🌰 پردۀ خوش‌آمدگویی فندقی: همان لحظه که اسپلش محو می‌شود،
    // کودک را با صدای خودش و نوشتهٔ فارسی سلام می‌کند (یک‌بار در هر اجرا).
    if (!widget.securityBlocked) FandoghiIntro.requestIfPending();
    _revealStarted = true;
    _reveal.value = 0;
    _reveal.forward().whenComplete(() {
      if (mounted) unawaited(_openPendingParentAccount());
    });
  }

  Future<void> _openPendingParentAccount() async {
    if (!ParentAccountApi.configured || widget.securityBlocked ||
        !_revealStarted || !_reveal.isCompleted ||
        _accountLinkBusy || !mounted) return;
    _accountLinkBusy = true;
    try {
      final pending = await _accountLinks.invokeMethod<bool>('consume') ?? false;
      final nav = navigatorKey.currentState;
      // Consume a repeated tap even while the parent route is already open.
      // It must not be queued to reopen the PIN screen on a later resume.
      if (!pending || nav == null || !mounted || _accountRouteOpen) return;
      _accountRouteOpen = true;
      unawaited(_showParentAccount(nav));
    } on PlatformException {
      // App remains usable without the external-link bridge.
    } on MissingPluginException {
      // Widget tests/other platforms do not expose this channel.
    } finally {
      _accountLinkBusy = false;
    }
  }

  Future<void> _showParentAccount(NavigatorState nav) async {
    try {
      await nav.pushNamed('/parent/account');
    } finally {
      _accountRouteOpen = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // فاز ۷: هنگام برگشت از پس‌زمینه، تم و فونت به‌روز می‌شوند
    if (state == AppLifecycleState.resumed) {
      _themeController.refresh();
      unawaited(_openPendingParentAccount());
    }
  }

  @override
  void dispose() {
    GameData.changes.removeListener(_onGameDataChanged);
    WidgetsBinding.instance.removeObserver(this);
    if (ParentAccountApi.configured) _accountLinks.setMethodCallHandler(null);
    _reveal.dispose();
    if (widget.startupCoordinator == null) _startup.dispose();
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'جزیره فندقی',
          debugShowCheckedModeBanner: false,
          locale: const Locale('fa'),
          supportedLocales: const [Locale('fa')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: _themeController.themeFor(Brightness.light),
          darkTheme: _themeController.themeFor(Brightness.dark),
          themeMode: ThemeMode.system,
          navigatorKey: navigatorKey,
          navigatorObservers: <NavigatorObserver>[_backgroundMusicObserver],
          builder: (context, child) => _StartupReveal(
            animation: _reveal,
            child: GrowthAppShell(
              child: FandoghiIntroOverlay(
                child: FandoghiCoachOverlay(
                  child: _PlayTimeTracker(
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          initialRoute: widget.securityBlocked ? '/security-blocked' : '/',
          routes: <String, WidgetBuilder>{
        '/': (context) => SplashScreen(
              coordinator: _startup,
              onEnterApp: _beginReveal,
            ),
        '/security-blocked': (context) => const TamperBlockScreen(),
        '/tutorial': (context) => const AppTutorialScreen(),
        '/gateway': (context) => const AppGatewayScreen(),
        '/gateway-first-entry': (context) =>
            const AppGatewayScreen(offerProfileSetup: true),
        '/learning-library': (context) => const LearningLibraryScreen(),
        // نقشهٔ مراحل پیش از این فقط با پوشِ مستقیم از خانه باز می‌شد و
        // مسیر نام‌دار نداشت؛ کارت «مراحل بازی» در دسته‌بندی‌ها به همین
        // مسیر می‌آید. خودِ صفحه قفل مراحل را مدیریت می‌کند، مثل پوشِ خانه.
        '/stage-map': (context) => const StageMapScreen(),
        '/animals': (context) => GameAccessGate(
              gameName: 'حیوانات',
              child: const AnimalEncyclopediaScreen(),
            ),
        '/numbers': (context) => GameAccessGate(
              gameName: 'اعداد',
              child: const NumbersHubScreen(),
            ),
        '/math/tally': (context) => GameAccessGate(
              gameName: 'چوب‌خط',
              child: const TallyMarksGame(),
            ),
        '/math/place-value': (context) => GameAccessGate(
              gameName: 'ارزش مکانی',
              child: const PlaceValueGame(),
            ),
        '/math/number-line': (context) => GameAccessGate(
              gameName: 'محور اعداد',
              child: const NumberLineGame(),
            ),
        '/math/symmetry': (context) => GameAccessGate(
              gameName: 'تقارن',
              child: const SymmetryGame(),
            ),
        '/math/ten-frame': (context) => GameAccessGate(
              gameName: 'قاب ده‌تایی',
              child: const TenFrameGame(),
            ),
        '/math/compare': (context) => GameAccessGate(
              gameName: 'تمساح',
              child: const CompareCrocodileGame(),
            ),
        '/math/clock': (context) => GameAccessGate(
              gameName: 'ساعت',
              child: const ClockHourGame(),
            ),
        '/math/add': (context) => GameAccessGate(
              gameName: 'جمع',
              child: const AddSubtractGame(),
            ),
        '/dictation': (context) => GameAccessGate(
              gameName: 'املا',
              child: const AlphabetDictationGame(),
            ),
        '/jobs': (context) => GameAccessGate(
              gameName: 'شغل‌ها',
              child: const JobsHubScreen(),
            ),
        '/concepts': (context) => GameAccessGate(
              gameName: 'مفاهیم',
              child: const ConceptsHubScreen(),
            ),
        '/sel': (context) => GameAccessGate(
              gameName: 'احساسات',
              child: const SelHubScreen(),
            ),
        // ⭐ نسخهٔ ۷.۱: کارتون‌کده از «دروازهٔ شفاف آنلاین» رد می‌شود —
        // طبق قانون Offline-First، پیش از نخستین ورودِ هر اجرا یک اعلان
        // شفاف نمایش داده می‌شود و تا تأیید نشود هیچ محتوای آنلاین
        // ساخته نمی‌شود.
        '/cartoons': (context) => OnlineCartoonGate(
              child: const CartoonHubScreen(),
            ),
        '/garden': (context) => const GardenGame(),
        '/stories': (context) => const StoriesHubScreen(),
        '/stories/read': (context) {
          final story = DecodableStories.forToday().toChildrenStory();
          return GameAccessGate(
            gameName: story.title,
            isFree: ContentAccessPolicy.isStoryFree(story.id),
            child: StoryReaderScreen(story: story),
          );
        },
        '/lullabies': (context) => const LullabyHubScreen(),
        '/poems': (context) => const PoemsHubScreen(),
        '/quran': (context) => const QuranHubScreen(),
        '/home': (context) => const HomeScreen(),
        '/drawing-album': (context) => GameAccessGate(
              gameName: 'آلبوم نقاشی',
              child: const DrawingAlbumScreen(),
            ),
        '/alphabet': (context) => const AlphabetAcademyGame(),
        '/memory_match': (context) => GameAccessGate(
              gameName: 'حافظه',
              child: const MemoryMatchGame(),
            ),
        '/bubble_pop': (context) => const BubblePopGame(),
        '/star_catch': (context) => GameAccessGate(
              gameName: 'ستاره‌گیری',
              child: const StarCatchGame(),
            ),
        '/colors_lab': (context) => GameAccessGate(
              gameName: 'آزمایشگاه رنگ',
              child: const ColorsLabGame(),
            ),
        '/puzzle': (context) => GameAccessGate(
              gameName: 'پازل',
              child: const PuzzleGame(),
            ),
        '/math_race': (context) => GameAccessGate(
              gameName: 'مسابقه',
              child: const MathRaceGame(),
            ),
        '/pattern': (context) => GameAccessGate(
              gameName: 'الگو',
              child: const PatternGame(),
            ),
        // ── نسخه ۷: شهر بازی‌های تازه — ۵ بازی رایگان + ۵ بازی نسخهٔ کامل ──
        // همه از GameAccessGate رد می‌شوند تا ساعت خواب و فیلتر والدین
        // برای بازی‌های جدید هم دقیقاً مثل بازی‌های قبلی اعمال شود.
        '/games-carnival': (context) => GameAccessGate(
              gameName: 'شهر بازی‌ها',
              child: const GamesCarnivalScreen(),
            ),
        '/mini/first-letter': (context) => GameAccessGate(
              gameName: 'حرف اول',
              child: const FirstLetterGame(),
            ),
        '/mini/word-builder': (context) => GameAccessGate(
              gameName: 'کلمه‌ساز',
              child: const WordBuilderGame(),
            ),
        '/mini/counting': (context) => GameAccessGate(
              gameName: 'شمارش خوش',
              child: const CountingFunGame(),
            ),
        '/mini/visual-math': (context) => GameAccessGate(
              gameName: 'جمع تصویری',
              child: const VisualMathGame(),
            ),
        '/mini/big-small': (context) => GameAccessGate(
              gameName: 'بزرگ و کوچک',
              child: const BigSmallGame(),
            ),
        '/mini/shape-match': (context) => GameAccessGate(
              gameName: 'جورچین شکل‌ها',
              child: const ShapeMatchGame(),
            ),
        '/mini/color-mix': (context) => GameAccessGate(
              gameName: 'ترکیب رنگ',
              child: const ColorMixGame(),
            ),
        '/mini/number-order': (context) => GameAccessGate(
              gameName: 'ترتیب اعداد',
              child: const NumberOrderGame(),
            ),
        '/mini/odd-one': (context) => GameAccessGate(
              gameName: 'متفاوت را پیدا کن',
              child: const OddOneOutGame(),
            ),
        '/mini/sort-basket': (context) => GameAccessGate(
              gameName: 'سبد دسته‌بندی',
              child: const SortBasketGame(),
            ),
        '/sound_match': (context) => GameAccessGate(
              gameName: 'صدا',
              child: const SoundMatchGame(),
            ),
        '/body_parts': (context) => GameAccessGate(
              gameName: 'بدن',
              child: const BodyPartsGame(),
            ),
        '/island_builder': (context) => GameAccessGate(
              gameName: 'جزیره‌ساز',
              child: const IslandBuilderGame(),
            ),
        '/buddy_chat': (context) => const BuddyChatScreen(),
        '/stickers': (context) => const StickerAlbumScreen(),
        '/parent': (context) => const ParentHub(),
        '/parent/account': (context) => const ParentHub(openAccount: true),
        '/about': (context) => const AboutScreen(),
        '/privacy': (context) => const PrivacyPolicyScreen(),
        '/life-skills': (context) => GameAccessGate(
              gameName: 'مهارت زندگی',
              child: const LifeSkillsHubScreen(),
            ),
        '/search': (context) => const CatalogSearchScreen(),
        '/weekly-report': (context) => const WeeklyReportScreen(),
        '/certificates': (context) => const CertificatesScreen(),
        '/vocabulary': (context) => GameAccessGate(
              gameName: 'واژگان',
              child: const VocabularyScreen(),
            ),
        '/whats-new': (context) => WhatsNewScreen(
              nextRoute:
                  ModalRoute.of(context)?.settings.arguments is String
                      ? ModalRoute.of(context)!.settings.arguments as String
                      : null,
            ),
        '/parent-booklet': (context) => const ParentBookletScreen(),
      },
      onGenerateRoute: (settings) {
        final name = settings.name ?? '';
        if (name.startsWith('/game/')) {
          final gameName = name.substring('/game/'.length);
          final suppliedLaunch = settings.arguments;
          // Route identity is authoritative; arguments may carry stage
          // progress, never substitute a different (possibly paid) game.
          final launch = GameLaunch(
            gameName: gameName,
            stageId: suppliedLaunch is GameLaunch ? suppliedLaunch.stageId : null,
            stageNumber: suppliedLaunch is GameLaunch ? suppliedLaunch.stageNumber : null,
          );
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => GameAccessGate.lazy(
              gameName: gameName,
              childBuilder: () => _gameFor(launch),
            ),
          );
        }
        // قصه‌خانه و داستان‌های کودکانه (/story/<id>)
        if (name.startsWith('/story/')) {
          final storyId = name.substring('/story/'.length);
          final decodable = DecodableStories.byId(storyId);
          if (decodable != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => GameAccessGate(
                gameName: decodable.title,
                isFree: ContentAccessPolicy.isStoryFree(decodable.id),
                child: StoryReaderScreen(story: decodable.toChildrenStory()),
              ),
            );
          }
          final childrenStory = ChildrenStoriesData.getStoryById(storyId);
          if (childrenStory != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ContentAccessPolicy.isStoryFree(childrenStory.id)
                  ? StoryReaderScreen(story: childrenStory)
                  : GameAccessGate(
                      gameName: childrenStory.title,
                      isFree: false,
                      child: StoryReaderScreen(story: childrenStory),
                    ),
            );
          }
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => GameAccessGate(
              gameName: 'داستان ویژه',
              child: StoryScreen(storyId: storyId),
            ),
          );
        }
        // 🎬 پخش کارتون (/cartoon/<id> یا /cartoon_player)
        if (name.startsWith('/cartoon/')) {
          final cartoonId = name.substring('/cartoon/'.length);
          final cartoon = CartoonData.getCartoonById(cartoonId) ?? CartoonData.allCartoons.first;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ContentAccessPolicy.isCartoonFree(cartoon.id)
                ? CartoonPlayerScreen(cartoon: cartoon)
                : GameAccessGate(
                    gameName: cartoon.title,
                      isFree: false,
                    child: CartoonPlayerScreen(cartoon: cartoon),
                  ),
          );
        }
        if (name == '/cartoon_player') {
          final args = settings.arguments;
          final cartoon = args is Cartoon ? args : CartoonData.allCartoons.first;
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ContentAccessPolicy.isCartoonFree(cartoon.id)
                ? CartoonPlayerScreen(cartoon: cartoon)
                : GameAccessGate(
                    gameName: cartoon.title,
                      isFree: false,
                    child: CartoonPlayerScreen(cartoon: cartoon),
                  ),
          );
        }
        // 🌙 لالایی‌ها (/lullaby/<id>)
        if (name.startsWith('/life-skills/')) {
          final topicId = name.substring('/life-skills/'.length);
          final topic = LifeSkillsData.byId(topicId);
          if (topic != null) {
            // نیمهٔ اول دنیاهای مهارت زندگی با `id` سنجیده می‌شود، نه با
            // عنوان؛ عنوان قابل ویرایش است و نباید قفل محتوا را جابه‌جا کند.
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ContentAccessPolicy.isLifeSkillFree(topic.id)
                  ? LifeSkillsGame(topic: topic)
                  : GameAccessGate(
                      gameName: topic.title,
                      isFree: false,
                      child: LifeSkillsGame(topic: topic),
                    ),
            );
          }
        }
        if (name.startsWith('/lullaby/')) {
          final lullabyId = name.substring('/lullaby/'.length);
          final lullaby = LullabiesData.byId(lullabyId);
          if (lullaby != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ContentAccessPolicy.isLullabyFree(lullaby.id)
                  ? LullabyPlayerScreen(lullaby: lullaby)
                  : GameAccessGate(
                      gameName: lullaby.title,
                      isFree: false,
                      child: LullabyPlayerScreen(lullaby: lullaby),
                    ),
            );
          }
        }
        // 🎶 شعر کودکانه (/poem/<id>) — نیمهٔ اول رایگان، نیمهٔ دوم با گیت.
        if (name.startsWith('/poem/')) {
          final poemId = name.substring('/poem/'.length);
          final poem = PoemsData.byId(poemId);
          if (poem != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ContentAccessPolicy.isPoemFree(poem.id)
                  ? PoemReaderScreen(poem: poem)
                  : GameAccessGate(
                      gameName: poem.title,
                      isFree: false,
                      child: PoemReaderScreen(poem: poem),
                    ),
            );
          }
        }
        // 🕌 سوره قرآن (/surah/<id>) — محتوای دینی همیشه رایگان.
        if (name.startsWith('/surah/')) {
          final surahId = name.substring('/surah/'.length);
          final surah = QuranData.byId(surahId);
          if (surah != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => QuranReaderScreen(surah: surah),
            );
          }
        }
        // فاز ۲۲-۲۸: آکادمی‌های محتوایی (/academy/numbers, /academy/colors ...)
        if (name.startsWith('/academy/')) {
          final topicId = name.substring('/academy/'.length);
          final suppliedLaunch = settings.arguments;
          final launch = suppliedLaunch is GameLaunch ? suppliedLaunch : null;
          final isFreeTopic = ContentAccessPolicy.isAcademyTopicFree(topicId);
          return MaterialPageRoute(
            settings: settings,
            builder: (_) {
              final academy = AcademyGame(
                topicId: topicId,
                stageId: launch?.stageId,
                stageNumber: launch?.stageNumber,
              );
              if (isFreeTopic) return academy;
              // Unknown topics fail closed. Known academies enforce their
              // half-free question/option pool inside the destination.
              return GameAccessGate(gameName: 'آکادمی', child: academy);
            },
          );
        }
        return null;
      },
          onUnknownRoute: (settings) => MaterialPageRoute(
            settings: settings,
            builder: (_) => const _UnknownRouteScreen(),
          ),
        );
      },
    );
  }

  /// Every item shown in the island/map has a real destination. Previously
  /// unknown Persian route names silently opened Star Catch, which made the
  /// learning map misleading.
  Widget _gameFor(GameLaunch launch) {
    final name = launch.gameName.toLowerCase();
    // فاز ۵۴: مدال «کاوشگر بازی‌ها» — هر بازی انجام‌شده یک‌بار ثبت می‌شود
    ActivityTracker.recordOpen(
      route: '/game/${launch.gameName}',
      title: launch.gameName,
    );
    GameData.recordGamePlayed(launch.gameName);
    // پیشنهاد پریمیوم ۴۶: ضد اعتیاد — بعد از ۵ بار پشت سر هم یک بازی،
    // فندقی پیشنهاد تنوع می‌دهد.
    final varietySuggest = GameData.recordGameOpened(launch.gameName);
    if (varietySuggest != null) {
      FandoghiCoach.instruction(
        '۵ بار پشت سر هم «$varietySuggest» را بازی کردی! بریم یه دنیای دیگه رو هم ببینیم؟ 🌍',
      );
    }
    if (name.contains('الفبا') || name.contains('alphabet')) {
      return AlphabetAcademyGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('حافظه') || name.contains('memory')) {
      return MemoryMatchGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('حباب') || name.contains('bubble')) {
      return BubblePopGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('ستاره') || name.contains('star')) {
      return StarCatchGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('نقاش') || name.contains('draw')) {
      return DrawingGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('پازل') || name.contains('puzzle')) {
      return PuzzleGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('الگو') || name.contains('pattern')) {
      return PatternGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('بدن') || name.contains('body')) {
      return BodyPartsGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('جزیره‌ساز') || name.contains('island_builder')) {
      return const IslandBuilderGame();
    }
    if (name.contains('داستان') || name.contains('story')) {
      return const StoriesHubScreen();
    }
    if (name.contains('مسابقه') || name.contains('math') ||
        name.contains('race')) {
      return MathRaceGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('چوب‌خط') || name.contains('tally')) {
      return const TallyMarksGame();
    }
    if (name.contains('ارزش مکانی') || name.contains('place_value')) {
      return const PlaceValueGame();
    }
    if (name.contains('محور') || name.contains('number_line')) {
      return const NumberLineGame();
    }
    if (name.contains('تقارن') || name.contains('symmetry')) {
      return const SymmetryGame();
    }
    if (name.contains('قاب') || name.contains('ده‌تایی') || name.contains('ten')) {
      return const TenFrameGame();
    }
    if (name.contains('تمساح') || name.contains('مقایسه') || name.contains('compare')) {
      return const CompareCrocodileGame();
    }
    if (name.contains('ساعت') || name.contains('clock')) {
      return const ClockHourGame();
    }
    if (name.contains('جمع') || name.contains('تفریق') || name.contains('add')) {
      return const AddSubtractGame();
    }
    if (name.contains('املا') || name.contains('dictation')) {
      return const AlphabetDictationGame();
    }
    if (name.contains('بشنو') || name.contains('صدا') || name.contains('sound')) {
      return SoundMatchGame(
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('آزمایشگاه')) {
      return const ColorsLabGame();
    }
    if (name.contains('رنگ') || name.contains('color')) {
      return AcademyGame(
        topicId: 'colors',
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('شکل') || name.contains('اشکال')) {
      return AcademyGame(
        topicId: 'shapes',
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('مفاهیم') || name.contains('concept')) {
      if (launch.stageId != null) {
        return AcademyGame(
          topicId: 'concepts',
          stageId: launch.stageId,
          stageNumber: launch.stageNumber,
        );
      }
      return const ConceptsHubScreen();
    }
    // PR80 hubs are real destinations, not dead files or generic quiz fallbacks.
    // A stage launch keeps its completion callback; dashboard/library launches
    // open the richer premium experiences.
    if (name.contains('حیوان') || name.contains('animal')) {
      if (launch.stageId != null) {
        return AcademyGame(
          topicId: 'animals',
          stageId: launch.stageId,
          stageNumber: launch.stageNumber,
        );
      }
      return const AnimalEncyclopediaScreen();
    }
    if (name.contains('شغل') || name.contains('job')) {
      if (launch.stageId != null) {
        return AcademyGame(
          topicId: 'jobs',
          stageId: launch.stageId,
          stageNumber: launch.stageNumber,
        );
      }
      return const JobsHubScreen();
    }
    if (name.contains('احساس') || name.contains('emotion') || name.contains('sel')) {
      if (launch.stageId != null) {
        return AcademyGame(
          topicId: 'emotions',
          stageId: launch.stageId,
          stageNumber: launch.stageNumber,
        );
      }
      return const SelHubScreen();
    }
    if (name.contains('میوه') || name.contains('fruit')) {
      return AcademyGame(
        topicId: 'fruits',
        stageId: launch.stageId,
        stageNumber: launch.stageNumber,
      );
    }
    if (name.contains('عدد') || name.contains('اعداد') ||
        name.contains('ترتیب') || name.contains('number') ||
        name.contains('شمار')) {
      if (launch.stageId != null) {
        return AcademyGame(
          topicId: 'numbers',
          stageId: launch.stageId,
          stageNumber: launch.stageNumber,
        );
      }
      return const NumbersHubScreen();
    }

    return LearningQuizGame(
      topic: launch.gameName,
      stageId: launch.stageId,
      stageNumber: launch.stageNumber,
    );
  }
}

/// پردهٔ سیاهِ ورود به برنامه.
///
/// مقدار ۱ یعنی «پرده کنار است». اسپلش پیش از تعویض مسیر مقدار را صفر
/// می‌کند؛ در نتیجه صفحهٔ اصلی زیر یک لایهٔ سیاه ساخته می‌شود و بعد در
/// ۵۲۰ میلی‌ثانیه آرام ظاهر می‌شود. هیچ کلیک یا اسکرولی مسدود نمی‌شود.
class _StartupReveal extends StatelessWidget {
  const _StartupReveal({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final hidden = 1.0 - animation.value;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child!,
            if (hidden > 0.001)
              IgnorePointer(
                child: ColoredBox(
                  color: ParsaBrand.ink.withOpacity(hidden),
                ),
              ),
          ],
        );
      },
      child: child,
    );
  }
}

class _PlayTimeTracker extends StatefulWidget {
  final Widget child;

  const _PlayTimeTracker({required this.child});

  @override
  State<_PlayTimeTracker> createState() => _PlayTimeTrackerState();
}

class _PlayTimeTrackerState extends State<_PlayTimeTracker>
    with WidgetsBindingObserver {
  Timer? _timer;
  Timer? _autosaveTimer;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_foreground && GameData.onboardingSeen && !GameData.isDailyLimitReached) {
        GameData.addPlayTime();
        ActivityTracker.tickSecond();
      }
    });
    // بهینه‌سازی فنی فاز ۱: کاهش فرسایش دیسک و مصرف باتری — ذخیره دوره‌ای هر ۲ دقیقه
    _autosaveTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (_foreground && GameData.isLoaded) {
        unawaited(GameData.save());
        unawaited(GrowthStore.save());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    // ذخیره فوری هنگام توقف، پس‌زمینه رفتن یا بسته شدن برنامه
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      if (GameData.isLoaded) {
        unawaited(GameData.save());
        unawaited(GrowthStore.save());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _autosaveTimer?.cancel();
    if (GameData.isLoaded) {
      unawaited(GameData.save());
      unawaited(GrowthStore.save());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shown by [ErrorWidget.builder] when an unexpected first-frame error would
/// otherwise leave the app on a blank white screen.
class _FirstFrameErrorScreen extends StatelessWidget {
  const _FirstFrameErrorScreen();

  @override
  Widget build(BuildContext context) {
    return const Material(
      color: Color(0xFF1B1B2F),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🧒', style: TextStyle(fontSize: 72)),
                SizedBox(height: 16),
                Text(
                  'اوه! یک مشکل ناگهانی پیش آمد. لطفاً برنامه را دوباره باز کن.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('صفحه پیدا نشد')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🧭', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text(
                'این مسیر فعلاً در دسترس نیست.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                ),
                child: const Text('برگشت به خانه'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
