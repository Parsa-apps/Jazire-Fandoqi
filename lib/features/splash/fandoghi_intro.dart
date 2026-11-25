import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/app_fonts.dart';
import '../../app/kid_pop_style.dart';
import '../../core/audio_service.dart';
import '../../core/fandoghi_models.dart';
import '../../core/fandoghi_welcome.dart';
import '../../core/game_data.dart';
import '../../shared/widgets/fandoghi_hazelnut_character.dart';
import '../../shared/widgets/kid_motion.dart';
import '../../shared/widgets/kid_pop_kit.dart';
import 'splash_timeline.dart' show splashPhase, splashCurve;

/// ══════════════════════════════════════════════════════════════════════════
/// 🌰 ورودیۀ خوش‌آمدگویی «فندقی» — چند ثانیۀ اولِ برنامه
///
/// درست لحظه‌ای که اسپلش محو می‌شود (ـbeginReveal)، یک پردۀ تمام‌صفحه
/// حدوداً ۵ ثانیه‌ای می‌آید:
///   ۰٫۰۰–۰٫۱۴  آسمان آب‌نباتی باز می‌شود + تپه و ابرها
///   ۰٫۰۶–۰٫۳۴  فندقی از پایین جهیده می‌آید و با له‌شدن می‌نشیند
///   ۰٫۳۶       کاغذرنگی و صدای «پاق»
///   ۰٫۴۰–۰٫۵۴  حباب حرف‌زدن فنری باز می‌شود
///   ۰٫۵۴–۰٫۸۴  متن فارسی واژه‌به‌واژه نوشته می‌شود و فندقی با صدای
///               فارسی همان را می‌خواند (TTS؛ اگر صدا خاموش باشد بی‌صدا)
///   ۰٫۸۶–۱٫۰۰  دکمۀ «بزن بریم!» — یا پایان خودکار
///
/// یک‌بار در هر اجرای برنامه پخش می‌شود (`FandoghiWelcome.shownThisSession`).
/// با «کاهش جنب‌وجوش» همه‌چیز آماده و ساکت نمایش داده می‌شود و خودکار
/// می‌رود. فقط از طریق [FandoghiIntro.requestIfPending] شروع می‌شود، پس
/// هیچ تستِ صفحه‌ای رامزاحم نمی‌شود.
/// ══════════════════════════════════════════════════════════════════════════
class FandoghiIntro {
  FandoghiIntro._();

  static const Duration duration = Duration(milliseconds: 5200);
  static const Duration reducedHold = Duration(milliseconds: 900);

  /// پرچم نمایش؛ [FandoghiIntroOverlay] به همین گوش می‌دهد.
  static final ValueNotifier<bool> pending = ValueNotifier<bool>(false);

  /// calling from main.dart: splash is leaving → welcome the child.
  static void requestIfPending() {
    if (FandoghiWelcome.shownThisSession || pending.value) return;
    pending.value = true;
  }

  static String greeting(String childName) {
    final name = childName.trim().isEmpty ? 'قهرمان کوچولو' : childName.trim();
    return 'سلام $name جان! 🌰\nبه جزیرۀ فندقی خوش اومدی!';
  }
}

/// میزبانِ پردهٔ خوش‌آمد: هر زمان [FandoghiIntro.pending] روشن شد،
/// پرده را روی برنامه می‌گذارد و بعد از پایان، خود را برمی‌دارد.
class FandoghiIntroOverlay extends StatefulWidget {
  const FandoghiIntroOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<FandoghiIntroOverlay> createState() => _FandoghiIntroOverlayState();
}

class _FandoghiIntroOverlayState extends State<FandoghiIntroOverlay> {
  @override
  void initState() {
    super.initState();
    FandoghiIntro.pending.addListener(_onPending);
  }

  void _onPending() => setState(() {});

  void _done() => FandoghiIntro.pending.value = false;

  @override
  void dispose() {
    FandoghiIntro.pending.removeListener(_onPending);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        widget.child,
        if (FandoghiIntro.pending.value)
          Positioned.fill(child: FandoghiIntroScreen(onDone: _done)),
      ],
    );
  }
}

/// خودِ پردهٔ ورودی.
class FandoghiIntroScreen extends StatefulWidget {
  const FandoghiIntroScreen({
    super.key,
    this.onDone,
    this.autoPlay = true,
    this.speak = true,
  });

  final VoidCallback? onDone;
  final bool autoPlay;

  /// در تست‌ها خاموش می‌شود تا کانال TTS صدا زده نشود.
  final bool speak;

  @override
  State<FandoghiIntroScreen> createState() => _FandoghiIntroScreenState();
}

class _FandoghiIntroScreenState extends State<FandoghiIntroScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(
    vsync: this,
    duration: FandoghiIntro.duration,
  );
  Timer? _autoClose;
  bool _closed = false;
  bool _spoke = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _t.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _finish();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.autoPlay || _closed) return;
    _started = true;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _t.value = 1;
      _autoClose = Timer(FandoghiIntro.reducedHold, _finish);
    } else {
      _t.forward();
    }
  }

  /// خواندن متن با صدای فارسی — یک‌بار و بدون کرش روی دستگاهِ بی‌TTS.
  void _maybeSpeak(String text) {
    if (_spoke || !widget.speak) return;
    _spoke = true;
    unawaited(AudioService.speak(text.replaceAll('🌰', ' ').trim()));
  }

  void _finish() {
    if (_closed) return;
    _closed = true;
    FandoghiWelcome.markShown();
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    _t
      ..removeStatusListener(_onStatus)
      ..dispose();
    AudioService.stopSpeaking();
    super.dispose();
  }

  /// نمایش تدریجی متن، بدون دو‌پاره‌کردنِ surrogate (ایموجی 🌰 دو واحد
  /// UTF-16 است و اگر وسطش بریده شود، مهندسی متن خطای
  /// «string is not well-formed UTF-16» می‌دهد).
  static String _reveal(String text, double typed, bool reduce) {
    if (reduce || typed >= 1) return text;
    if (typed <= 0) return '';
    var n = (text.length * typed).round();
    if (n <= 0) return '';
    if (n >= text.length) return text;
    final before = text.codeUnitAt(n - 1);
    if (before >= 0xD800 && before <= 0xDBFF) n -= 1; // نیمۀ اول ایموجی
    return text.substring(0, n);
  }

  /// ارتفاع موج له‌شدن: ۰→۱→۰
  static double _squash(double x) =>
      (x < 0.5 ? x * 2 : (1 - x) * 2).clamp(0.0, 1.0).toDouble();

  Widget _compose(BuildContext context, double t, bool reduce) {
    final text = FandoghiIntro.greeting(GameData.childName);
    final sky = splashCurve(t, 0, 0.14);
    final hopIn = splashCurve(t, 0.06, 0.34, Curves.easeOutBack);
    final squash = _squash(splashPhase(t, 0.30, 0.42));
    final bubble = splashCurve(t, 0.40, 0.54, Curves.easeOutBack);
    final typed = splashPhase(t, 0.54, 0.86);
    final cta = splashCurve(t, 0.88, 1.0, Curves.easeOutBack);
    final mq = MediaQuery.of(context);

    if (!reduce && typed > 0.2) _maybeSpeak(text);

    final visible = _reveal(text, typed, reduce);
    final talking = !reduce && typed > 0.05 && typed < 1;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Opacity(
          opacity: sky.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: KidPop.skyWash),
          ),
        ),
        if (!reduce) ...<Widget>[
          Positioned(top: mq.padding.top + 56, left: -18, child: const _Cloud()),
          Positioned(
            top: mq.padding.top + 132,
            right: -26,
            child: const _Cloud(width: 122, delay: 700),
          ),
          Positioned(
            bottom: 168,
            left: 16,
            child: const _Cloud(width: 92, delay: 1400),
          ),
        ],
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 140,
          child: CustomPaint(painter: _HillPainter(sky)),
        ),

        // 🌰 فندقی
        Align(
          alignment: Alignment(0, 0.34 - 0.62 * hopIn),
          child: Transform.scale(
            scaleX: 1 + 0.10 * squash,
            scaleY: 1 - 0.10 * squash,
            child: FandoghiHazelnutCharacter(
              key: const ValueKey('intro_mascot'),
              size: 190,
              mood: typed > 0.05 && typed < 1
                  ? FandoghiMood.excited
                  : FandoghiMood.happy,
              isTalking: talking,
            ),
          ),
        ),

        // 🎊 کاغذرنگی
        Positioned.fill(
          child: IgnorePointer(
            child: ConfettiPop(
              trigger: !reduce && t > 0.36 ? 'landed' : null,
            ),
          ),
        ),

        // 💬 حباب حرف‌زدن
        Positioned(
          top: mq.padding.top + 66,
          left: 18,
          right: 18,
          child: Opacity(
            opacity: bubble.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.72 + 0.28 * bubble,
              alignment: Alignment.topCenter,
              child: _SpeechBubble(text: visible, typing: !reduce && talking),
            ),
          ),
        ),

        // ⏭️ رد کردن
        Positioned(
          top: mq.padding.top + 6,
          right: 10,
          child: TextButton(
            key: const ValueKey('intro_skip'),
            onPressed: _finish,
            child: Text(
              'رد کردن ⏭',
              style: AppFonts.kids(fontSize: 15, color: KidPop.grapeDark),
            ),
          ),
        ),

        // 🚀 بزن بریم
        Positioned(
          left: 24,
          right: 24,
          bottom: 30 + mq.padding.bottom,
          child: Opacity(
            opacity: cta.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 22 * (1 - cta)),
              child: ChunkyCta(
                key: const ValueKey('intro_go'),
                label: 'بزن بریم! 🚀',
                icon: Icons.rocket_launch_rounded,
                color: KidPop.mango,
                expand: true,
                breath: !reduce,
                onPressed: () {
                  AudioService.tap();
                  _finish();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Scaffold(
      backgroundColor: KidPop.background,
      body: AnimatedBuilder(
        animation: _t,
        builder: (context, _) => _compose(context, _t.value, reduce),
      ),
    );
  }
}

// PLACEHOLDER: widgets

/// 💬 حباب گفت‌وگوی فندقی: کارت سفید با حاشیۀ استیکری و دُمِ پایین.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text, this.typing = false});

  final String text;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: KidPop.edge(KidPop.grape), width: 3.4),
            boxShadow: KidPop.chunky(KidPop.grape, depth: 6, soft: true),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.record_voice_over_rounded,
                  size: 22,
                  color: KidPop.grape,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: text,
                      children: <InlineSpan>[
                        if (typing)
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: _Caret(),
                          ),
                      ],
                    ),
                    textAlign: TextAlign.right,
                    style: AppFonts.kids(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: KidPop.ink,
                      height: 1.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // دُم حباب به سمت فندقی
        Padding(
          padding: const EdgeInsets.only(right: 46),
          child: CustomPaint(
            size: const Size(22, 14),
            painter: _TailPainter(),
          ),
        ),
      ],
    );
  }
}

/// ▮ چشمک‌زنِ «در حال نوشتن»
class _Caret extends StatefulWidget {
  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;
  AnimationController get _ctrl => _c ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 520),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!KidMotion.reduced(context) && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) return const SizedBox.shrink();
    return FadeTransition(
      opacity: _ctrl,
      child: Container(
        width: 3,
        height: 22,
        margin: const EdgeInsetsDirectional.only(start: 6),
        color: KidPop.berry,
      ),
    );
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }
}

/// ☁️ ابر شناورِ پس‌زمینه ( برداری، بی‌تصویر )
class _Cloud extends StatelessWidget {
  const _Cloud({this.width = 108, this.delay = 0});

  final double width;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return BobLoop(
      amplitude: 9,
      sway: 2.5,
      period: Duration(milliseconds: 2600 + delay * 2),
      child: Opacity(
        opacity: 0.85,
        child: SizedBox(
          width: width,
          height: width * 0.45,
          child: CustomPaint(painter: _CloudPainter()),
        ),
      ),
    );
  }
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white;
    final h = size.height;
    final w = size.width;
    canvas.drawCircle(Offset(w * 0.30, h * 0.62), h * 0.34, p);
    canvas.drawCircle(Offset(w * 0.55, h * 0.46), h * 0.42, p);
    canvas.drawCircle(Offset(w * 0.78, h * 0.62), h * 0.30, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.60, w * 0.68, h * 0.34),
        Radius.circular(h * 0.2),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => false;
}

class _TailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = KidPop.edge(KidPop.grape)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path
        ..moveTo(1.4, -1)
        ..lineTo(size.width / 2, size.height - 2.6)
        ..lineTo(size.width - 1.4, -1)
        ..close(),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _TailPainter old) => false;
}

/// 🌿 تپۀ فرود با چمن و گل‌های ساده
class _HillPainter extends CustomPainter {
  _HillPainter(this.progress);

  /// ۰ تا ۱ — بلندی تپه هنگام باز شدن صحنه
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height * (0.35 + 0.65 * progress);
    final top = size.height - h;
    final hill = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(size.width * 0.30, top - 18, size.width * 0.58, top + 6)
      ..quadraticBezierTo(size.width * 0.82, top + 22, size.width, top - 4)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[KidPop.mint, KidPop.mintDark],
        ).createShader(Offset.zero & size),
    );

    final flower = Paint()..color = KidPop.berry;
    final center = Paint()..color = KidPop.mango;
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.10 + i * 0.19);
      final y = size.height - 16 - math.sin(i * 1.7) * 8;
      canvas.drawCircle(Offset(x, y), 5, flower);
      canvas.drawCircle(Offset(x, y), 2, center);
    }
  }

  @override
  bool shouldRepaint(covariant _HillPainter old) => old.progress != progress;
}
