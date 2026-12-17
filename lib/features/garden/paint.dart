import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'pattern.dart';

/// Vector wings fold about the body. Wing markings also distinguish the species.
class Wings extends StatelessWidget {
  final Butterfly kind;
  final Animation<double>? clock;
  const Wings(this.kind, {super.key, this.clock});
  @override
  Widget build(BuildContext context) => Semantics(
      label: kind.label,
      image: true,
      child: CustomPaint(
          painter: _WingPainter(kind, clock), child: const SizedBox.expand()));
}

class _WingPainter extends CustomPainter {
  final Butterfly kind;
  final Animation<double>? clock;
  _WingPainter(this.kind, this.clock) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    if (s == 0) return;
    final phase = (clock?.value ?? 0) * math.pi * 2;
    canvas.translate(size.width / 2, size.height / 2 + math.sin(phase) * s * 3);
    canvas.scale(s);
    const ink = Color(0xff352444);
    final (light, dark) = const [
      (Color(0xffffe152), Color(0xfff35515)),
      (Color(0xff62fbff), Color(0xff2062ed)),
      (Color(0xffffa4df), Color(0xffd91c65)),
      (Color(0xffdeff58), Color(0xff009779)),
    ][kind.index];
    final pen = Paint()
      ..color = ink
      ..strokeWidth = 3.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final white = Paint()..color = Colors.white;
    for (final sign in [-1, 1]) {
      canvas.save();
      canvas.scale(sign * (.82 + .18 * math.cos(phase * 3)), 1);
      void lobe(Path path) {
        canvas.drawPath(
            path,
            Paint()
              ..shader = LinearGradient(
                      colors: [light, dark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight)
                  .createShader(path.getBounds()));
        canvas.drawPath(path, pen);
      }

      lobe(Path()
        ..moveTo(2, 2)
        ..cubicTo(50, -6, 39, 43, 20, 39)
        ..quadraticBezierTo(4, 38, 2, 2)
        ..close());
      lobe(Path()
        ..moveTo(2, 10)
        ..cubicTo(4, -17, 48, -55, 46, -22)
        ..cubicTo(44, 4, 36, 13, 2, 10)
        ..close());
      canvas.drawCircle(const Offset(23, 24), 5, white);
      canvas.drawCircle(const Offset(15, 17), 2.5, white);
      final mark = Paint()..color = ink;
      switch (kind) {
        case Butterfly.sun:
          canvas.drawCircle(const Offset(28, -9), 8, mark);
          canvas.drawCircle(const Offset(30, -11), 3, white);
          canvas.drawCircle(const Offset(37, -23), 3, mark);
        case Butterfly.ocean:
          for (final i in [0.0, 9.0, 18.0]) {
            canvas.drawLine(Offset(19 + i, -10 - i * .65),
                Offset(25 + i * .68, 4 - i * .38), pen..strokeWidth = 4.8);
          }
          pen.strokeWidth = 3.3;
        case Butterfly.berry:
          canvas.drawPath(
              Path()
                ..moveTo(26, 3)
                ..cubicTo(4, -16, 24, -19, 27, -12)
                ..cubicTo(34, -26, 49, -12, 26, 3),
              white);
        case Butterfly.mint:
          canvas.drawPath(
              Path()
                ..moveTo(20, 1)
                ..lineTo(21, -12)
                ..lineTo(37, -21)
                ..lineTo(36, -6)
                ..close(),
              mark);
          canvas.drawCircle(const Offset(29, -10), 4, white);
      }
      canvas.restore();
      canvas.drawLine(const Offset(0, -9), Offset(10.0 * sign, -26), pen);
      canvas.drawCircle(Offset(10.0 * sign, -26), 3, mark);
    }
    final body = Paint()..color = ink;
    canvas.drawOval(const Rect.fromLTWH(-6, -8, 12, 39), body);
    canvas.drawCircle(const Offset(0, -8), 10, body);
    for (final x in [-4.0, 4.0]) {
      canvas.drawCircle(Offset(x, -9), 2.3, white);
    }
  }

  @override
  bool shouldRepaint(_WingPainter oldDelegate) =>
      kind != oldDelegate.kind || clock != oldDelegate.clock;
}

class Meadow extends CustomPainter {
  final Animation<double> clock;
  Meadow(this.clock) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, t = clock.value * 2 * math.pi;
    final p = Paint();
    for (final i in [0.0, 1.0, 2.0]) {
      final x = w * (.12 + i * .39) + 12 * math.sin(t + i),
          y = h * (.12 + i * .08);
      for (final d in [-20.0, 0.0, 20.0]) {
        canvas.drawCircle(Offset(x + d, y + d.abs() * .35), d == 0 ? 24 : 15,
            p..color = const Color(0xffecffff));
      }
    }
    for (final i in [0, 1]) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(i * w, h),
              width: w * 2,
              height: h * (i == 0 ? 0.58 : 0.42)),
          p
            ..color =
                i == 0 ? const Color(0xff94d473) : const Color(0xff54b988));
    }
    for (var i = 0; i < 18; i++) {
      final center =
          Offset(i * w / 17 + 3 * math.sin(t + i), h - 12 - (i * 37 % 75));
      for (var k = 0; k < 5; k++) {
        canvas.drawCircle(center + Offset.fromDirection(k * 2 * math.pi / 5, 5),
            4, p..color = i.isEven ? Colors.white : const Color(0xffffabc0));
      }
      canvas.drawCircle(center, 3, p..color = const Color(0xffffbe29));
    }
  }

  @override
  bool shouldRepaint(Meadow oldDelegate) => clock != oldDelegate.clock;
}
