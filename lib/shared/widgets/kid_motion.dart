import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ══════════════════════════════════════════════════════════════════════════
/// 🎪 KID MOTION KIT — سیستم حرکت یکپارچۀ جزیره فندقی
///
/// همهٔ انیمیشن‌های این فایل سه‌لایه خاموش می‌شوند:
///   ۱) `MediaQuery.disableAnimations`  ← «کاهش جنب‌وجوش» سیستم‌عامل / پنل والد
///      (GrowthStore.reduceMotion در growth_app_shell به همین تبدیل می‌شود)
///   ۲) `KidMotion.disableAll`          ← در تست‌ها (test/flutter_test_config.dart)
///      تا `pumpAndSettle` روی حلقۀ بی‌پایان گیر نکند
///   ۳) خودِ ویجت: خروجیِ بدون‌انیمیشن همان `child` است، نه حذف آن —
///      پس هیچ تستی که دنبالی متن/آیکن می‌گردد نمی‌شکند.
///
/// قانون سرعت: ورودی‌ها فنری و کوتاه (≤۴۲۰ms)، حلقه‌ها آرام و بی‌سروصدا،
/// و هیچ‌چیز روی گوشی پایین‌رده بلور/سایۀ سنگین ندارد.
/// ══════════════════════════════════════════════════════════════════════════
abstract final class KidMotion {
  /// کلید سراسری خاموش‌کردن حرکت (تست‌ها و حالت «کم‌جنب‌و‌فشار»).
  static bool disableAll = false;

  static bool reduced(BuildContext context) =>
      disableAll || (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

  // ── ریتم استاندارد ──
  static const Duration tap = Duration(milliseconds: 130);
  static const Duration pop = Duration(milliseconds: 380);
  static const Duration entrance = Duration(milliseconds: 420);
  static const Duration step = Duration(milliseconds: 70);
  static const Duration celebration = Duration(milliseconds: 1100);

  static const List<Color> party = <Color>[
    Color(0xFFFF5C8A), // توت‌فرنگی
    Color(0xFFFFB020), // انبه
    Color(0xFF2BD9A8), // نعناع
    Color(0xFF22C1F0), // آسمان
    Color(0xFF6C5CE7), // انگور
    Color(0xFFFF7A50), // مرجان
  ];
}

/// 🖐️ «لمسِ تُپل» — کارت/دکمه هنگام فشردن کمی له می‌شود و موقع رهاکردن
/// فنری برمی‌گردد (سبک Khan Academy Kids و Duolingo).
/// جایگزین مستقیم `GestureDetector` + `AnimatedContainer` است و همان
/// `child` را نگه می‌دارد، پس تست‌های find.text/find.byKey سالم می‌مانند.
class SquashTap extends StatefulWidget {
  const SquashTap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressScale = 0.94,
    this.squashX = 0.035,
    this.haptic = true,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressScale;
  final double squashX;
  final bool haptic;
  final bool enabled;

  @override
  State<SquashTap> createState() => _SquashTapState();
}

class _SquashTapState extends State<SquashTap> {
  bool _pressed = false;

  void _down() {
    if (!widget.enabled) return;
    setState(() => _pressed = true);
  }

  void _up() {
    if (!_pressed) return;
    setState(() => _pressed = false);
    if (widget.haptic && !KidMotion.reduced(context)) {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final motionOn = widget.enabled && !KidMotion.reduced(context);
    final pressed = motionOn && _pressed;
    final target = pressed ? widget.pressScale : 1.0;
    final stretch = pressed ? 1.0 + widget.squashX : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.enabled ? (_) => _down() : null,
      onTapUp: widget.enabled ? (_) => _up() : null,
      onTapCancel: widget.enabled ? _up : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedContainer(
        duration: _pressed ? KidMotion.tap : KidMotion.pop,
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..scale(target * stretch, target),
        transformAlignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}

/// 🎬 ورود پلکانی: آیتم‌ها یکی‌یکی با فنر وارد می‌شوند (کارت‌های هاب،
/// نتیجه‌ها، لیست جوایز). `index` تأخیر می‌سازد و بعد از سقف `maxIndex`
/// همه هم‌زمان می‌آیند تا فهرست بلند هرگز دیر نمایش داده نشود.
class PopEntrance extends StatelessWidget {
  const PopEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.dy = 26,
    this.fromScale = 0.86,
    this.curve = Curves.easeOutBack,
    this.maxIndex = 8,
  });

  final Widget child;
  final int index;
  final double dy;
  final double fromScale;
  final Curve curve;
  final int maxIndex;

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) return child;

    final step = KidMotion.step * math.min(index, maxIndex);
    final total = KidMotion.entrance + step;
    final start = step.inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: total,
      curve: Curves.linear,
      builder: (context, t, c) {
        final p = ((t - start) / (1 - start)).clamp(0.0, 1.0);
        if (p <= 0) return Opacity(opacity: 0, child: c);
        final e = curve.transform(p);
        return Opacity(
          opacity: (0.15 + e * 0.85).clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy * (1 - e)),
            child: Transform.scale(
              scale: fromScale + (1 - fromScale) * e,
              child: c,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// پایهٔ حلقه‌های آرام: فقط `Transform`/`Opacity` (بدون بلور و بدون
/// بازسازی subtree)، داخل `RepaintBoundary`، و در حالت «کم‌جنب‌و‌فشار»
/// دقیقاً همان `child` را برمی‌گرداند.
abstract class _KidLooper extends StatefulWidget {
  const _KidLooper({super.key, required this.child, required this.period});
  final Widget child;
  final Duration period;
}

abstract class _KidLooperState<T extends _KidLooper> extends State<T>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctl;

  /// کنترلر تنبل: در حالت «کم‌جنب‌و‌فشار' هرگز ساخته نمی‌شود
  /// (ساختن Ticker موقع unmount خطای framework می‌دهد).
  AnimationController get controller => _ctl ??= AnimationController(
        vsync: this,
        duration: widget.period,
      );

  bool get reverses => true;

  /// t همیشه بین ۰ و ۱ است (در رفت‌وبرگشت هم همین‌طور).
  Widget paint(BuildContext context, double t, Widget? child);

  void _sync() {
    if (KidMotion.reduced(context)) {
      _ctl?.stop();
    } else if (!controller.isAnimating) {
      controller.repeat(reverse: reverses);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant T old) {
    super.didUpdateWidget(old);
    if (old.period != widget.period) {
      controller.duration = widget.period;
      controller.value = 0;
      _sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) {
      _ctl?.stop();
      return widget.child;
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) =>
            paint(context, Curves.easeInOut.transform(controller.value), child),
        child: widget.child,
      ),
    );
  }

  @override
  void dispose() {
    _ctl?.dispose();
    super.dispose();
  }
}

/// 🎈 شناور: مثل بادکنک کمی بالا پایین می‌رود — مناسب ماسکات و آیکن جایزه.
class BobLoop extends _KidLooper {
  const BobLoop({
    super.key,
    required super.child,
    super.period = const Duration(milliseconds: 2600),
    this.amplitude = 7,
    this.sway = 0,
  });

  final double amplitude;

  /// کمی کج‌شدن همزمان (درجه) — برای برگ و ابر.
  final double sway;

  @override
  _KidLooperState<BobLoop> createState() => _BobLoopState();
}

class _BobLoopState extends _KidLooperState<BobLoop> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) {
    final phase = t * 2 - 1; // -۱ تا +۱
    return Transform.translate(
      offset: Offset(0, -widget.amplitude * phase),
      child: widget.sway == 0
          ? child
          : Transform.rotate(
              angle: phase * widget.sway * math.pi / 180,
              child: child,
            ),
    );
  }
}

/// 🫧 تنفس: نبض آرامِ بزرگ‌نمایی — برای دکمهٔ اصلی و آیکن «دریافت جایزه».
class BreathLoop extends _KidLooper {
  const BreathLoop({
    super.key,
    required super.child,
    super.period = const Duration(milliseconds: 1800),
    this.amount = 0.06,
  });

  final double amount;

  @override
  _KidLooperState<BreathLoop> createState() => _BreathLoopState();
}

class _BreathLoopState extends _KidLooperState<BreathLoop> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) => Transform.scale(
        scale: 1 + widget.amount * (t * 2 - 1),
        child: child,
      );
}

/// ✨ چشمک: ستاره/جرقه با روشن‌وشدن نرم (کامل‌شدن درس، مدال).
class TwinkleLoop extends _KidLooper {
  const TwinkleLoop({
    super.key,
    required super.child,
    super.period = const Duration(milliseconds: 1500),
    this.minOpacity = 0.35,
    this.maxScale = 1.25,
  });

  final double minOpacity;
  final double maxScale;

  @override
  _KidLooperState<TwinkleLoop> createState() => _TwinkleLoopState();
}

class _TwinkleLoopState extends _KidLooperState<TwinkleLoop> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) => Opacity(
        opacity: widget.minOpacity + (1 - widget.minOpacity) * t,
        child: Transform.scale(scale: 1 + (widget.maxScale - 1) * t, child: child),
      );
}

/// 🌀 چرخش پیوسته (چرخ‌وفلک، چرخ شانس، بارگذاری).
class SpinLoop extends _KidLooper {
  const SpinLoop({
    super.key,
    required super.child,
    super.period = const Duration(seconds: 9),
    this.turns = 1,
  });

  final double turns;

  @override
  _KidLooperState<SpinLoop> createState() => _SpinLoopState();
}

class _SpinLoopState extends _KidLooperState<SpinLoop> {
  @override
  bool get reverses => false;

  @override
  Widget paint(BuildContext context, double t, Widget? child) => Transform.rotate(
        angle: controller.value * 2 * math.pi * widget.turns,
        child: child,
      );
}

/// پایهٔ حرکت‌های «یک‌بارمصرف» که با عوض‌شدن `trigger` اجرا می‌شوند:
/// درست/غلط، گرفتن ستاره، خرید موفق. `trigger` می‌تواند شمارۀ تلاش،
/// id آیتم یا یک DateTime باشد.
abstract class _KidOnce extends StatefulWidget {
  const _KidOnce({
    super.key,
    required this.child,
    required this.trigger,
    required this.duration,
  });
  final Widget child;
  final Object? trigger;
  final Duration duration;
}

abstract class _KidOnceState<T extends _KidOnce> extends State<T>
    with SingleTickerProviderStateMixin {
  AnimationController? _ctl;
  AnimationController get controller => _ctl ??= AnimationController(
        vsync: this,
        duration: widget.duration,
      );

  bool _started = false;

  Widget paint(BuildContext context, double t, Widget? child);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // خواندن MediaQuery در initState مجاز نیست؛ اولین فریم کافی است.
    if (!_started) {
      _started = true;
      if (!KidMotion.reduced(context)) controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant T old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !KidMotion.reduced(context)) {
      controller.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) {
      _ctl?.stop();
      return widget.child;
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) => paint(context, controller.value, child),
        child: widget.child,
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

/// 🪘 تکان فنری (برای «آفرین»، آیکن XP، کارت تازه‌بازشده).
class WiggleOnce extends _KidOnce {
  const WiggleOnce({
    super.key,
    required super.child,
    super.trigger,
    super.duration = const Duration(milliseconds: 620),
    this.angle = 11,
    this.waves = 3,
  });

  final double angle;
  final int waves;

  @override
  _KidOnceState<WiggleOnce> createState() => _WiggleOnceState();
}

class _WiggleOnceState extends _KidOnceState<WiggleOnce> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) {
    final rad = (1 - t) * widget.angle * math.pi / 180;
    return Transform.rotate(
      angle: math.sin(t * math.pi * widget.waves * 2) * rad,
      child: child,
    );
  }
}

/// ⬆️ پرش کوتاه (سکه، استیکر، هدیه) با جمع‌شدن موقع فرود.
class JumpOnce extends _KidOnce {
  const JumpOnce({
    super.key,
    required super.child,
    super.trigger,
    super.duration = const Duration(milliseconds: 540),
    this.height = 22,
  });

  final double height;

  @override
  _KidOnceState<JumpOnce> createState() => _JumpOnceState();
}

class _JumpOnceState extends _KidOnceState<JumpOnce> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) {
    final arc = math.sin(t * math.pi);
    final land = t > 0.86 ? (t - 0.86) / 0.14 : 0.0;
    return Transform.translate(
      offset: Offset(0, -widget.height * arc),
      child: Transform.scale(
        scaleX: 1 + land * 0.07,
        scaleY: 1 - land * 0.07,
        child: child,
      ),
    );
  }
}

/// 🚫 لرزش «اشتباه است» — ملایم و کوتاه، نه تنبیهی.
class ShakeOnce extends _KidOnce {
  const ShakeOnce({
    super.key,
    required super.child,
    super.trigger,
    super.duration = const Duration(milliseconds: 420),
    this.amplitude = 9,
  });

  final double amplitude;

  @override
  _KidOnceState<ShakeOnce> createState() => _ShakeOnceState();
}

class _ShakeOnceState extends _KidOnceState<ShakeOnce> {
  @override
  Widget paint(BuildContext context, double t, Widget? child) {
    final decay = 1 - t;
    return Transform.translate(
      offset: Offset(math.sin(t * math.pi * 6) * widget.amplitude * decay, 0),
      child: child,
    );
  }
}

/// 🎊 کاغذرنگی: با عوض‌شدن `trigger` یک بار می‌ترکد (مدال، خرید موفق،
/// کامل‌شدن درس، جایزۀ روزانۀ جدید). بدون کتابخانه و بدون فیزیک سنگین:
/// ذرات از مرکز با زاویه‌های پخش بیرون می‌پرند و محو می‌شوند.
class ConfettiPop extends StatefulWidget {
  const ConfettiPop({
    super.key,
    this.child,
    this.trigger,
    this.particleCount = 22,
    this.colors = KidMotion.party,
    this.autoPlay = false,
  });

  final Widget? child;
  final Object? trigger;
  final int particleCount;
  final List<Color> colors;
  final bool autoPlay;

  @override
  State<ConfettiPop> createState() => _ConfettiPopState();
}

class _ConfettiPopState extends State<ConfettiPop>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  AnimationController get _ctrl => _controller ??= AnimationController(
        vsync: this,
        duration: KidMotion.celebration,
      );
  late List<_Confetto> _bits = _make();
  final math.Random _rng = math.Random();
  bool _started = false;

  List<_Confetto> _make() => List.generate(
        widget.particleCount,
        (i) => _Confetto.random(_rng, widget.colors),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.autoPlay && !KidMotion.reduced(context)) _ctrl.forward();
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiPop old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !KidMotion.reduced(context)) {
      _bits = _make();
      _ctrl.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.child;
    if (KidMotion.reduced(context) || !(_controller?.isAnimating ?? false)) {
      return base ?? const SizedBox.shrink();
    }
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        if (base != null) base,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _ConfettiPainter(_bits, _ctrl.value)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class _Confetto {
  _Confetto.random(math.Random rng, List<Color> colors)
      : angle = rng.nextDouble() * 2 * math.pi,
        speed = 0.55 + rng.nextDouble() * 0.65,
        spin = (rng.nextDouble() - 0.5) * 12,
        size = 5 + rng.nextDouble() * 6,
        color = colors[rng.nextInt(colors.length)],
        round = rng.nextBool(),
        drift = (rng.nextDouble() - 0.5) * 40;

  final double angle;
  final double speed;
  final double spin;
  final double size;
  final Color color;
  final bool round;
  final double drift;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.bits, this.t);
  final List<_Confetto> bits;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final span = math.min(size.width, size.height);
    final ease = Curves.easeOutCubic.transform(t);
    final fall = Curves.easeIn.transform(t);
    final alpha = (1 - t).clamp(0.0, 1.0);

    for (final b in bits) {
      final r = span * 0.5 * b.speed * ease * 2 + b.size;
      final x = cx + math.cos(b.angle) * r + b.drift * ease;
      final y = cy + math.sin(b.angle) * r * 0.8 + fall * span * 0.55;
      final paint = Paint()
        ..color = b.color.withOpacity(alpha)
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * t * math.pi);
      if (b.round) {
        canvas.drawCircle(Offset.zero, b.size * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: b.size, height: b.size * 1.7),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

/// 🌈 گذار نور روی کارت (یک‌بار با `trigger`، یا چرخشی با `loop`) —
/// برای کارت طلایی، برنده و «جدید». فقط ShaderMask روی یک گرادیان شفاف.
class ShimmerSweep extends StatefulWidget {
  const ShimmerSweep({
    super.key,
    required this.child,
    this.trigger,
    this.period = const Duration(milliseconds: 1200),
    this.loop = false,
  });

  final Widget child;
  final Object? trigger;
  final Duration period;
  final bool loop;

  @override
  State<ShimmerSweep> createState() => _ShimmerSweepState();
}

class _ShimmerSweepState extends State<ShimmerSweep>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  AnimationController get _ctrl => _controller ??= AnimationController(
        vsync: this,
        duration: widget.period,
      );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (widget.loop && !KidMotion.reduced(context)) {
        _ctrl.repeat(period: widget.period * 2);
      }
    }
  }

  @override
  void didUpdateWidget(covariant ShimmerSweep old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !KidMotion.reduced(context)) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) {
      _controller?.stop();
      return widget.child;
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          final x = -1.6 + 3.2 * Curves.easeInOut.transform(_ctrl.value);
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(x - 0.45, -1),
              end: Alignment(x + 0.45, 1),
              colors: const <Color>[
                Color(0x00FFFFFF),
                Color(0x59FFFFFF),
                Color(0x00FFFFFF),
              ],
              stops: const <double>[0.35, 0.5, 0.65],
            ).createShader(bounds),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

/// 🔢 شمارۀ فنری: سکه/XP/امتیاز از عدد قبلی به عدد جدید می‌شمارد و
/// موقع رسیدن یک پرش کوچک می‌زند.
class NumberPop extends StatefulWidget {
  const NumberPop({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 620),
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;
  final Duration duration;

  @override
  State<NumberPop> createState() => _NumberPopState();
}

class _NumberPopState extends State<NumberPop>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  AnimationController get _ctrl => _controller ??= AnimationController(
        vsync: this,
        duration: widget.duration,
      );
  int _from = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.value;
  }

  @override
  void didUpdateWidget(covariant NumberPop old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _from = old.value;
      if (!KidMotion.reduced(context)) _ctrl.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (KidMotion.reduced(context)) {
      return Text(widget.format(widget.value), style: widget.style);
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_ctrl.value);
        final shown = (_from + (widget.value - _from) * t).round();
        return Transform.scale(
          scale: 1 + 0.14 * math.sin(_ctrl.value * math.pi),
          child: Text(widget.format(shown), style: widget.style),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}
