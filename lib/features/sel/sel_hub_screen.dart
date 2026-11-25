import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../app/design_tokens.dart';
import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/content_access_policy.dart';
import '../../core/fandoghi_coach.dart';
import '../../core/fandoghi_models.dart';
import '../../core/game_data.dart';
import '../../core/monetization.dart';
import '../../shared/widgets/child_touch_target.dart';
import '../../shared/widgets/fandoghi_premium.dart';
import '../shop/content_lock.dart';

/// ═══════════════════════════════════════════════════════════════
/// 💛 SEL HUB PREMIUM — دنیای هوش هیجانی و آرام‌سازی کودک
/// هوش هیجانی: ۸ احساس + قصه صوتی + تمرین تنفس شکمی بادکنک جادویی
/// ═══════════════════════════════════════════════════════════════
class SelHubScreen extends StatefulWidget {
  const SelHubScreen({super.key});
  @override
  State<SelHubScreen> createState() => _SelHubState();
}

class _SelHubState extends State<SelHubScreen> with TickerProviderStateMixin {
  String? _selectedEmotion;
  late final AnimationController _breathCtrl;
  bool _breathing = false;
  int _breathPhase = 0; // 0: دم, 1: نگه‌دار, 2: بازدم

  /// نیمهٔ اولِ احساسات (ترتیبِ کتاب: شادی، ناراحتی، خشم، ترس) رایگان است و
  /// نیمهٔ دوم فقط با نسخهٔ کامل. پیش‌فرض «خرید ندارد» (fail-closed).
  bool _hasFullVersion = false;

  static const List<_Emotion> _emotions = [
    _Emotion(id: 'happy', name: 'شادی', emoji: '😄', color: Color(0xFFFFD700), story: 'فندقی امروز خیلی خوشحاله چون با تو بازی کرده! وقتی شادی، لبخند بزن و بگو «من شادم!»', tip: 'شادی‌ات را با یک بغل به مامان یا بابا قسمت کن 🤗'),
    _Emotion(id: 'sad', name: 'ناراحتی', emoji: '😢', color: Color(0xFF74B9FF), story: 'فندقی گاهی ناراحت می‌شود، مثل وقتی اسباب‌بازی‌اش گم شد. او گریه کرد و بعد با مامان حرف زد.', tip: 'وقتی ناراحتی، گریه اشکالی ندارد. بعد با یک بزرگتر حرف بزن 💧'),
    _Emotion(id: 'angry', name: 'خشم', emoji: '😠', color: Color(0xFFFF6B6B), story: 'فندقی عصبانی شد چون برجش خراب شد. او نفس عمیق کشید و دوباره ساخت.', tip: 'وقتی عصبانی هستی، ۳ نفس عمیق بکش و بشمار ۱ تا ۵ 🧘'),
    _Emotion(id: 'fear', name: 'ترس', emoji: '😨', color: Color(0xFF6C5CE7), story: 'فندقی از تاریکی می‌ترسید. او چراغ کوچکش را روشن کرد و مامان کنارش ماند.', tip: 'ترس طبیعی است. یک چراغ کوچک یا عروسک کمکت می‌کند 🌙'),
    _Emotion(id: 'surprise', name: 'تعجب', emoji: '😮', color: Color(0xFFFF8E53), story: 'فندقی جعبه‌ای باز کرد و یک ستاره درخشان دید! چشمانش گرد شد.', tip: 'تعجب یعنی چیز جدید یاد گرفتی — بپرس «چرا؟» 🤔'),
    _Emotion(id: 'tired', name: 'خستگی', emoji: '😪', color: Color(0xFF636E72), story: 'فندقی خیلی بازی کرد و خسته شد. او چشم‌هایش را بست و ۵ دقیقه استراحت کرد.', tip: 'وقتی خسته‌ای، آب بخور و کمی دراز بکش 😴'),
    _Emotion(id: 'love', name: 'عشق', emoji: '🥰', color: Color(0xFFFF6B9E), story: 'فندقی مامانش را بغل کرد و گفت «دوستت دارم». قلبش گرم شد.', tip: 'عشقت را با «دوستت دارم» و یک نقاشی نشان بده 💌'),
    _Emotion(id: 'calm', name: 'آرامش', emoji: '😌', color: Color(0xFF00B894), story: 'فندقی روی چمن نشست، چشم‌هایش را بست و به صدای پرنده‌ها گوش داد.', tip: 'آرامش را با نفس عمیق و گوش دادن به صدای طبیعت پیدا کن 🌿'),

    // ── افزودهٔ بستهٔ محتوایی ۹.۰: هشت احساسِ تازه ──
    // نام‌گذاریِ احساس‌های پیچیده‌تر، مهارت اصلی دوران پیش‌دبستانی است.
    _Emotion(id: 'shy', name: 'خجالت', emoji: '😳', color: Color(0xFFE17055), story: 'وقتی همه به فندقی نگاه کردند، صورتش گرم و قرمز شد. او اول ساکت شد، بعد آرام حرف زد و فهمید همه مثل او خجالت می‌کشند.', tip: 'خجالت عیب نیست. اول با یک نفر حرف بزن، بعد با همه 🙋'),
    _Emotion(id: 'worry', name: 'نگرانی', emoji: '😰', color: Color(0xFF0984E3), story: 'فردا قرار بود جلوی بچه‌ها حرف بزند. فندقی نگران بود. مامان گفت: «نگرانی‌ات را بگو تا با هم فکری کنیم.» فندقی گفت و خیالش راحت شد.', tip: 'نگرانی‌ات را بگو؛ با حرف زدن کوچک‌تر می‌شود 💙'),
    _Emotion(id: 'excited', name: 'هیجان', emoji: '🤩', color: Color(0xFFFD79A8), story: 'وقتی فندقی دید فردی مسابقه دارند، دلش مثل پروانه پر کشید. از خوشحالی نتوانست آرام بنشیند.', tip: 'وقتی هیجان داری، سه بار بپر و بعد بنشین و نفس عمیق بکش 🦋'),
    _Emotion(id: 'missing', name: 'دلتنگی', emoji: '😔', color: Color(0xFF6C5CE7), story: 'مامان فندقی رفته بود مهمانی و دلش برایش تنگ شده بود. یک نقاشی برایش کشید و وقتی مامان آمد، نقاشی را داد.', tip: 'برای دلتنگی، یک نقاشی بکش یا به کسی که دوستش داری بگو 💌'),
    _Emotion(id: 'grateful', name: 'قدردانی', emoji: '🥹', color: Color(0xFF00B894), story: 'فندقی از دوستش که مداد قرض داد تشکر کرد و یک برچسب ستاره‌ای به او داد. هر دو خوشحال شدند.', tip: 'برای قدردانی یک «ممنونم» بزرگ بگو و یک کار کوچیک انجام بده 🌟'),
    _Emotion(id: 'brave', name: 'شجاعت', emoji: '🦁', color: Color(0xFFE67E22), story: 'فندقی از بلندی تاب می‌ترسید. دست مامان را گرفت، یک بار آرام رفت و بعد خندید. شجاعت یعنی با ترس انجام دادن.', tip: 'شجاعت یعنی ترس داشته باشی و با کمک یک بزرگتر امتحان کنی 💪'),
    _Emotion(id: 'jealous', name: 'حسادت', emoji: '😒', color: Color(0xFF6D4C41), story: 'دوست فندقی یک بادکنک بزرگ داشت و فندقی دلش خواست او هم داشته باشد. کمی ناراحت شد، ولی بعد برای دوستش خوشحال بود.', tip: 'حسادت طبیعی است. بگو «من هم دلم می‌خواد» و برای دوستت هم خوشحال باش 🎈'),
    _Emotion(id: 'sorry', name: 'پشیمانی', emoji: '😟', color: Color(0xFF636E72), story: 'فندقی توپ را پرت کرد و گلدان شکست. دلش سنگین شد. رفت و گفت: «ببخشید، من کمکت می‌کنم تمیزش کنم.» بعد راحت شد.', tip: 'پشیمانی را با «ببخشید» و جبران درست کن، نه با قایم شدن 🤝'),
  ];

  void _syncFullVersionAccess() {
    if (!mounted) return;
    final has = Monetization.accessStatus.value.isVerified;
    if (has != _hasFullVersion) setState(() => _hasFullVersion = has);
  }

  @override
  void initState() {
    super.initState();
    Monetization.accessStatus.addListener(_syncFullVersionAccess);
    _breathCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 4000));
    FandoghiCoach.enablePersistentPresence();
    _refreshEntitlement();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FandoghiCoach.say(
        'به دنیای احساسات خوش اومدی! هر احساس یه رنگ داره — بزن روش تا قصه‌اش رو بشنوی 💛',
        mood: FandoghiMood.happy,
        duration: const Duration(seconds: 4),
      );
    });
  }

  @override
  void dispose() {
    Monetization.accessStatus.removeListener(_syncFullVersionAccess);
    _breathCtrl.dispose();
    FandoghiCoach.clear();
    super.dispose();
  }

  Future<void> _refreshEntitlement() async {
    final hasFullVersion = await Monetization.hasFullVersion();
    if (mounted && hasFullVersion != _hasFullVersion) {
      setState(() => _hasFullVersion = hasFullVersion);
    }
  }

  /// رایگان‌بودن یک احساس بر پایهٔ ترتیبِ کتاب (نه ترتیبِ نمایش).
  bool _isEmotionFree(_Emotion e) =>
      ContentAccessPolicy.isFreeHalfItem(e.id, _emotions.map((x) => x.id));

  /// قفلِ مؤثر: دقیقاً همان چیزی که هنگام لمس اتفاق می‌افتد.
  bool _isLocked(_Emotion e) => !_hasFullVersion && !_isEmotionFree(e);

  Future<void> _selectEmotion(_Emotion e) async {
    HapticFeedback.selectionClick();
    final allowed = await ensureContentAccess(
      context,
      featureName: 'احساس ${e.name}',
      isFree: _isEmotionFree(e),
    );
    if (!allowed) return;
    if (!mounted) return;
    unawaited(_refreshEntitlement());
    setState(() => _selectedEmotion = e.id);
    FandoghiCoach.say(
      e.story,
      mood: e.id == 'sad' || e.id == 'angry' || e.id == 'fear'
          ? FandoghiMood.shy
          : FandoghiMood.happy,
      duration: const Duration(seconds: 5),
    );
    unawaited(AudioService.speak(e.story));
    GameData.recordAnswer(correct: true, skill: 'emotions');
  }

  void _startBreathing() {
    HapticFeedback.mediumImpact();
    setState(() {
      _breathing = true;
      _breathPhase = 0;
    });
    _runBreathCycle();
  }

  Future<void> _runBreathCycle() async {
    // چرخه تنفس شکمی بادکنک جادویی: دم ۴ ث، نگه ۲ ث، بازدم ۴ ث — ۳ دور
    for (var cycle = 0; cycle < 3; cycle++) {
      if (!mounted || !_breathing) return;
      setState(() => _breathPhase = 0);
      _breathCtrl.forward(from: 0);
      HapticFeedback.lightImpact();
      unawaited(AudioService.speak('نفس عمیق بکش... بادکنک بزرگ میشه'));
      await Future.delayed(const Duration(seconds: 4));

      if (!mounted || !_breathing) return;
      setState(() => _breathPhase = 1);
      HapticFeedback.selectionClick();
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted || !_breathing) return;
      setState(() => _breathPhase = 2);
      _breathCtrl.reverse();
      HapticFeedback.lightImpact();
      unawaited(AudioService.speak('حالا آروم فوت کن...'));
      await Future.delayed(const Duration(seconds: 4));
    }
    if (mounted) {
      setState(() {
        _breathing = false;
        _breathPhase = 0;
      });
      HapticFeedback.heavyImpact();
      FandoghiCoach.celebrate('آفرین! حالا آروم‌تر شدی؟ نفس عمیق همیشه کمکت می‌کند 🌿');
      unawaited(AudioService.speak('آفرین! حالا آروم شدی'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedEmotion == null ? null : _emotions.firstWhere((e) => e.id == _selectedEmotion);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF8E1), Color(0xFFFFE0B2), Color(0xFFFFCCBC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              ContentAccessNotice(
                featureName: 'احساسات',
                freeCount: _emotions.length ~/ 2,
                totalCount: _emotions.length,
                hasFullVersion: _hasFullVersion,
                onUnlocked: _refreshEntitlement,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 20),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 14),
                      _buildEmotionGrid(),
                      if (selected != null) ...[
                        const SizedBox(height: 16),
                        _buildDetailCard(selected),
                      ],
                      const SizedBox(height: 16),
                      _buildBreathingCard(),
                      const SizedBox(height: 12),
                      _buildTipCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          ChildTouchTarget(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: Colors.white),
                boxShadow: AppShadows.soft,
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF6D4C41), size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'دنیای احساسات و هوش هیجانی 💛',
              style: AppFonts.vazirmatn(
                color: const Color(0xFF4E342E),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              boxShadow: AppShadows.soft,
            ),
            child: Row(
              children: [
                const Text('🧠', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 4),
                Text(
                  'SEL',
                  style: AppFonts.vazirmatn(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF6D4C41),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFFE66D)]),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: AppShadows.medium,
      ),
      child: Row(
        children: [
          const FandoghiPremium(size: 64, mood: FandoghiMood.happy, showParticles: false),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هر احساسی مهم است!',
                  style: AppFonts.vazirmatn(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'شادی، ناراحتی، خشم... همه طبیعی‌اند. یاد بگیر بشناسی و با نفس عمیق آرام شوی.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                    height: 1.6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.15, end: 0);
  }

  Widget _buildEmotionGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.88,
      ),
      itemCount: _emotions.length,
      itemBuilder: (context, index) {
        final e = _emotions[index];
        final selected = _selectedEmotion == e.id;
        return GestureDetector(
          onTap: () => _selectEmotion(e),
          child: LockedCardOverlay(
            locked: _isLocked(e),
            badgeSize: 22,
            child: AnimatedContainer(
            duration: AppMotion.fast,
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.white.withOpacity(0.92),
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(
                color: selected ? e.color : Colors.white.withOpacity(0.6),
                width: selected ? 3 : 1.5,
              ),
              boxShadow: selected ? AppShadows.colored(e.color, opacity: 0.25) : AppShadows.soft,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(e.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 4),
                Text(
                  e.name,
                  style: AppFonts.vazirmatn(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: selected ? e.color : const Color(0xFF4E342E),
                  ),
                ),
                if (selected)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: e.color),
                  ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),
              ],
            ),
            ),
          ).animate(delay: (index * 40).ms).fadeIn(duration: 300.ms).scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
        );
      },
    );
  }

  Widget _buildDetailCard(_Emotion e) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: e.color.withOpacity(0.25), width: 1.5),
        boxShadow: AppShadows.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: e.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: Text(e.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 10),
              Text(
                e.name,
                style: AppFonts.vazirmatn(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: e.color,
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                tooltip: 'پخش صوتی قصه',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  AudioService.speak(e.story);
                },
                icon: const Icon(Icons.volume_up_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            e.story,
            style: AppFonts.vazirmatn(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.7,
              color: const Color(0xFF3E2723),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: e.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppRadii.lg),
              border: Border.all(color: e.color.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    e.tip,
                    style: AppFonts.vazirmatn(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                      color: const Color(0xFF4E342E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildBreathingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFF00B894).withOpacity(0.2)),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00B894).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Icon(Icons.air_rounded, color: Color(0xFF00B894), size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'تمرین تنفس شکمی بادکنک جادویی 🎈',
                style: AppFonts.vazirmatn(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF00695C),
                ),
              ),
              const Spacer(),
              if (_breathing)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B894),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    _breathPhase == 0 ? 'دم... (بادکنک پر)' : _breathPhase == 1 ? 'نگه‌دار...' : 'بازدم... (آروم فوت کن)',
                    style: AppFonts.vazirmatn(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _breathCtrl,
            builder: (context, _) {
              final scale = 0.85 + (_breathCtrl.value * 0.4);
              final color = _breathPhase == 0
                  ? const Color(0xFF00B894)
                  : _breathPhase == 1
                      ? const Color(0xFFFFD700)
                      : const Color(0xFF74B9FF);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [color.withOpacity(0.35), color.withOpacity(0.08)],
                    ),
                    border: Border.all(color: color.withOpacity(0.5), width: 3),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 24)],
                  ),
                  child: Center(
                    child: Text(
                      _breathing
                          ? (_breathPhase == 0 ? '🎈' : _breathPhase == 1 ? '✨' : '😮‍💨')
                          : '🎈',
                      style: const TextStyle(fontSize: 44),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            _breathing
                ? (_breathPhase == 0
                    ? 'از بینی نفس بکش... بادکنک بزرگ میشه!'
                    : _breathPhase == 1
                        ? 'نفس رو نگه‌دار...'
                        : 'از دهان فوت کن... آروم شدی!')
                : 'وقتی ناراحت یا عصبانی هستی، این دکمه را بزن و ۳ بار با فندقی نفس بکش',
            textAlign: TextAlign.center,
            style: AppFonts.vazirmatn(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: const Color(0xFF4E342E),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _breathing
                  ? () => setState(() {
                        _breathing = false;
                        _breathCtrl.stop();
                      })
                  : _startBreathing,
              icon: Icon(_breathing ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 20),
              label: Text(
                _breathing ? 'توقف' : 'شروع تمرین آرام‌سازی ۳ دور 🎈',
                style: AppFonts.vazirmatn(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00B894),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Row(
        children: [
          const Text('👨‍👩‍👧', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'برای والدین',
                  style: AppFonts.vazirmatn(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFE65100),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'هر روز یک احساس را با کودک گفتگو کنید: «امروز کی عصبانی یا خوشحال شدی؟» این گفتگو هوش هیجانی و آرامش درونی کودک را چند برابر می‌کند.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: const Color(0xFF4E342E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Emotion {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final String story;
  final String tip;
  const _Emotion({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.story,
    required this.tip,
  });
}
