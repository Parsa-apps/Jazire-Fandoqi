import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:just_audio/just_audio.dart';

import '../../app/app_colors.dart';
import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/story_audio_service.dart';
import '../../core/listening_mark.dart';
import '../../core/fandoghi_coach.dart';
import '../../core/fandoghi_models.dart';
import '../../core/game_data.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/learning_content/children_stories_data.dart';
import '../../core/logger_service.dart';
import '../../shared/widgets/child_touch_target.dart';
import '../../shared/widgets/particle_celebration.dart';
import '../../shared/widgets/star_field.dart';
import 'cinematic_story_catalog.dart';
import 'cinematic_story_player.dart';
import 'widgets/story_page_illustration.dart';
import 'widgets/story_quiz_modal.dart';

/// ═══════════════════════════════════════════════════════════════
/// 📖 STORY READER SCREEN — کتابخوان مصور و تعاملی کودکان (نسخه پیشرفته)
/// متن صفحه ساکن و یکدست است (بدون هایلایت متحرک/انتخاب کلمه‌به‌کلمه) تا
/// تمرکز کودک روی شنیدن روایت بماند؛ حالت قصه شب، پخش خودکار و مسابقه پابرجاست.
/// ═══════════════════════════════════════════════════════════════
/// Original story routes and entitlement gates remain unchanged.
/// The 24 children's stories start with their bundled cinematic video.
/// Decodable stories and a playback-error fallback keep the existing reader.
class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({super.key, required this.story});
  final ChildrenStory story;

  @override
  State<StoryReaderScreen> createState() => _StoryExperienceState();
}

class _StoryExperienceState extends State<StoryReaderScreen> {
  bool _fallback = false;

  @override
  Widget build(BuildContext context) {
    if (!_fallback && CinematicStoryCatalog.assetFor(widget.story.id) != null) {
      return CinematicStoryPlayer(
        story: widget.story,
        onAudioFallback: () => setState(() => _fallback = true),
      );
    }
    return _AudioStoryReaderScreen(story: widget.story);
  }
}

class _AudioStoryReaderScreen extends StatefulWidget {
  final ChildrenStory story;

  const _AudioStoryReaderScreen({required this.story});

  @override
  State<_AudioStoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<_AudioStoryReaderScreen> {
  late final PageController _pageController;
  int _currentPageIndex = 0;
  bool _isSpeaking = false;
  bool _isAutoPlaying = false;
  bool _isBedtimeMode = false;
  bool _celebrating = false;

  Timer? _autoPlayTimer;
  StreamSubscription<PlayerState>? _playerStateSub;

  /// کلمات طلایی‌ای که در این نشست جایزه‌شان گرفته شده (جلوگیری از سکه تکراری).
  final Set<String> _awardedWords = <String>{};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    FandoghiCoach.enablePersistentPresence();

    final mark = ListeningMark.current;
    final resume = mark != null && mark.route == '/story/${widget.story.id}';
    final savedPage = resume ? mark.page : GameData.lastStoryPage;
    final savedStory = resume ? widget.story.id : GameData.lastStoryId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (savedStory == widget.story.id &&
          savedPage > 0 &&
          savedPage < widget.story.pages.length) {
        _currentPageIndex = savedPage;
        _pageController.jumpToPage(savedPage);
      }
      _playPageAudio(_currentPageIndex);
    });
  }

  @override
  void dispose() {
    _cleanupAudio();
    _pageController.dispose();
    StoryAudioService.stop();
    FandoghiCoach.clear();
    super.dispose();
  }

  ListeningSession? _session;
  StreamSubscription<Duration>? _progress;
  int _audioRequest = 0;
  bool _paused = false;
  void _cleanupAudio() {
    _audioRequest++;
    _progress?.cancel();
    _progress = null;
    _session?.flush();
    _session = null;
    _paused = false;
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
    _playerStateSub?.cancel();
    _playerStateSub = null;
  }

  bool get _isLastPage => _currentPageIndex == widget.story.pages.length - 1;

  Future<void> _playPageAudio(int pageIndex) async {
    _cleanupAudio();
    if (pageIndex < 0 || pageIndex >= widget.story.pages.length) return;

    final request = _audioRequest;
    final page = widget.story.pages[pageIndex];

    setState(() => _isSpeaking = true);

    // ۱. پخش فایل صوتی اختصاصی و باکیفیت داستان.
    // متن صفحه به‌صورت ساکن و یکدست نمایش داده می‌شود؛ دیگر هیچ هایلایت
    // خط‌به‌خط یا کلمه‌به‌کلمه‌ای هماهنگ با صدا روی متن حرکت نمی‌کند تا
    // تمرکز کودک روی شنیدن روایت بماند.
    final session =
        ListeningSession('/story/${widget.story.id}', page: pageIndex);
    _session = session;
    final loadedDuration = await StoryAudioService.playPreRecordedOnly(
      widget.story.id,
      page.pageNumber,
      startAt: session.start,
    );

    if (!mounted || request != _audioRequest) return;
    if (loadedDuration != null) {
      _progress = StoryAudioService.positionStream.listen((pos) {
        if (mounted &&
            request == _audioRequest &&
            _isSpeaking &&
            StoryAudioService.isPlayingPreRecorded) session.update(pos);
      });
      // فقط برای اطلاع از اتمام پخش (پخش خودکار صفحه بعد) مشترک می‌شویم؛
      // موقعیت لحظه‌ای صدا دیگر روی متن بازتاب داده نمی‌شود.
      _playerStateSub = StoryAudioService.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.processingState == ProcessingState.completed) {
          session.finish();
          setState(() => _isSpeaking = false);
          if (_isAutoPlaying && !_isLastPage) {
            _autoPlayTimer?.cancel();
            _autoPlayTimer = Timer(const Duration(milliseconds: 1400), () {
              if (mounted && _isAutoPlaying) _goToNextPage();
            });
          }
        }
      });
    } else {
      // ۲. در صورت نبود فایل صوتی -> خوانش یک‌جای متن کامل صفحه با TTS،
      // بدون حلقهٔ خط/کلمه و بدون هیچ تغییر رنگ متحرکی روی متن.
      try {
        unawaited(AudioService.speak(page.text));
        final wordCount =
            page.text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
        final estimatedSeconds = (wordCount / 2.2).ceil() + 1;
        await Future<void>.delayed(
          Duration(seconds: estimatedSeconds),
        );
      } catch (_) {}

      if (mounted && request == _audioRequest && _isSpeaking) {
        setState(() => _isSpeaking = false);
        if (_isAutoPlaying && !_isLastPage) {
          _autoPlayTimer?.cancel();
          _autoPlayTimer = Timer(const Duration(seconds: 2), () {
            if (mounted && _isAutoPlaying) _goToNextPage();
          });
        }
      }
    }
  }

  void _toggleAudioPlayback() {
    HapticFeedback.lightImpact();
    if (_isSpeaking) {
      if (StoryAudioService.isPlayingPreRecorded) {
        _session?.flush();
        _paused = true;
        unawaited(StoryAudioService.pause());
      } else {
        unawaited(StoryAudioService.stop());
        _cleanupAudio();
      }
      setState(() => _isSpeaking = false);
    } else if (_paused && StoryAudioService.isPlayingPreRecorded) {
      _paused = false;
      setState(() => _isSpeaking = true);
      unawaited(StoryAudioService.resume());
    } else {
      _playPageAudio(_currentPageIndex);
    }
  }

  void _toggleAutoPlay() {
    HapticFeedback.lightImpact();
    setState(() {
      _isAutoPlaying = !_isAutoPlaying;
    });
    if (_isAutoPlaying) {
      _playPageAudio(_currentPageIndex);
    } else {
      _cleanupAudio();
      StoryAudioService.stop();
      setState(() => _isSpeaking = false);
    }
  }

  void _toggleBedtimeMode() {
    HapticFeedback.lightImpact();
    setState(() {
      _isBedtimeMode = !_isBedtimeMode;
    });
    if (_isBedtimeMode) {
      FandoghiCoach.say(
        'حالت قصه شب فعال شد 🌙 آرام باش و با خیال راحت قصه رو گوش کن...',
        mood: FandoghiMood.happy,
        duration: const Duration(seconds: 4),
      );
    }
  }

  void _goToNextPage() {
    HapticFeedback.lightImpact();
    AudioService.page();
    if (_currentPageIndex < widget.story.pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _goToPrevPage() {
    HapticFeedback.lightImpact();
    AudioService.page();
    if (_currentPageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _awardGoldenWord(StoryVocabularyWord word) {
    HapticFeedback.selectionClick();
    AudioService.speak('${word.word}. ${word.meaning}');
    final key = '${widget.story.id}:${word.word}';
    if (_awardedWords.add(key)) {
      GameData.addCoins(1);
      AudioService.coin();
    }
    _showWordModal(word);
  }

  void _showWordModal(StoryVocabularyWord word) {
    HapticFeedback.selectionClick();

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF28234E),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.amberAccent, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(word.emoji, style: const TextStyle(fontSize: 54))
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .scale(
                    begin: const Offset(0.95, 0.95),
                    end: const Offset(1.1, 1.1),
                    duration: 900.ms,
                  ),
              const SizedBox(height: 12),
              Text(
                'کلمه طلایی: ${word.word}',
                style: AppFonts.vazirmatn(
                  color: Colors.amberAccent,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                word.meaning,
                textAlign: TextAlign.center,
                style: AppFonts.vazirmatn(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monetization_on_rounded,
                        color: Colors.amber, size: 18),
                    SizedBox(width: 6),
                    Text(
                      '+۱ سکه جایزه یادگیری کلمه!',
                      style: TextStyle(
                        color: Colors.amberAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black87,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'یاد گرفتم ✨',
                  style: AppFonts.vazirmatn(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _completeStoryAndStartQuiz() {
    HapticFeedback.mediumImpact();
    StoryAudioService.stop();
    _cleanupAudio();

    final isNew = GameData.markStoryCompleted(widget.story.id);
    GameData.recordAnswer(correct: true, skill: 'vocab');

    LoggerService.event(
      event: 'story_completed',
      properties: {
        'story_id': widget.story.id,
        'story_title': widget.story.title,
        'is_first_time': isNew,
        'page_index': _currentPageIndex,
        'reading_time': widget.story.readingTime,
      },
    );

    if (isNew) {
      AudioService.win();
      setState(() => _celebrating = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _celebrating = false);
      });
    }

    StoryQuizModal.show(context, widget.story);
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    final isFav = GameData.isStoryFavorite(story.id);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _isBedtimeMode ? AppGradients.nightSky : story.gradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              if (_isBedtimeMode)
                const Positioned.fill(
                  child: IgnorePointer(child: StarFieldBackground()),
                ),
              Column(
                children: [
                  _buildTopHeader(isFav),
                  _buildProgressBar(),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: story.pages.length,
                      onPageChanged: (index) {
                        setState(() => _currentPageIndex = index);
                        GameData.saveStoryProgress(widget.story.id, index);
                        _cleanupAudio();
                        StoryAudioService.stop();
                        _playPageAudio(index);
                      },
                      itemBuilder: (context, index) {
                        final page = story.pages[index];
                        return _buildPageCard(page);
                      },
                    ),
                  ),
                  _buildBottomNavBar(),
                ],
              ),
              if (_celebrating)
                const Positioned.fill(
                  child: ParticleCelebration(trigger: true, particleCount: 60),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(bool isFav) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          ChildTouchTarget(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white24),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.story.coverEmoji} ${widget.story.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.vazirmatn(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'صفحه ${PersianDigits.toFa(_currentPageIndex + 1)} از ${PersianDigits.toFa(widget.story.pages.length)} • ${_isBedtimeMode ? "حالت قصه شب 🌙" : widget.story.categoryLabel}',
                  style: TextStyle(
                    color: _isBedtimeMode ? Colors.amberAccent : Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _toggleBedtimeMode,
            child: Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isBedtimeMode
                    ? Colors.amber.withOpacity(0.3)
                    : Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isBedtimeMode ? Colors.amberAccent : Colors.white24,
                ),
              ),
              child: Icon(
                _isBedtimeMode
                    ? Icons.nightlight_round
                    : Icons.nightlight_outlined,
                color: _isBedtimeMode ? Colors.amberAccent : Colors.white,
                size: 20,
              ),
            ),
          ),
          GestureDetector(
            onTap: _toggleAutoPlay,
            child: Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isAutoPlaying
                    ? Colors.greenAccent.withOpacity(0.3)
                    : Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isAutoPlaying ? Colors.greenAccent : Colors.white24,
                ),
              ),
              child: Icon(
                _isAutoPlaying
                    ? Icons.play_circle_fill_rounded
                    : Icons.play_circle_outline_rounded,
                color: _isAutoPlaying ? Colors.greenAccent : Colors.white,
                size: 20,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              GameData.toggleStoryFavorite(widget.story.id);
              setState(() {});
            },
            child: Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isFav
                    ? Colors.redAccent.withOpacity(0.3)
                    : Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isFav ? Colors.redAccent : Colors.white24,
                ),
              ),
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.redAccent : Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = (_currentPageIndex + 1) / widget.story.pages.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white.withOpacity(0.1),
          ),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: MediaQuery.of(context).size.width * 0.82 * progress,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Colors.amberAccent,
                      Colors.orangeAccent,
                      Colors.pinkAccent,
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amberAccent.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageCard(ChildrenStoryPage page) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
        decelerationRate: ScrollDecelerationRate.fast,
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // تصویر اختصاصی صفحه
          StoryPageIllustration(
            story: widget.story,
            page: page,
          ),

          const SizedBox(height: 14),

          // نوار پخش صدا و زمان مطالعه
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: _toggleAudioPlayback,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _isSpeaking
                        ? Colors.amberAccent.withOpacity(0.3)
                        : Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isSpeaking ? Colors.amberAccent : Colors.white24,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isSpeaking
                            ? Icons.pause_circle_filled_rounded
                            : Icons.volume_up_rounded,
                        color: _isSpeaking ? Colors.amberAccent : Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isSpeaking
                            ? 'در حال خواندن قصه... 🎙️'
                            : 'بشنویم با صدای بچگانه 🎧',
                        style: AppFonts.vazirmatn(
                          color:
                              _isSpeaking ? Colors.amberAccent : Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '⏱️ ${widget.story.readingTime}',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // کلمات طلایی صفحه
          if (page.goldenWords.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('🌟', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Text(
                        'کلمات طلایی این صفحه (برای شنیدن معنی ضربه بزن):',
                        style: AppFonts.vazirmatn(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: page.goldenWords.map((w) {
                      return GestureDetector(
                        onTap: () => _awardGoldenWord(w),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.amberAccent.withOpacity(0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(w.emoji,
                                  style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              Text(
                                w.word,
                                style: AppFonts.vazirmatn(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // جعبه متن داستان با هایلایت هماهنگ خط‌به‌خط
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _isBedtimeMode
                  ? Colors.black.withOpacity(0.35)
                  : Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.22)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      page.fallbackEmoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        page.title,
                        style: AppFonts.vazirmatn(
                          color: _isBedtimeMode
                              ? const Color(0xFFFFF3E0)
                              : Colors.amberAccent,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          shadows: const [
                            Shadow(
                                color: Color(0xFFFFA726),
                                blurRadius: 10,
                                offset: Offset(0, 2)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // متن ساکن و یکدست؛ بدون هایلایت متحرک یا انتخاب کلمه‌به‌کلمه.
                _StaticStoryText(
                  text: page.text,
                  bedtimeMode: _isBedtimeMode,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // سوال فکرکنک فندقی
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سوال فکرکنک فندقی:',
                        style: AppFonts.vazirmatn(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        page.interactiveQuestion,
                        style: AppFonts.vazirmatn(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // پیام اخلاقی در پایان داستان
          if (_isLastPage) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text('🌟', style: TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'پند این داستان:',
                          style: AppFonts.vazirmatn(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.story.moralMessage,
                          style: AppFonts.vazirmatn(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.25),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPageIndex > 0)
            ElevatedButton.icon(
              onPressed: _goToPrevPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.18),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
              label: Text(
                'صفحه قبل',
                style: AppFonts.vazirmatn(fontWeight: FontWeight.w800),
              ),
            )
          else
            const SizedBox(width: 100),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${PersianDigits.toFa(_currentPageIndex + 1)} / ${PersianDigits.toFa(widget.story.pages.length)}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          if (!_isLastPage)
            ElevatedButton.icon(
              onPressed: _goToNextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black87,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 4,
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
              label: Text(
                'صفحه بعد',
                style: AppFonts.vazirmatn(
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: _completeStoryAndStartQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF43A047),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 6,
              ),
              icon: const Icon(Icons.military_tech_rounded, size: 22),
              label: Text(
                'چالش درک مطلب 🏆',
                style: AppFonts.vazirmatn(fontWeight: FontWeight.w900),
              ),
            ),
        ],
      ),
    );
  }
}

/// ════════════════════════════════════════════════════════════
/// 📝 متن ساکن داستان
///
/// متن صفحه بدون هیچ هایلایت متحرک، انتخاب کلمه‌به‌کلمه یا ضربه‌پذیری
/// نمایش داده می‌شود تا ذهن کودک درگیر حرکت روی کلمات نشود و تمرکزش
/// روی شنیدن روایت باشد. مقیاس متن دسترس‌پذیری کاربر همچنان رعایت
/// می‌شود و در حالت قصه شب رنگ گرم‌تری به خود می‌گیرد.
/// ════════════════════════════════════════════════════════════
class _StaticStoryText extends StatelessWidget {
  final String text;
  final bool bedtimeMode;

  const _StaticStoryText({
    required this.text,
    required this.bedtimeMode,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = GameData.textScale.clamp(0.9, 1.4);
    final fontSize = 17.0 * textScale;

    return Text(
      text,
      textAlign: TextAlign.start,
      textDirection: TextDirection.rtl,
      style: AppFonts.vazirmatn(
        color: bedtimeMode ? const Color(0xFFFFF8E1) : Colors.white,
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        height: 1.9,
      ),
    );
  }
}
