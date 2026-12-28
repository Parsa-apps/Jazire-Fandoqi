import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../app/app_colors.dart';
import 'package:jazireh_fandoghi/app/app_fonts.dart';
import 'package:jazireh_fandoghi/shared/widgets/animated_gold_lock.dart';
import '../../../core/audio_service.dart';
import '../../../core/content_access_policy.dart';
import '../../../core/fandoghi_coach.dart';
import '../../../core/fandoghi_models.dart';
import '../../../core/game_data.dart';
import '../../../core/literacy/handwriting_eval.dart';
import '../../../core/literacy/literacy_path.dart';
import '../../../core/monetization.dart';
import '../../../core/play_limit.dart';
import '../../../shared/widgets/child_touch_target.dart';
import '../../../shared/widgets/fandoghi_v2.dart';
import '../../../shared/widgets/handwriting_score_overlay.dart';
import '../../../shared/widgets/particle_celebration.dart';
import '../../shop/full_version_paywall.dart';
import '../../shop/content_lock.dart';
import 'dictation_game.dart';

/// ────────────────────────────────────────────────────────────
/// 🔤 آکادمی الفبا و فارسی اول دبستان (Grade 1 Curriculum)
///
/// دو حالت جامع:
/// ۱. حالت اول: مطابق کتاب بخوانیم اول دبستان (زنجیره بسته‌های نشانه‌های ۱ و ۲ + کارگاه واژه‌سازی)
/// ۲. حالت دوم: جستجوی الفبایی آزاد (الف تا ی + جستجوی زنده)
/// ۳. رفتار معلم واقعی: قفل بودن حرف بعدی تا تایید رسمی خط کودک
/// ────────────────────────────────────────────────────────────
enum _AlphabetMode { grade1, alphabetical }

class AlphabetAcademyGame extends StatefulWidget {
  final String? stageId;
  final int? stageNumber;

  const AlphabetAcademyGame({
    super.key,
    this.stageId,
    this.stageNumber,
  });

  @override
  State<AlphabetAcademyGame> createState() => _AlphabetAcademyState();
}

class _AlphabetAcademyState extends State<AlphabetAcademyGame> {
  _AlphabetMode _mode = _AlphabetMode.grade1;
  int _selectedBundleIndex = 0;
  int _lessonIndex = 0;
  bool _hasFullVersion = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final LiteracyLadder _ladder = LiteracyLadder();
  bool _listening = false;
  bool _syllableWithAdult = false;
  int _audioLessonEpoch = 0;

  void _resetListening() {
    _ladder.reset();
    _syllableWithAdult = false;
    _audioLessonEpoch++;
  }

  _Grade1Bundle get _currentBundle => _grade1Bundles[_selectedBundleIndex];

  List<_LetterLesson> get _currentLessons {
    if (_mode == _AlphabetMode.grade1) {
      return _currentBundle.lessons;
    }
    if (_searchQuery.trim().isEmpty) {
      return _alphabeticalLessons;
    }
    final q = _searchQuery.trim().toLowerCase();
    return _alphabeticalLessons.where((l) {
      return l.letter.contains(q) || l.word.contains(q);
    }).toList();
  }

  _LetterLesson get _lesson {
    final list = _currentLessons;
    if (_lessonIndex >= list.length) {
      _lessonIndex = 0;
    }
    return list.isEmpty ? _alphabeticalLessons.first : list[_lessonIndex];
  }

  void _syncFullVersionAccess() {
    if (!mounted) return;
    final has = Monetization.accessStatus.value.isVerified;
    if (has != _hasFullVersion) setState(() => _hasFullVersion = has);
  }

  @override
  void initState() {
    super.initState();
    Monetization.accessStatus.addListener(_syncFullVersionAccess);
    FandoghiCoach.enablePersistentPresence();
    _refreshEntitlement();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (GameData.isDailyLimitReached) {
        FandoghiCoach.judge(
          'زمان بازی امروز تمام شده؛ فردا دوباره تمرین نوشتن را ادامه می‌دهیم ⏰',
        );
        return;
      }
      FandoghiCoach.instruction(
        'به آکادمی الفبای اول دبستان خوش آمدی! نشانه را انتخاب کن و کلمه‌های آن را بساز ✍️',
      );
    });
  }

  @override
  void dispose() {
    Monetization.accessStatus.removeListener(_syncFullVersionAccess);
    _searchController.dispose();
    FandoghiCoach.clear();
    super.dispose();
  }

  /// قفل خرید در حالت کلاس اول با شمارهٔ **بسته** سنجیده می‌شود، نه با شمارهٔ
  /// درس داخل بسته. قبلاً ایندکس درون‌بسته با سقف ۸ مقایسه می‌شد و چون بسته‌ها
  /// هر کدام ۴ تا ۹ درس دارند، عملاً ۳۷ درس از ۳۸ درس برای کاربر رایگان باز
  /// می‌ماند؛ حالا طبق قانونِ «نیمهٔ رایگان، نیمهٔ نسخهٔ کامل» نیمهٔ اولِ بسته‌ها
  /// رایگان است (۴ بسته از ۸ بسته؛ در حالت الفبای سنتی ۱۶ نشانه از ۳۳).
  bool _isPaywalled(int index) {
    if (_currentLessons.isEmpty) return true;
    if (_hasFullVersion) return false;
    if (_mode == _AlphabetMode.grade1) {
      return !ContentAccessPolicy.isAlphabetBundleFree(_selectedBundleIndex);
    }
    return !ContentAccessPolicy.isAlphabetLetterFree(
      _currentLessons[index].letter,
      _alphabeticalLessons.map((lesson) => lesson.letter).toList(),
    );
  }

  String _lessonKey(int bundleIndex, int lessonIndex) =>
      'g1-$bundleIndex-$lessonIndex';

  bool _isTeacherLocked(int lessonIndex) {
    if (_mode != _AlphabetMode.grade1) return false;
    if (lessonIndex <= 0 && _selectedBundleIndex == 0) return false;
    if (lessonIndex > 0) {
      return !GameData.isAlphabetMastered(
        _lessonKey(_selectedBundleIndex, lessonIndex - 1),
      );
    }
    final prevBundle = _selectedBundleIndex - 1;
    final prevLast = _grade1Bundles[prevBundle].lessons.length - 1;
    return !GameData.isAlphabetMastered(_lessonKey(prevBundle, prevLast));
  }

  bool _isLocked(int index) => _isPaywalled(index) || _isTeacherLocked(index);

  Future<bool> _refreshEntitlement() async {
    final hasFullVersion = await Monetization.hasFullVersion();
    if (mounted && hasFullVersion != _hasFullVersion) {
      setState(() => _hasFullVersion = hasFullVersion);
    }
    return hasFullVersion;
  }

  Future<bool> _ensureCurrentLessonAccess() async {
    if (_currentLessons.isEmpty || _isTeacherLocked(_lessonIndex)) return false;
    if (!_isPaywalled(_lessonIndex)) return true;
    final allowed = await ensureContentAccess(
      context,
      featureName: 'نشانه «${_lesson.letter}»',
      isFree: false,
    );
    if (!allowed || !mounted) return false;
    return _refreshEntitlement();
  }

  Future<void> _selectLesson(int index) async {
    if (index < 0 || index >= _currentLessons.length) return;
    if (_isPaywalled(index)) {
      final allowed = await ensureContentAccess(
        context,
        featureName: 'نشانه «${_currentLessons[index].letter}»',
        isFree: false,
      );
      if (!allowed || !mounted) return;
      await _refreshEntitlement();
    }
    if (_isTeacherLocked(index)) {
      FandoghiCoach.instruction(
        'اول نشانهٔ قبلی را روی خط کرسی بنویس تا معلم مهر بزند ✍️',
      );
      return;
    }
    if (!mounted) return;
    setState(() {
      _lessonIndex = index.clamp(0, _currentLessons.length - 1);
      _resetListening();
    });
    final lesson = _lesson;
    FandoghiCoach.instruction(
      'نشانه «${lesson.letter}» را انتخاب کردی. اول صدا، هجا و کلمه را بشنو، بعد بنویس ✍️',
    );
    _playLiteracyStep(LiteracyLadder.sound);
  }

  /// 🗣️ خواندن یک کلمهٔ کامل (کارگاه واژه‌سازی و کلمه‌های نمونه).
  ///
  /// باگ قبلی: روی هر کلمه حلقه‌ای از `pronounceLetter` اجرا می‌شد، پس
  /// به‌جای «باران» صدای «ب، الف، ر، الف، ن» — آن هم روی هم — پخش می‌شد.
  ///
  /// حالا کلمه‌های کارگاه صدای **ضبط‌شدهٔ آفلاین** دارند (گوشی کودک اغلب
  /// اینترنت و موتور فارسی ندارد). اگر کلمه‌ای هنوز ضبط نشده باشد و TTS
  /// فارسی هم نباشد، به‌جای سکوت شمرده‌شمرده هجی می‌شود.
  Future<void> _readWord(String word) async {
    if (_listening || !await _ensureCurrentLessonAccess() || !mounted) return;
    if (!AudioService.canPlayAudio) {
      FandoghiCoach.instruction('صدا خاموش است؛ از تنظیمات صدا را روشن کن 🔊');
      return;
    }
    HapticFeedback.lightImpact();
    final spoken = await AudioService.speakWord(word);
    if (spoken || !mounted) return;
    final clean = AudioService.cleanSpokenText(word);
    FandoghiCoach.say(
      'صدای «$clean» را هنوز ندارم، پس حرف‌به‌حرف برایت می‌خوانم 🔤',
      mood: FandoghiMood.thinking,
      duration: const Duration(seconds: 4),
    );
    await AudioService.spellOut(word);
  }

  /// 🔡 هجی خواستهٔ کودک: حرف‌ها پشت سر هم، نه هم‌زمان.
  Future<void> _spellWord(String word) async {
    if (_listening || !await _ensureCurrentLessonAccess() || !mounted) return;
    HapticFeedback.selectionClick();
    await AudioService.spellOut(word);
  }

  Future<void> _selectBundle(int idx) async {
    HapticFeedback.selectionClick();
    final allowed = await ensureContentAccess(
      context,
      featureName: _grade1Bundles[idx].title,
      isFree: ContentAccessPolicy.isAlphabetBundleFree(idx),
    );
    if (!allowed || !mounted) return;
    await _refreshEntitlement();
    if (!mounted) return;
    if (idx > 0) {
      final prevLast = _grade1Bundles[idx - 1].lessons.length - 1;
      if (!GameData.isAlphabetMastered(_lessonKey(idx - 1, prevLast))) {
        FandoghiCoach.instruction(
          'بستهٔ قبلی هنوز مهر معلم ندارد. اول همان نشانه‌ها را بنویس 📚',
        );
        return;
      }
    }
    setState(() {
      _selectedBundleIndex = idx;
      _lessonIndex = 0;
      _resetListening();
    });
    FandoghiCoach.say(
      '${_grade1Bundles[idx].title} انتخاب شد! نشانه‌ها را یاد بگیر و کلمه‌های جدید بساز ✨',
      mood: FandoghiMood.excited,
    );
  }

  void _switchMode(_AlphabetMode newMode) {
    if (_mode == newMode) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mode = newMode;
      _lessonIndex = 0;
      _searchQuery = '';
      _searchController.clear();
      _resetListening();
    });
  }

  bool _isCurrentBundleMastered() {
    final count = _currentBundle.lessons.length;
    for (var i = 0; i < count; i++) {
      if (!GameData.isAlphabetMastered(_lessonKey(_selectedBundleIndex, i))) {
        return false;
      }
    }
    return count > 0;
  }

  String _bundleSentence(int bundleIndex) {
    const sentences = <String>[
      'بابا آب داد.',
      'بابا توت داد.',
      'نان ایران سبز است.',
      'شیر در دریا است.',
      'پا پاک است.',
      'فیل در برف است.',
      'جوجه در هوا است.',
      'عسل در ظرف است.',
    ];
    if (bundleIndex < 0 || bundleIndex >= sentences.length) {
      return sentences.first;
    }
    return sentences[bundleIndex];
  }

  Future<void> _openTraceScreen() async {
    if (!await _ensureCurrentLessonAccess() || !mounted) return;
    if (_isLocked(_lessonIndex) || !canStartPlay(context)) return;
    if (_listening) return;
    if (!_ladder.canWrite) {
      await _listenToLesson();
      return;
    }
    final finishedBundle = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => _TraceScreen(
          lessons: _currentLessons,
          initialIndex: _lessonIndex,
          hasFullVersion: _hasFullVersion,
          stageId: widget.stageId,
          stageNumber: widget.stageNumber,
          bundleIndex: _selectedBundleIndex,
          grade1Mode: _mode == _AlphabetMode.grade1,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (finishedBundle == true) {
      final sentence = _bundleSentence(_selectedBundleIndex);
      FandoghiCoach.celebrate('بسته تمام شد! این جمله را بخوان: $sentence');
      unawaited(AudioService.speak(sentence));
    } else if (GameData.isAlphabetMastered(
      _mode == _AlphabetMode.grade1
          ? _lessonKey(_selectedBundleIndex, _lessonIndex)
          : 'alpha-${_alphabeticalLessons.indexOf(_lesson)}',
    )) {
      FandoghiCoach.instruction('مهر معلم را گرفتی! نشانه بعدی باز شد 🌟');
    } else {
      FandoghiCoach.instruction(
        'هر وقت آماده بودی دوباره از نقطه سبز روی خط کرسی تمرین کن ✍️',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B5E20),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/theme_v2/alphabet_meadow_bg.webp',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF29B6F6),
                    Color(0xFF81D4FA),
                    Color(0xFF66BB6A),
                    Color(0xFF2E7D32),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF072B36).withOpacity(0.18),
                  const Color(0xFF0A3822).withOpacity(0.52),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                _modeSwitchBar(),
                ContentAccessNotice(
                  featureName: 'آکادمی الفبا',
                  freeCount: _mode == _AlphabetMode.grade1
                      ? ContentAccessPolicy.freeAlphabetBundleCount
                      : ContentAccessPolicy.freeAlphabetTopRowCount,
                  totalCount: _mode == _AlphabetMode.grade1
                      ? _grade1Bundles.length
                      : _alphabeticalLessons.length,
                  hasFullVersion: _hasFullVersion,
                  onUnlocked: () async {
                    await _refreshEntitlement();
                  },
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: Column(
                      children: [
                        _academyHero(),
                        if (GameData.dueAlphabetReviewKeys().isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _reviewBanner(),
                        ],
                        const SizedBox(height: 12),
                        if (_mode == _AlphabetMode.grade1) ...[
                          _bundleSelectorRow(),
                          const SizedBox(height: 12),
                          _wordMakingWorkshopCard(),
                          if (_isCurrentBundleMastered()) ...[
                            const SizedBox(height: 12),
                            _bundleReadingCard(),
                          ],
                          const SizedBox(height: 12),
                        ] else ...[
                          _searchBar(),
                          const SizedBox(height: 12),
                        ],
                        if (_currentLessons.isNotEmpty) ...[
                          _lessonCard(),
                          const SizedBox(height: 14),
                          _allographsCard(),
                        ] else
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('نشانه یا کلمه‌ای پیدا نشد. دوباره جستجو کن.',
                                style: TextStyle(color: Colors.white)),
                          ),
                        const SizedBox(height: 14),
                        _letterPicker(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF81C784), Color(0xFF2E7D32)],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF7),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFFFD54F), width: 2.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.22),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'حروف الفبا',
                    style: AppFonts.balooBhaijaan2(
                      color: const Color(0xFF1B5E20),
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'آکادمی الفبا و اول دبستان 🔤',
                      style: AppFonts.balooBhaijaan2(
                        color: const Color(0xFF4E342E),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _playLiteracyStep(LiteracyLadder.sound),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF81C784), Color(0xFF2E7D32)],
                ),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.volume_up_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeSwitchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _switchMode(_AlphabetMode.grade1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _mode == _AlphabetMode.grade1
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'کتاب اول دبستان 📚',
                  textAlign: TextAlign.center,
                  style: AppFonts.balooBhaijaan2(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _switchMode(_AlphabetMode.alphabetical),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _mode == _AlphabetMode.alphabetical
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'الفبایی سنتی 🔤',
                  textAlign: TextAlign.center,
                  style: AppFonts.balooBhaijaan2(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _academyHero() {
    final lesson = _lesson;
    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.85), width: 2.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/theme_v2/alphabet_meadow_bg.webp',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => Image.asset(
                'assets/illustrations/alphabet_world.webp',
                fit: BoxFit.cover,
              ),
            ),
            // دایرهٔ سه‌بعدیِ سفیدِ حرف در بالا-چپ (مطابقِ `03_alphabet_phone.png`)
            Positioned(
              top: 12,
              left: 16,
              child: GestureDetector(
                onTap: () => _playLiteracyStep(LiteracyLadder.sound),
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFFFFFFF), Color(0xFFFFF8E1)],
                    ),
                    border: Border.all(
                      color: const Color(0xFF66BB6A),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          lesson.letter,
                          style: AppFonts.balooBhaijaan2(
                            color: const Color(0xFF2E7D32),
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // فقط تصویرِ نمونهٔ همان درس؛ تصویر نامرتبط تمرکز را از نشانه می‌گیرد.
            Positioned(
              top: 12,
              right: 24,
              bottom: 56,
              child: Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.94),
                    border: Border.all(color: const Color(0xFFFFD54F), width: 3),
                    boxShadow: const [BoxShadow(color: Color(0x44000000),
                      blurRadius: 12, offset: Offset(0, 5))],
                  ),
                  child: Center(child: Text(lesson.emoji,
                    style: const TextStyle(fontSize: 50))),
                ),
              ),
            ),
            // پلاکِ سه‌بعدیِ طلاییِ پایین: «حرف - کلمه» (مطابقِ `03_alphabet_phone.png`)
            Positioned(
              right: 24,
              left: 24,
              bottom: 10,
              child: GestureDetector(
                onTap: () => _readWord(lesson.word),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFF59D),
                        Color(0xFFFFCA28),
                        Color(0xFFFF8F00),
                      ],
                    ),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5D4037).withOpacity(0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.volume_up_rounded,
                        color: Color(0xFF4E2600),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${lesson.letter} - ${lesson.word}',
                            textAlign: TextAlign.center,
                            style: AppFonts.balooBhaijaan2(
                              color: const Color(0xFF4E2600),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bundleSelectorRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Row(
            children: [
              const Text('📦', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'بسته‌های آموزشی کتاب فارسی اول دبستان:',
                  style: AppFonts.balooBhaijaan2(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_grade1Bundles.length, (i) {
              final b = _grade1Bundles[i];
              final isSelected = i == _selectedBundleIndex;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  key: ValueKey('alphabet_bundle_$i'),
                  onTap: () => _selectBundle(i),
                  child: LockedCardOverlay(
                    locked: !_hasFullVersion &&
                        !ContentAccessPolicy.isAlphabetBundleFree(i),
                    badgeSize: 24,
                    child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? b.color : Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.white24,
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: b.color.withOpacity(0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          b.shortTitle,
                          style: AppFonts.balooBhaijaan2(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          b.lettersPreview,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _wordMakingWorkshopCard() {
    final b = _currentBundle;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: b.color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: b.color.withOpacity(0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('🏗️', style: TextStyle(fontSize: 20)),
              Text(
                'کارگاه واژه‌سازی ${b.shortTitle}:',
                style: AppFonts.balooBhaijaan2(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                'لمس = خواندن کلمه • نگه‌داشتن = هجی',
                style: AppFonts.balooBhaijaan2(
                  color: Colors.white60,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'با یادگیری نشانه‌های این بسته (${b.lettersPreview})، می‌توانی این کلمه‌ها را بسازی و بخوانی:',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: b.createdWords.map((word) {
              return GestureDetector(
                // لمس کوتاه = خواندن خودِ کلمه، نگه‌داشتن = هجی حرف‌به‌حرف
                onTap: () => _readWord(word),
                onLongPress: () => _spellWord(word),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        word,
                        style: AppFonts.vazirmatn(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.volume_up_rounded, size: 14, color: Color(0xFF3498DB)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _bundleReadingCard() {
    final sentence = _bundleSentence(_selectedBundleIndex);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E7).withOpacity(0.18),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.amberAccent.withOpacity(0.55), width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'جمله‌خوانی این بسته 📖',
            style: AppFonts.balooBhaijaan2(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            sentence,
            style: AppFonts.vazirmatn(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () async {
              if (!await _ensureCurrentLessonAccess() || !mounted) return;
              HapticFeedback.lightImpact();
              unawaited(AudioService.speak(sentence));
              FandoghiCoach.instruction('با انگشتت زیر جمله برو و بلند بخوان 📖');
            },
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('بشنو و بخوان'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewBanner() {
    final due = GameData.dueAlphabetReviewKeys();
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openFirstDueReview,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFFB300), width: 1.6),
          ),
          child: Text(
            'مرور امروز: ${due.length} نشانه منتظر توست. بزن تا معلم دوباره ببیند 🔁',
            style: AppFonts.balooBhaijaan2(
              color: const Color(0xFF5D4037),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openFirstDueReview() async {
    final due = GameData.dueAlphabetReviewKeys();
    if (due.isEmpty) return;
    final key = due.first;
    if (key.startsWith('alpha-')) {
      final lesson = int.tryParse(key.substring(6));
      if (lesson == null || lesson < 0 || lesson >= _alphabeticalLessons.length) {
        return;
      }
      final allowed = await ensureContentAccess(
        context,
        featureName: 'مرور نشانهٔ ${_alphabeticalLessons[lesson].letter}',
        isFree: ContentAccessPolicy.isAlphabetLessonFree(lesson),
      );
      if (!allowed || !mounted) return;
      setState(() {
        _searchQuery = '';
        _searchController.clear();
        _mode = _AlphabetMode.alphabetical;
        _lessonIndex = lesson;
        _resetListening();
      });
      FandoghiCoach.instruction(
        'مرور: نشانه «${_alphabeticalLessons[lesson].letter}» را دوباره بنویس ✍️',
      );
      return;
    }
    final parts = key.split('-');
    if (parts.length != 3 || parts[0] != 'g1') return;
    final bundle = int.tryParse(parts[1]);
    final lesson = int.tryParse(parts[2]);
    if (bundle == null || lesson == null) return;
    if (bundle < 0 || bundle >= _grade1Bundles.length) return;
    if (lesson < 0 || lesson >= _grade1Bundles[bundle].lessons.length) return;
    final allowed = await ensureContentAccess(
      context,
      featureName: 'مرور ${_grade1Bundles[bundle].title}',
      isFree: ContentAccessPolicy.isAlphabetBundleFree(bundle),
    );
    if (!allowed || !mounted) return;
    setState(() {
      _mode = _AlphabetMode.grade1;
      _selectedBundleIndex = bundle;
      _lessonIndex = lesson;
      _resetListening();
    });
    FandoghiCoach.instruction(
      'مرور: نشانه «${_grade1Bundles[bundle].lessons[lesson].letter}» را دوباره بنویس ✍️',
    );
  }

  // One audio action at a time; the main button advances the same ladder
  // as the individual controls. A different lesson invalidates stale results.
  Future<void> _listenToLesson({bool replay = false}) async {
    if (_listening || !await _ensureCurrentLessonAccess() || !mounted) return;
    if (_listening) return;
    final steps = replay
        ? <int>[LiteracyLadder.sound, LiteracyLadder.syllable, LiteracyLadder.word]
        : _ladder.remainingBeforeWrite;
    await _runLiteracyAudio(steps);
  }

  Future<void> _playLiteracyStep(int step) async {
    if (_listening || !await _ensureCurrentLessonAccess() || !mounted) return;
    if (_listening) return;
    // The word button must actually read the word even before its ladder turn.
    // Only the expected step can advance progress; no bypass of handwriting.
    await _runLiteracyAudio(<int>[step]);
  }

  Future<void> _runLiteracyAudio(List<int> steps) async {
    if (_listening || steps.isEmpty || !mounted) return;
    if (!AudioService.canPlayAudio) {
      FandoghiCoach.instruction('صدا خاموش است؛ از تنظیمات صدا را روشن کن 🔊');
      return;
    }
    final epoch = _audioLessonEpoch;
    final lesson = _lesson;
    final unit = LiteracyUnit.forLesson(lesson.letter, lesson.word);
    setState(() => _listening = true);
    try {
      for (final step in steps) {
        if (!mounted || epoch != _audioLessonEpoch) return;
        bool played = false;
        switch (step) {
          case LiteracyLadder.sound:
            FandoghiCoach.instruction(unit.soundHint);
            final key = LiteracyUnit.firstLetter(lesson.letter);
            // Combined signs and vowel marks require the correct Persian
            // sound, not the generic alef recording picked by its first rune.
            if (<String>['او', 'ای', 'خوا', 'اَ', 'اِ', 'اُ'].contains(key)) {
              played = await AudioService.trySpeakPersian(key);
              if (!played) {
                played = await AudioService.speakWord(unit.word);
              }
            } else {
              final asset = AudioService.letterAssetFor(key);
              if (asset != null) {
                played = await AudioService.tryPlayVoiceAsset(asset);
              }
            }
            break;
          case LiteracyLadder.syllable:
            final syllables = LiteracyUnit.syllablesFor(unit.word);
            FandoghiCoach.instruction('بخش‌های کلمه: ${syllables.join(' / ')}');
            played = true;
            for (final syllable in syllables) {
              if (!mounted || epoch != _audioLessonEpoch) return;
              if (!await AudioService.speakWord(syllable)) {
                played = false;
                break;
              }
              if (syllables.length > 1) {
                await Future<void>.delayed(const Duration(milliseconds: 220));
              }
            }
            if (!played && mounted && epoch == _audioLessonEpoch) {
              // No offline isolated syllables: use the actual word and show
              // its divisions for practice with an adult.
              played = await AudioService.speakWord(unit.word);
              if (played && mounted && epoch == _audioLessonEpoch) {
                setState(() => _syllableWithAdult = true);
                FandoghiCoach.instruction(
                  'بخش‌های «${syllables.join(' / ')}» را با بزرگ‌تر تمرین کن.',
                );
              }
            }
            break;
          case LiteracyLadder.word:
            FandoghiCoach.instruction('کلمه «${unit.word}»');
            played = await AudioService.speakWord(unit.word);
            break;
          case LiteracyLadder.sentence:
            FandoghiCoach.instruction(unit.sentence);
            played = await AudioService.trySpeakPersian(unit.sentence);
            break;
        }
        if (!mounted || epoch != _audioLessonEpoch) return;
        if (!played) {
          FandoghiCoach.instruction(
            'صدا پخش نشد؛ صدا را روشن کن و دوباره امتحان کن 🔊',
          );
          return;
        }
        setState(() => _ladder.hear(step));
        if (steps.length > 1) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
        }
      }
      if (mounted && epoch == _audioLessonEpoch && _ladder.canWrite) {
        FandoghiCoach.instruction('حالا برو روی خط کرسی بنویس ✍️');
      }
    } finally {
      if (mounted) setState(() => _listening = false);
    }
  }

  Widget _literacyPathStrip() {
    final unit = LiteracyUnit.forLesson(_lesson.letter, _lesson.word);
    final captions = <String>[
      unit.soundHint,
      unit.syllable,
      unit.word,
      'بخوان',
    ];
    return Row(
      children: [
        for (var step = 0; step < LiteracyLadder.stepCount; step++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Material(
                color: _ladder.isHeard(step)
                    ? const Color(0xFF66BB6A).withOpacity(0.55)
                    : _ladder.canHear(step)
                        ? Colors.amber.withOpacity(0.45)
                        : Colors.white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: ValueKey('literacy_step_$step'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _playLiteracyStep(step),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        Text(
                          _ladder.isHeard(step)
                              ? step == LiteracyLadder.syllable && _syllableWithAdult
                                  ? 'تمرین هجا'
                                  : '✓ ${step + 1} ${LiteracyLadder.labels[step]}'
                              : '${step + 1} ${LiteracyLadder.labels[step]}',
                          style: AppFonts.balooBhaijaan2(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          captions[step],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _searchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
            _lessonIndex = 0;
            _resetListening();
          });
        },
        decoration: InputDecoration(
          hintText: 'جستجوی نشانه یا کلمه (مثال: ب، سیب)...',
          hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: Colors.white70),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: Colors.white70),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                      _lessonIndex = 0;
                      _resetListening();
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _lessonCard() {
    final locked = _isLocked(_lessonIndex);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(0.14)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: AppGradients.candy,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.candy1.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _lesson.letter,
                    style: AppFonts.vazirmatn(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نشانه «${_lesson.letter}»',
                      style: AppFonts.balooBhaijaan2(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      // خودِ کلمهٔ نمونه خوانده می‌شود، نه حرف‌های داخلش
                      onTap: () => _readWord(_lesson.word),
                      onLongPress: () => _spellWord(_lesson.word),
                      child: Text(
                        '${_lesson.emoji} مثلِ «${_lesson.word}»',
                        style: AppFonts.balooBhaijaan2(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _literacyPathStrip(),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: [
                        for (final part in LiteracyUnit.syllablesFor(_lesson.word))
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1CA),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text(part, style: AppFonts.balooBhaijaan2(
                              color: const Color(0xFF3E3524),
                              fontSize: 14, fontWeight: FontWeight.w800)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'تلفظ نشانه «${_lesson.letter}»',
                          onPressed: () => _playLiteracyStep(LiteracyLadder.sound),
                          icon: const Icon(Icons.volume_up_rounded, size: 18),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'صدای نشانه',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.balooBhaijaan2(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'خواندن کلمهٔ «${_lesson.word}»',
                          onPressed: () => _playLiteracyStep(LiteracyLadder.word),
                          icon: const Icon(Icons.record_voice_over_rounded,
                              size: 18),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'خواندن کلمه',
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.balooBhaijaan2(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _listening ? null : locked
                  ? () {
                      if (_isTeacherLocked(_lessonIndex)) {
                        FandoghiCoach.instruction(
                          'اول نشانهٔ قبلی را بنویس تا مهر معلم را بگیری ✍️',
                        );
                        return;
                      }
                      showFullVersionPaywall(context, featureName: 'حرف «${_lesson.letter}»');
                    }
                  : _openTraceScreen,
              icon: _isPaywalled(_lessonIndex)
                  ? const AnimatedGoldLock(size: 26)
                  : Icon(
                      locked
                          ? Icons.lock_rounded
                          : _ladder.canWrite
                              ? Icons.draw_rounded
                              : Icons.hearing_rounded,
                      size: 20,
                    ),
              label: Text(
                _isTeacherLocked(_lessonIndex)
                    ? 'اول نشانهٔ قبلی 🔒'
                    : locked
                        ? 'بازگشایی نسخه کامل 🔒'
                        : _ladder.canWrite
                            ? 'تمرین نوشتن روی خط کرسی ✍️'
                            : _listening
                                ? 'در حال پخش درس…'
                                : 'اول صدا، هجا و کلمه را بشنو 👂',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: AppFonts.balooBhaijaan2(
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          if (!locked && _ladder.canWrite) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _listening ? null : () => _listenToLesson(replay: true),
              icon: const Icon(Icons.replay_rounded, color: Colors.white),
              label: const Text('دوباره صدا و کلمه را بشنو',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
          if (_syllableWithAdult)
            const Text('هجا را با کمک بزرگ‌تر تمرین کن؛ نمونهٔ صوتی کلمه پخش شده است.',
                style: TextStyle(color: Colors.white70)),
          if (_mode == _AlphabetMode.grade1) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  if (!await _ensureCurrentLessonAccess() || !mounted) return;
                  final words = _currentBundle.createdWords
                      .map(AudioService.cleanSpokenText)
                      .where((w) => w.isNotEmpty)
                      .toList();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AlphabetDictationGame(
                        words: words,
                        title: 'املای ${_currentBundle.shortTitle}',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.hearing_rounded, color: Colors.white),
                label: Text(
                  'املای شنیداری این بسته 👂',
                  style: AppFonts.balooBhaijaan2(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white70, width: 1.6),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _allographsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📝', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'شکل‌های مختلف نشانه در کلمه (اشکال چهارگانه):',
                  style: AppFonts.balooBhaijaan2(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_lesson.allographs.length, (idx) {
              final shape = _lesson.allographs[idx];
              final label = _lesson.allographNames[idx];
              final sample = _lesson.allographWords[idx];

              return Expanded(
                child: GestureDetector(
                  // کلمهٔ نمونهٔ همین شکل خوانده می‌شود (نه هجی نویسه‌ها)
                  onTap: () => _readWord(sample),
                  onLongPress: () => _spellWord(sample),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: Column(
                      children: [
                        Text(
                          shape,
                          style: AppFonts.vazirmatn(
                            color: Colors.amberAccent,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sample,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _letterPicker() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _mode == _AlphabetMode.grade1
                ? 'نشانه‌های این بسته (${_currentBundle.shortTitle})'
                : 'فهرست نشانه‌های الفبا',
            style: AppFonts.balooBhaijaan2(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _currentLessons.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = _currentLessons[index];
              final locked = _isLocked(index);
              final isSelected = index == _lessonIndex && !locked;
              final key = _mode == _AlphabetMode.grade1
                  ? _lessonKey(_selectedBundleIndex, index)
                  : 'alpha-${_alphabeticalLessons.indexOf(item)}';
              final fluent = GameData.isAlphabetFluent(key);
              final review = GameData.isAlphabetDueForReview(key);

              return ChildTouchTarget(
                key: ValueKey('alphabet_letter_${item.letter}'),
                onTap: () => _selectLesson(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : locked
                            ? Colors.black.withOpacity(0.25)
                            : Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.candy1
                          : locked
                              ? Colors.white24
                              : Colors.white.withOpacity(0.2),
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.candy1.withOpacity(0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        item.letter,
                        style: AppFonts.vazirmatn(
                          color: isSelected
                              ? AppColors.primaryDark
                              : locked
                                  ? Colors.white54
                                  : Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (locked)
                        Positioned(
                          top: 1,
                          right: 1,
                          child: _isPaywalled(index)
                              ? const AnimatedGoldLock(size: 24)
                              : const Icon(
                                  Icons.lock_rounded,
                                  color: Colors.amberAccent,
                                  size: 12,
                                ),
                        )
                      else if (fluent)
                        const Positioned(
                          top: 3,
                          left: 3,
                          child: Text('★', style: TextStyle(fontSize: 11)),
                        )
                      else if (review)
                        const Positioned(
                          top: 3,
                          left: 3,
                          child: Text('🔁', style: TextStyle(fontSize: 10)),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── صفحه تمرین ردیابی و نوشتن ───────────────────────────

class _TraceScreen extends StatefulWidget {
  final List<_LetterLesson> lessons;
  final int initialIndex;
  final bool hasFullVersion;
  final String? stageId;
  final int? stageNumber;
  final int bundleIndex;
  final bool grade1Mode;

  const _TraceScreen({
    required this.lessons,
    required this.initialIndex,
    this.hasFullVersion = false,
    this.stageId,
    this.stageNumber,
    this.bundleIndex = 0,
    this.grade1Mode = true,
  });

  @override
  State<_TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends State<_TraceScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _canvasKey = GlobalKey();
  final List<List<Offset>> _strokes = <List<Offset>>[];
  late int _lessonIndex;
  _TraceResult? _lastResult;
  bool _checking = false;
  bool _showMagicDemo = false;
  late bool _hasFullVersion;
  late AnimationController _demoController;

  _LetterLesson get _lesson => widget.lessons[_lessonIndex];

  @override
  void initState() {
    super.initState();
    _lessonIndex = widget.initialIndex;
    _hasFullVersion = widget.hasFullVersion;
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _showMagicDemo = false);
        }
      });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _speakVoiceGuidance();
    });
  }

  @override
  void dispose() {
    _demoController.dispose();
    super.dispose();
  }

  void _speakVoiceGuidance() {
    final text =
        'نشانه «${_lesson.letter}» را ببین! از نقطه سبز شروع کن و با انگشتت روی خط کرسی بکش ✍️';
    FandoghiCoach.instruction(text);
    unawaited(AudioService.speak('از نقطه سبز شروع کن و نشانه ${_lesson.letter} را بنویس'));
  }

  void _playMagicPenDemo() {
    HapticFeedback.mediumImpact();
    setState(() => _showMagicDemo = true);
    _demoController.forward(from: 0);
    AudioService.swoosh();
    unawaited(AudioService.speak('حرکت قلم جادویی را ببین و یاد بگیر!'));
  }

  String _masteryKeyFor(int lessonIndex) {
    if (widget.grade1Mode) {
      return 'g1-${widget.bundleIndex}-$lessonIndex';
    }
    return 'alpha-${_alphabeticalLessons.indexOf(widget.lessons[lessonIndex])}';
  }

  /// همان قاعدهٔ صفحهٔ اصلی، برای مسیر نوشتن: در حالت کلاس اول رایگان‌بودن با
  /// شمارهٔ بسته سنجیده می‌شود و در حالت الفبایی سنتی با هویت نشانه
  /// در فهرست اصلی، نه جای آن در نتیجهٔ جست‌وجو.
  bool _isPaywalledLesson(int index) {
    if (_hasFullVersion) return false;
    if (widget.grade1Mode) {
      return !ContentAccessPolicy.isAlphabetBundleFree(widget.bundleIndex);
    }
    return !ContentAccessPolicy.isAlphabetLetterFree(
      widget.lessons[index].letter,
      _alphabeticalLessons.map((lesson) => lesson.letter).toList(),
    );
  }

  Future<void> _selectLesson(int index) async {
    if (_checking || index < 0 || index >= widget.lessons.length) return;
    if (widget.grade1Mode &&
        index > 0 &&
        !GameData.isAlphabetMastered(_masteryKeyFor(index - 1))) {
      FandoghiCoach.instruction(
        'اول نشانهٔ قبلی را بنویس تا معلم مهر بزند ✍️',
      );
      return;
    }
    if (_isPaywalledLesson(index)) {
      final allowed = await ensureContentAccess(
        context,
        featureName: 'نشانه «${widget.lessons[index].letter}»',
        isFree: false,
      );
      if (!allowed || !mounted) return;
      _hasFullVersion = await Monetization.hasFullVersion();
      if (!_hasFullVersion || !mounted) return;
    }
    setState(() {
      _lessonIndex = index;
      _strokes.clear();
      _lastResult = null;
    });
    _speakVoiceGuidance();
  }

  void _goToNextAfterPass() {
    final next = _lessonIndex + 1;
    setState(() => _lastResult = null);
    if (next >= widget.lessons.length) {
      Navigator.of(context).pop(true);
      return;
    }
    _selectLesson(next);
  }

  void _startStroke(DragStartDetails details) {
    if (_checking || _lastResult != null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _strokes.add(<Offset>[details.localPosition]);
      _lastResult = null;
    });
  }

  void _updateStroke(DragUpdateDetails details) {
    if (_checking || _lastResult != null || _strokes.isEmpty) return;
    setState(() => _strokes.last.add(details.localPosition));
  }

  void _clearTrace() {
    if (_checking || _lastResult != null || _strokes.isEmpty) return;
    setState(() {
      _strokes.clear();
      _lastResult = null;
    });
    FandoghiCoach.instruction(
      'صفحه تمیز شد! دوباره با آرامش از نقطه سبز شروع کن 🌰',
    );
  }

  void _undoTrace() {
    if (_checking || _lastResult != null || _strokes.isEmpty) return;
    setState(() {
      _strokes.removeLast();
      _lastResult = null;
    });
  }

  /// ═══════════════════════════════════════════════════════════
  /// 👩‍🏫 ارزیابی واقعی و سخت‌گیرانه معلم کلاس اول (Teacher Evaluation)
  /// ═══════════════════════════════════════════════════════════
  Future<void> _checkTrace() async {
    if (_checking || _lastResult != null || _strokes.isEmpty) return;
    if (GameData.isDailyLimitReached) {
      await showPlayLimitDialog(context);
      if (mounted) Navigator.pop(context);
      return;
    }
    final renderObject = _canvasKey.currentContext?.findRenderObject();
    final size =
        renderObject is RenderBox ? renderObject.size : const Size(320, 230);
    setState(() => _checking = true);
    try {
      var result = await _evaluateTrace(size);
      if (!mounted) return;
      GameData.recordAnswer(correct: result.passed, skill: 'alphabet');

      if (result.passed) {
        // تأیید رسمی معلم + مهر صدآفرین + باز شدن حرف بعدی
        final passes = GameData.recordAlphabetPass(_masteryKeyFor(_lessonIndex));
        final unit = LiteracyUnit.forLesson(_lesson.letter, _lesson.word);
        result = _TraceResult(
          score: result.score,
          passed: true,
          masteryCount: passes,
          sentence: unit.sentence,
        );
        GameData.progressMission('alphabet');
        GameData.addCoins(8);
        GameData.addStars(1);
        AudioService.star();
        AudioService.correct();
        AudioService.win();
        if (widget.stageId != null) {
          GameData.completeStage(
            widget.stageId!,
            stageNumber: widget.stageNumber,
          );
        }
        FandoghiCoach.correct(
          'آفرین صدآفرین! حالا این جمله را بخوان: ${unit.sentence}',
        );
        unawaited(AudioService.speak(unit.sentence));
      } else {
        // عدم تایید معلم — باید دوباره تمرین کند
        AudioService.wrong();
        FandoghiCoach.instruction(
          result.failReason.isEmpty
              ? 'هنوز کامل نشد! باید از نقطه سبز شروع کنی و روی خط کرسی بنشینی ✍️'
              : result.failReason,
        );
        unawaited(AudioService.speak(
          result.failReason.isEmpty ? 'هنوز کامل نشد! دوباره از نقطه سبز شروع کن' : result.failReason,
        ));
      }
      if (mounted) {
        setState(() {
          _lastResult = result;
          _checking = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<_TraceResult> _evaluateTrace(Size size) async {
    if (_strokes.isEmpty) {
      return const _TraceResult(
        score: 0.0,
        passed: false,
        failReason: 'هنوز چیزی ننوشتی.',
      );
    }
    final points = <Offset>[];
    for (final stroke in _strokes) {
      for (final p in stroke) {
        points.add(p);
      }
    }
    final startDot = _startDotForLetter(_lesson.letter, size);
    final baselineY = size.height * 0.74;
    final guidePainter = _guideTextPainter(_lesson.letter, size, const Color(0xFF000000));
    final demoPath = HandwritingEval.demoPath(
      letter: _lesson.letter,
      glyphOrigin: _guideTextOffset(size, guidePainter),
      glyphSize: Size(guidePainter.width, guidePainter.height),
    );
    final geometry = HandwritingEval.evaluate(
      letter: _lesson.letter,
      points: points,
      start: startDot,
      baselineY: baselineY,
      demoPath: demoPath,
    );
    if (!geometry.longEnough) {
      return _TraceResult(
        score: geometry.geometryScore,
        passed: false,
        failReason: geometry.failReason,
      );
    }

    final coverage = await _computeGuideCoverage(size, points);
    var score = (coverage * 0.55) + (geometry.geometryScore * 0.45);
    if (!geometry.startedAtDot) {
      score = math.min(score, 0.44);
    }
    final passed = coverage >= 0.48 && geometry.passed;
    return _TraceResult(
      score: score,
      passed: passed,
      failReason: passed
          ? ''
          : (geometry.failReason.isNotEmpty
              ? geometry.failReason
              : 'دقیقاً روی خط کم‌رنگ نشانه بکش.'),
      masteryCount: GameData.alphabetPassCount(_masteryKeyFor(_lessonIndex)),
    );
  }

  Future<double> _computeGuideCoverage(Size size, List<Offset> points) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final painter = _guideTextPainter(
      _lesson.letter,
      size,
      const Color(0xFF000000),
    );
    painter.paint(canvas, _guideTextOffset(size, painter));
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return 0;

      var hits = 0;
      for (final point in points) {
        final x = point.dx.round();
        final y = point.dy.round();
        var hit = false;
        for (var dy = -5; dy <= 5 && !hit; dy += 2) {
          for (var dx = -5; dx <= 5; dx += 2) {
            final sampleX = x + dx;
            final sampleY = y + dy;
            if (sampleX < 0 ||
                sampleY < 0 ||
                sampleX >= image.width ||
                sampleY >= image.height) {
              continue;
            }
            final alphaIndex = (sampleY * image.width + sampleX) * 4 + 3;
            if (data.getUint8(alphaIndex) > 8) {
              hit = true;
              break;
            }
          }
        }
        if (hit) hits++;
      }
      return hits / points.length;
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFCF4),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                key: _canvasKey,
                color: const Color(0xFFFFFCF4),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _startStroke,
                  onPanUpdate: _updateStroke,
                  child: AnimatedBuilder(
                    animation: _demoController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _TracePainter(
                          letter: _lesson.letter,
                          strokes: _strokes,
                          demoProgress: _showMagicDemo ? _demoController.value : 0.0,
                        ),
                        child: const SizedBox.expand(),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _traceTopBar(),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _traceBottomBar(),
            ),
            // اورلی ارزیابی دقیق معلم با قفل حرف بعدی
            if (_lastResult != null)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.4),
                  alignment: Alignment.center,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    child: HandwritingScoreOverlay(
                      score: _lastResult!.score,
                      letter: _lesson.letter,
                      passed: _lastResult!.passed,
                      failReason: _lastResult!.failReason,
                      masteryCount: _lastResult!.masteryCount,
                      sentence: _lastResult!.sentence,
                      onRetry: () => setState(() {
                        _strokes.clear();
                        _lastResult = null;
                      }),
                      onShowGuide: () {
                        setState(() {
                          _strokes.clear();
                          _lastResult = null;
                        });
                        _playMagicPenDemo();
                      },
                      onNext: _lastResult!.passed ? _goToNextAfterPass : null,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 65,
              left: 12,
              child: _letterPreview(),
            ),
            if (_lastResult != null && _lastResult!.passed)
              const Positioned.fill(
                child: IgnorePointer(
                  child: ParticleCelebration(trigger: true, particleCount: 45),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _traceTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'برگشت',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: 28),
            color: AppColors.primaryDark,
          ),
          const Spacer(),
          Text(
            'بنویس: «${_lesson.letter}»',
            style: AppFonts.balooBhaijaan2(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          // دکمه قلم جادویی
          IconButton(
            tooltip: 'نشانم بده (قلم جادویی)',
            onPressed: _playMagicPenDemo,
            icon: const Icon(Icons.auto_awesome_rounded, color: Colors.orange, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _letterPreview() {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        _lesson.letter,
        style: AppFonts.vazirmatn(
          color: AppColors.primary,
          fontSize: 40,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }

  Widget _traceBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            tooltip: 'برگرداندن آخرین خط',
            onPressed: _strokes.isEmpty || _checking ? null : _undoTrace,
            icon: const Icon(Icons.undo_rounded, size: 22),
          ),
          const SizedBox(width: 6),
          IconButton.filledTonal(
            tooltip: 'پاک کردن همه',
            onPressed: _strokes.isEmpty || _checking ? null : _clearTrace,
            icon: const Icon(Icons.delete_outline_rounded, size: 22),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: _strokes.isEmpty || _checking || _lastResult != null ? null : _checkTrace,
            icon: const Icon(Icons.verified_rounded, size: 20),
            label: Text(_checking ? 'در حال بررسی معلم…' : 'تأیید معلم ✍️'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              textStyle: AppFonts.balooBhaijaan2(
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── مدل‌های داده الفبایی ───────────────────────────

class _Grade1Bundle {
  final String shortTitle;
  final String title;
  final String lettersPreview;
  final Color color;
  final List<_LetterLesson> lessons;
  final List<String> createdWords;

  const _Grade1Bundle({
    required this.shortTitle,
    required this.title,
    required this.lettersPreview,
    required this.color,
    required this.lessons,
    required this.createdWords,
  });
}

class _LetterLesson {
  final String letter;
  final String word;
  final String emoji;
  final List<String> allographs;
  final List<String> allographNames;
  final List<String> allographWords;

  const _LetterLesson(
    this.letter,
    this.word,
    this.emoji, {
    this.allographs = const ['اول', 'وسط', 'آخر'],
    this.allographNames = const ['اول', 'وسط', 'آخر'],
    this.allographWords = const ['', '', ''],
  });
}

class _TraceResult {
  final double score;
  final bool passed;
  final String failReason;
  final int masteryCount;
  final String sentence;

  const _TraceResult({
    required this.score,
    required this.passed,
    this.failReason = '',
    this.masteryCount = 0,
    this.sentence = '',
  });
}

TextPainter _guideTextPainter(String letter, Size size, Color color) {
  return TextPainter(
    text: TextSpan(
      text: letter,
      style: AppFonts.vazirmatn(
        color: color,
        fontSize: math.min(size.width * 0.58, size.height * 0.75).toDouble(),
        fontWeight: FontWeight.w900,
      ),
    ),
    textDirection: TextDirection.rtl,
  )..layout();
}

Offset _guideTextOffset(Size size, TextPainter painter) {
  return Offset(
    (size.width - painter.width) / 2,
    (size.height - painter.height) * 0.42,
  );
}

Offset _startDotForLetter(String letter, Size size) {
  final guidePainter = _guideTextPainter(letter, size, const Color(0xFF000000));
  final offset = _guideTextOffset(size, guidePainter);
  return HandwritingEval.startDot(
    letter: letter,
    glyphOrigin: offset,
    glyphSize: Size(guidePainter.width, guidePainter.height),
  );
}

class _TracePainter extends CustomPainter {
  final String letter;
  final List<List<Offset>> strokes;
  final double demoProgress;

  const _TracePainter({
    required this.letter,
    required this.strokes,
    this.demoProgress = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // دفتر مشق سه‌خطی اول دبستان: خط بالا، میان، کرسی.
    final topY = size.height * 0.28;
    final midY = size.height * 0.51;
    final baselineY = size.height * 0.74;
    void drawRule(double y, Color color, double width) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = width
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(size.width * 0.08, y), Offset(size.width * 0.92, y), paint);
    }

    drawRule(topY, const Color(0xFFE57373).withOpacity(0.45), 1.4);
    drawRule(midY, const Color(0xFF90A4AE).withOpacity(0.35), 1.2);
    drawRule(baselineY, const Color(0xFF1565C0).withOpacity(0.55), 2.6);

    final labelPainter = TextPainter(
      text: const TextSpan(
        text: 'خط کرسی',
        style: TextStyle(
          color: Color(0xFF1565C0),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    labelPainter.paint(canvas, Offset(size.width * 0.1, baselineY + 4));

    // راهنمای کم‌رنگ نشانه
    final guidePainter = _guideTextPainter(
      letter,
      size,
      AppColors.primary.withOpacity(0.16),
    );
    final offset = _guideTextOffset(size, guidePainter);
    guidePainter.paint(canvas, offset);

    // نقطه شروع سبز تپنده (Start Dot)
    final glyphSize = Size(guidePainter.width, guidePainter.height);
    final startDotPos = HandwritingEval.startDot(
      letter: letter,
      glyphOrigin: offset,
      glyphSize: glyphSize,
    );

    // امواج نورانی رادار نقطه سبز
    final wavePaint = Paint()
      ..color = const Color(0xFF2ECC71).withOpacity(0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(startDotPos, 12, wavePaint);

    final startDotPaint = Paint()
      ..color = const Color(0xFF2ECC71)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startDotPos, 6.5, startDotPaint);

    // رسم انیمیشن قلم جادویی روی مسیر همان نشانه
    if (demoProgress > 0.0) {
      final demoPath = HandwritingEval.demoPath(
        letter: letter,
        glyphOrigin: offset,
        glyphSize: glyphSize,
      );
      final demoPos = HandwritingEval.lerpPath(demoPath, demoProgress);

      final penPaint = Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.fill;
      canvas.drawCircle(demoPos, 10, penPaint);

      final sparkPaint = Paint()
        ..color = Colors.orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(demoPos, 16, sparkPaint);
    }

    // خطوطی که کودک کشیده
    final strokePaint = Paint()
      ..color = AppColors.primaryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 4.0, strokePaint..style = PaintingStyle.fill);
        strokePaint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _TracePainter oldDelegate) => true;
}

// ─────────────────────────── بسته‌های کتاب فارسی اول دبستان ───────────────────────────

const List<_Grade1Bundle> _grade1Bundles = [
  // بسته ۱
  _Grade1Bundle(
    shortTitle: 'بسته ۱ (درس ۱ و ۲)',
    title: 'بسته ۱: نشانه‌های پایه',
    lettersPreview: 'آ ا • بـ ب • اَ َ • د',
    color: Color(0xFFE74C3C),
    lessons: [
      _LetterLesson('آ ا', 'آب', '💧', allographs: ['آ', 'ا'], allographNames: ['اول', 'غیر اول'], allographWords: ['آب', 'بابا']),
      _LetterLesson('ب', 'بابا', '👨', allographs: ['بـ', 'ـبـ', 'ـب', 'ب'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['باران', 'ابر', 'سیب', 'آب']),
      _LetterLesson('اَ َ', 'انار', '🍎', allographs: ['اَ', 'ـَ'], allographNames: ['اول', 'غیر اول'], allographWords: ['انار', 'دست']),
      _LetterLesson('د', 'دست', '✋', allographs: ['د', 'ـد'], allographNames: ['تنها', 'چسبان'], allographWords: ['داس', 'باد']),
    ],
    createdWords: ['آب 💧', 'بابا 👨', 'باد 💨', 'داد', 'آباد'],
  ),
  // بسته ۲
  _Grade1Bundle(
    shortTitle: 'بسته ۲ (درس ۳ و ۴)',
    title: 'بسته ۲: واژه‌های مهر و خانه',
    lettersPreview: 'مـ م • سـ س • او و • تـ ت',
    color: Color(0xFFE67E22),
    lessons: [
      _LetterLesson('م', 'مادر', '👩', allographs: ['مـ', 'ـمـ', 'ـم', 'م'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['مادر', 'نمد', 'پرچم', 'بادام']),
      _LetterLesson('س', 'سیب', '🍏', allographs: ['سـ', 'ـسـ', 'ـس', 'س'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['سیب', 'پسته', 'نرگس', 'داس']),
      _LetterLesson('او و', 'توت', '🍓', allographs: ['او', 'و'], allographNames: ['اول', 'غیر اول'], allographWords: ['او', 'توت']),
      _LetterLesson('ت', 'تاب', '🪑', allographs: ['تـ', 'ـتـ', 'ـت', 'ت'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['تاب', 'دفتر', 'دست', 'سوت']),
    ],
    createdWords: ['مادر 👩', 'توت 🍓', 'دوست 🤝', 'دست ✋', 'سوت 📢'],
  ),
  // بسته ۳
  _Grade1Bundle(
    shortTitle: 'بسته ۳ (درس ۵ و ۶)',
    title: 'بسته ۳: ایران و طبیعت',
    lettersPreview: 'ر • نـ ن • ایـ یـ ی ای • ز',
    color: Color(0xFF27AE60),
    lessons: [
      _LetterLesson('ر', 'رنگ', '🎨', allographs: ['ر', 'ـر'], allographNames: ['تنها', 'چسبان'], allographWords: ['رنگ', 'ابر']),
      _LetterLesson('ن', 'نان', '🍞', allographs: ['نـ', 'ـنـ', 'ـن', 'ن'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['نان', 'قند', 'دامن', 'باران']),
      _LetterLesson('ایـ ی', 'ایران', '🇮🇷', allographs: ['ایـ', 'ـیـ', 'ـی', 'ای'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ایران', 'سیب', 'آبی', 'سینی']),
      _LetterLesson('ز', 'زرد', '💛', allographs: ['ز', 'ـز'], allographNames: ['تنها', 'چسبان'], allographWords: ['زرد', 'سبز']),
    ],
    createdWords: ['باران 🌧️', 'ایران 🇮🇷', 'سبز 🟢', 'نان 🍞', 'زرد 💛'],
  ),
  // بسته ۴
  _Grade1Bundle(
    shortTitle: 'بسته ۴ (درس ۷ و ۸)',
    title: 'بسته ۴: آسمان و زیبایی',
    lettersPreview: 'اِ ِ ـه ه • شـ ش • یـ ی • اُ ُ',
    color: Color(0xFF2980B9),
    lessons: [
      _LetterLesson('اِ ِ ـه ه', 'استخر', '🏊', allographs: ['اِ', 'ـِ', 'ـه', 'ه'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['امروز', 'نرده', 'نامه', 'کوه']),
      _LetterLesson('ش', 'شیر', '🦁', allographs: ['شـ', 'ـشـ', 'ـش', 'ش'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['شیر', 'گوشت', 'آتش', 'کفش']),
      _LetterLesson('ی', 'یاس', '🌸', allographs: ['یـ', 'ـیـ', 'ـی', 'ی'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['یاس', 'سایه', 'چای', 'موی']),
      _LetterLesson('اُ ُ', 'اردک', '🦆', allographs: ['اُ', 'ـُ'], allographNames: ['اول', 'غیر اول'], allographWords: ['اردک', 'بلبل']),
    ],
    createdWords: ['شیر 🦁', 'یاس 🌸', 'اردک 🦆', 'ستاره ⭐', 'دریا 🌊'],
  ),
  // بسته ۵
  _Grade1Bundle(
    shortTitle: 'بسته ۵ (درس ۹ و ۱۰)',
    title: 'بسته ۵: بازی و پویا بودن',
    lettersPreview: 'کـ ک • و • پـ پ • گـ گ',
    color: Color(0xFF8E44AD),
    lessons: [
      _LetterLesson('ک', 'کفش', '👟', allographs: ['کـ', 'ـکـ', 'ـک', 'ک'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['کفش', 'شکلات', 'نمک', 'پاک']),
      _LetterLesson('و', 'ورزش', '⚽', allographs: ['و', 'ـو'], allographNames: ['تنها', 'چسبان'], allographWords: ['ورزش', 'گاو']),
      _LetterLesson('پ', 'پا', '🦶', allographs: ['پـ', 'ـپـ', 'ـپ', 'پ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['پا', 'سوپ', 'توپ', 'چپ']),
      _LetterLesson('گ', 'گل', '🌷', allographs: ['گـ', 'ـگـ', 'ـگ', 'گ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['گل', 'نرگس', 'سگ', 'برگ']),
    ],
    createdWords: ['کفش 👟', 'ورزش ⚽', 'پا 🦶', 'گل 🌷', 'کودک 👶'],
  ),
  // بسته ۶
  _Grade1Bundle(
    shortTitle: 'بسته ۶ (درس ۱۱ و ۱۲)',
    title: 'بسته ۶: جنگل و حیوانات',
    lettersPreview: 'فـ ف • خـ خ • قـ ق • لـ ل',
    color: Color(0xFF16A085),
    lessons: [
      _LetterLesson('ف', 'فیل', '🐘', allographs: ['فـ', 'ـفـ', 'ـف', 'ف'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['فیل', 'دفتر', 'برف', 'سفید']),
      _LetterLesson('خ', 'خرس', '🐻', allographs: ['خـ', 'ـخـ', 'ـخ', 'خ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['خرس', 'درخت', 'میخ', 'کاخ']),
      _LetterLesson('ق', 'قاشق', '🥄', allographs: ['قـ', 'ـقـ', 'ـق', 'ق'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['قاشق', 'سقف', 'بوق', 'اتاق']),
      _LetterLesson('ل', 'لب', '👄', allographs: ['لـ', 'ـلـ', 'ـل', 'ل'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['لب', 'بلبل', 'فیل', 'گل']),
    ],
    createdWords: ['فیل 🐘', 'خرس 🐻', 'قاشق 🥄', 'بلبل 🐦', 'برف ❄️'],
  ),
  // بسته ۷
  _Grade1Bundle(
    shortTitle: 'بسته ۷ (درس ۱۳ و ۱۴)',
    title: 'بسته ۷: پایان نشانه‌های ۱',
    lettersPreview: 'جـ ج • خوا • چـ چ • هـ • ژ',
    color: Color(0xFFD35400),
    lessons: [
      _LetterLesson('ج', 'جوجه', '🐥', allographs: ['جـ', 'ـجـ', 'ـج', 'ج'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['جوجه', 'مسجد', 'پنج', 'کاج']),
      _LetterLesson('خوا', 'خواب', '😴', allographs: ['خوا', 'ـخوا'], allographNames: ['اول', 'غیر اول'], allographWords: ['خواب', 'خواهر']),
      _LetterLesson('چ', 'چتر', '☂️', allographs: ['چـ', 'ـچـ', 'ـچ', 'چ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['چتر', 'قیچی', 'هیچ', 'کوچ']),
      _LetterLesson('هـ', 'هواپیما', '✈️', allographs: ['هـ', 'ـهـ', 'ـه', 'ه'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['هوا', 'بهار', 'نامه', 'ماه']),
      _LetterLesson('ژ', 'ژاله', '💧', allographs: ['ژ', 'ـژ'], allographNames: ['تنها', 'چسبان'], allographWords: ['ژاله', 'مژده']),
    ],
    createdWords: ['جوجه 🐥', 'خورشید ☀️', 'چتر ☂️', 'هواپیما ✈️', 'ژاله 💧'],
  ),
  // بسته ۸ (نشانه‌های ۲)
  _Grade1Bundle(
    shortTitle: 'بسته ۸ (نشانه‌های ۲)',
    title: 'بسته ۸: نشانه‌های تکمیلی ۲',
    lettersPreview: 'ص • ذ • ع • ث • ح • ض • ط • غ • ظ',
    color: Color(0xFF2C3E50),
    lessons: [
      _LetterLesson('ص', 'صابون', '🧼', allographs: ['صـ', 'ـصـ', 'ـص', 'ص'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['صابون', 'تصویر', 'شخص', 'قرص']),
      _LetterLesson('ذ', 'ذرت', '🌽', allographs: ['ذ', 'ـذ'], allographNames: ['تنها', 'چسبان'], allographWords: ['ذرت', 'کاغذ']),
      _LetterLesson('ع', 'عسل', '🍯', allographs: ['عـ', 'ـعـ', 'ـع', 'ع'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['عسل', 'جعبه', 'مربع', 'شروع']),
      _LetterLesson('ث', 'ثانیه', '⏱️', allographs: ['ثـ', 'ـثـ', 'ـث', 'ث'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ثانیه', 'مثلث', 'کثیف', 'ارث']),
      _LetterLesson('ح', 'حباب', '🫧', allographs: ['حـ', 'ـحـ', 'ـح', 'ح'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['حباب', 'صحرا', 'صبح', 'نوح']),
      _LetterLesson('ض', 'ضبط', '🎙️', allographs: ['ضـ', 'ـضـ', 'ـض', 'ض'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ضربه', 'حاضر', 'مریض', 'حوض']),
      _LetterLesson('ط', 'طبل', '🥁', allographs: ['طـ', 'ـطـ', 'ـط', 'ط'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['طبل', 'طوطی', 'طبل', 'طوطی']),
      _LetterLesson('غ', 'غاز', '🪿', allographs: ['غـ', 'ـغـ', 'ـغ', 'غ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['غاز', 'چراغ', 'جیغ', 'مرغ']),
      _LetterLesson('ظ', 'ظرف', '🥣', allographs: ['ظـ', 'ـظـ', 'ـظ', 'ظ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ظرف', 'ناظم', 'ظرف', 'ناظم']),
    ],
    createdWords: ['صابون 🧼', 'عسل 🍯', 'حباب 🫧', 'طبل 🥁', 'غاز 🪿', 'ظرف 🥣'],
  ),
];

/// چیدمان سنتی الفبایی
const _alphabeticalLessons = <_LetterLesson>[
  _LetterLesson('آ', 'آب', '💧', allographs: ['آ', 'ا'], allographNames: ['اول', 'غیر اول'], allographWords: ['آب', 'بابا']),
  _LetterLesson('ا', 'ابر', '☁️', allographs: ['اَ', 'ـَ'], allographNames: ['اول', 'غیر اول'], allographWords: ['ابر', 'سبز']),
  _LetterLesson('ب', 'بابا', '👨', allographs: ['بـ', 'ـبـ', 'ـب', 'ب'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['باران', 'ابر', 'سیب', 'آب']),
  _LetterLesson('پ', 'پا', '🦶', allographs: ['پـ', 'ـپـ', 'ـپ', 'پ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['پا', 'سوپ', 'توپ', 'چپ']),
  _LetterLesson('ت', 'توت', '🍓', allographs: ['تـ', 'ـتـ', 'ـت', 'ت'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['توت', 'دفتر', 'دست', 'سوت']),
  _LetterLesson('ث', 'ثانیه', '⏱️', allographs: ['ثـ', 'ـثـ', 'ـث', 'ث'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ثانیه', 'مثلث', 'کثیف', 'ارث']),
  _LetterLesson('ج', 'جوجه', '🐥', allographs: ['جـ', 'ـجـ', 'ـج', 'ج'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['جوجه', 'مسجد', 'پنج', 'کاج']),
  _LetterLesson('چ', 'چتر', '☂️', allographs: ['چـ', 'ـچـ', 'ـچ', 'چ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['چتر', 'قیچی', 'هیچ', 'کوچ']),
  _LetterLesson('ح', 'حباب', '🫧', allographs: ['حـ', 'ـحـ', 'ـح', 'ح'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['حباب', 'صحرا', 'صبح', 'نوح']),
  _LetterLesson('خ', 'خرس', '🐻', allographs: ['خـ', 'ـخـ', 'ـخ', 'خ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['خرس', 'درخت', 'میخ', 'کاخ']),
  _LetterLesson('د', 'دست', '✋', allographs: ['د', 'ـد'], allographNames: ['تنها', 'چسبان'], allographWords: ['داس', 'باد']),
  _LetterLesson('ذ', 'ذرت', '🌽', allographs: ['ذ', 'ـذ'], allographNames: ['تنها', 'چسبان'], allographWords: ['ذرت', 'کاغذ']),
  _LetterLesson('ر', 'رنگ', '🎨', allographs: ['ر', 'ـر'], allographNames: ['تنها', 'چسبان'], allographWords: ['رنگ', 'ابر']),
  _LetterLesson('ز', 'زرد', '💛', allographs: ['ز', 'ـز'], allographNames: ['تنها', 'چسبان'], allographWords: ['زرد', 'سبز']),
  _LetterLesson('ژ', 'ژله', '🍮', allographs: ['ژ', 'ـژ'], allographNames: ['تنها', 'چسبان'], allographWords: ['ژاله', 'مژده']),
  _LetterLesson('س', 'سیب', '🍎', allographs: ['سـ', 'ـسـ', 'ـس', 'س'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['سیب', 'پسته', 'نرگس', 'داس']),
  _LetterLesson('ش', 'شیر', '🦁', allographs: ['شـ', 'ـشـ', 'ـش', 'ش'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['شیر', 'گوشت', 'آتش', 'کفش']),
  _LetterLesson('ص', 'صابون', '🧼', allographs: ['صـ', 'ـصـ', 'ـص', 'ص'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['صابون', 'تصویر', 'شخص', 'قرص']),
  _LetterLesson('ض', 'ضبط', '🎙️', allographs: ['ضـ', 'ـضـ', 'ـض', 'ض'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ضربه', 'حاضر', 'مریض', 'حوض']),
  _LetterLesson('ط', 'طبل', '🥁', allographs: ['طـ', 'ـطـ', 'ـط', 'ط'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['طبل', 'طوطی', 'فقط', 'خط']),
  _LetterLesson('ظ', 'ظرف', '🥣', allographs: ['ظـ', 'ـظـ', 'ـظ', 'ظ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['ظرف', 'ناظم', 'حفظ', 'لفظ']),
  _LetterLesson('ع', 'عسل', '🍯', allographs: ['عـ', 'ـعـ', 'ـع', 'ع'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['عسل', 'جعبه', 'مربع', 'شروع']),
  _LetterLesson('غ', 'غاز', '🪿', allographs: ['غـ', 'ـغـ', 'ـغ', 'غ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['غاز', 'چراغ', 'جیغ', 'مرغ']),
  _LetterLesson('ف', 'فیل', '🐘', allographs: ['فـ', 'ـفـ', 'ـف', 'ف'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['فیل', 'دفتر', 'برف', 'سفید']),
  _LetterLesson('ق', 'قاشق', '🥄', allographs: ['قـ', 'ـقـ', 'ـق', 'ق'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['قاشق', 'سقف', 'بوق', 'اتاق']),
  _LetterLesson('ک', 'کفش', '👟', allographs: ['کـ', 'ـکـ', 'ـک', 'ک'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['کفش', 'شکلات', 'نمک', 'پاک']),
  _LetterLesson('گ', 'گل', '🌷', allographs: ['گـ', 'ـگـ', 'ـگ', 'گ'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['گل', 'نرگس', 'سگ', 'برگ']),
  _LetterLesson('ل', 'لب', '👄', allographs: ['لـ', 'ـلـ', 'ـل', 'ل'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['لب', 'بلبل', 'فیل', 'گل']),
  _LetterLesson('م', 'ماه', '🌙', allographs: ['مـ', 'ـمـ', 'ـم', 'م'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['مادر', 'نمد', 'پرچم', 'بادام']),
  _LetterLesson('ن', 'نان', '🍞', allographs: ['نـ', 'ـنـ', 'ـن', 'ن'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['نان', 'قند', 'دامن', 'باران']),
  _LetterLesson('و', 'وان', '🛁', allographs: ['و', 'ـو'], allographNames: ['تنها', 'چسبان'], allographWords: ['ورزش', 'گاو']),
  _LetterLesson('ه', 'هلو', '🍑', allographs: ['هـ', 'ـهـ', 'ـه', 'ه'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['هوا', 'بهار', 'نامه', 'ماه']),
  _LetterLesson('ی', 'یخ', '🧊', allographs: ['یـ', 'ـیـ', 'ـی', 'ی'], allographNames: ['اول', 'وسط', 'آخر چسبان', 'تنها'], allographWords: ['یاس', 'سایه', 'چای', 'موی']),
];
