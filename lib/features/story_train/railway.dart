import 'dart:math' as math;
import 'package:flutter/material.dart';

/// The wheels and side rod use the same axle angle as the moving track.
class Railway extends StatefulWidget {
  final bool compact;
  const Railway({super.key, this.compact = false});

  @override
  State<Railway> createState() => _RailwayState();
}

class _RailwayState extends State<Railway> with SingleTickerProviderStateMixin {
  late final AnimationController clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 8));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context)) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: ClipRect(
            child: CustomPaint(
                painter: _RailPainter(clock, widget.compact),
                child: const SizedBox.expand())),
      );
}

class _RailPainter extends CustomPainter {
  final Animation<double> clock;
  final bool compact;
  _RailPainter(this.clock, this.compact) : super(repaint: clock);

  @override
  void paint(Canvas canvas, Size size) {
    final scale =
        math.min(size.height / 100, size.width / (compact ? 152 : 315));
    if (scale <= 0) return;
    canvas.scale(scale);
    final w = size.width / scale;
    final h = size.height / scale;
    final t = clock.value;
    const tau = math.pi * 2;
    const ink = Color(0xff183756),
        yellow = Color(0xffffcc51),
        red = Color(0xffe95343);
    final p = Paint();
    void box(double x, double y, double a, double b, double r, Color color) =>
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, a, b), Radius.circular(r)),
            p..color = color);
    void dot(double x, double y, double r, Color color) =>
        canvas.drawCircle(Offset(x, y), r, p..color = color);
    canvas.translate(0, h - 100);
    if (!compact) {
      dot(w * .83, 24, 21, const Color(0xffffe290));
      for (final i in [0, 1, 2, 3]) {
        final x = (i * 140 + t * 140) % 560 - 50;
        box(x, 22, 58, 9, 6, Colors.white70);
        dot(x + 22, 20, 10, Colors.white70);
        dot(x + 35, 17, 12, Colors.white70);
      }
      for (final layer in [0, 1]) {
        final period = layer == 0 ? 130.0 : 80.0;
        for (var i = -2; i < w / period + 1; i++) {
          final x = (i + t * (layer + 1)) * period;
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset(x, 102),
                  width: period * 1.65,
                  height: layer == 0 ? 120 : 78),
              p
                ..color = layer == 0
                    ? const Color(0xff82cdad)
                    : const Color(0xff41ac91));
        }
      }
      for (var i = -1; i < w / 75 + 1; i++) {
        final x = (i + (t * 3) % 1) * 75;
        box(x - 2, 58, 4, 30, 2, const Color(0xff694941));
        dot(x, 53, 11, const Color(0xff117769));
        dot(x + 3, 49, 8, const Color(0xff259572));
      }
      box(0, 86, w, 14, 0, const Color(0xff894534));
      for (var i = -1; i < w / 18 + 1; i++) {
        box((i + (t * 20) % 1) * 18, 87, 14, 10, 2, const Color(0xffce7944));
      }
      box(0, 83, w, 5, 0, ink);
    }
    canvas.translate((w - (compact ? 134 : 288)) / 2, 0);
    final angle = -tau * t * 6;
    void wheel(double x, double radius) {
      canvas.save();
      canvas.translate(x, 84 - radius);
      canvas.rotate(angle);
      dot(0, 0, radius, ink);
      dot(0, 0, radius - 2, Colors.white);
      dot(0, 0, radius - 3, red);
      for (var i = 0; i < 4; i++) {
        canvas.rotate(math.pi / 4);
        box(-radius + 3, -.8, 2 * radius - 6, 1.6, 1, yellow);
      }
      dot(0, 0, 3, ink);
      canvas.restore();
    }

    if (!compact) {
      box(120, 63, 154, 6, 2, ink);
      for (var i = 0; i < 2; i++) {
        final x = 135.0 + i * 77;
        box(x, 33, 66, 35, 6, ink);
        box(x + 2, 35, 62, 29, 4,
            i == 0 ? const Color(0xff13878a) : const Color(0xff7650ab));
        box(x - 2, 30, 70, 7, 3, ink);
        box(x, 30, 66, 4, 2, yellow);
        for (var j = 0; j < 3; j++) {
          box(x + 6 + 19 * j, 40, 15, 16, 3, const Color(0xfffff2c2));
          dot(x + 13 + 19 * j, 48, 3, const Color(0xffffbd62));
        }
        box(x + 1, 60, 64, 3, 1, yellow);
        wheel(x + 13, 9);
        wheel(x + 53, 9);
      }
    }
    for (var i = 0; i < 4; i++) {
      final a = (t * 4 + i / 4) % 1;
      dot(36 + a * 42, 30 - a * 26, 3 + a * 6,
          Colors.white.withOpacity((1 - a) * .96));
    }
    canvas.save();
    canvas.translate(0, math.sin(angle) * .8);
    box(28, 33, 14, 23, 3, ink);
    box(24, 28, 22, 8, 3, red);
    box(49, 38, 19, 17, 8, yellow);
    box(15, 46, 99, 23, 9, ink);
    box(19, 48, 86, 16, 7, const Color(0xff189da6));
    box(24, 50, 53, 3, 2, const Color(0xff7fe4cf));
    box(78, 22, 43, 44, 4, ink);
    box(81, 24, 37, 39, 4, red);
    box(86, 29, 26, 23, 4, const Color(0xffffefb8));
    box(97, 29, 3, 23, 1, ink);
    box(72, 16, 55, 10, 5, ink);
    box(73, 15, 53, 6, 3, yellow);
    box(12, 61, 113, 9, 3, ink);
    box(13, 62, 111, 4, 2, yellow);
    dot(17, 54, 7, ink);
    dot(16, 54, 5, yellow);
    canvas.restore();
    wheel(28, 9);
    wheel(57, 12);
    wheel(100, 12);
    box(54 + 4 * math.cos(angle), 70 + 4 * math.sin(angle), 49, 4, 2,
        const Color(0xfff9d49b));
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      compact != old.compact || clock != old.clock;
}
