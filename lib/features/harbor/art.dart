import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'cargo.dart';

class CargoIcon extends StatelessWidget {
  final Cargo item;
  final double size;
  const CargoIcon(this.item, {super.key, required this.size});
  @override
  Widget build(BuildContext context) => Semantics(
      image: true,
      label: item.label,
      child: SizedBox.square(
          dimension: size, child: CustomPaint(painter: _Token(item))));
}

class _Token extends CustomPainter {
  final Cargo item;
  _Token(this.item);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.shortestSide / 100);
    canvas.translate(50, 50);
    final path = Path();
    const circle = Rect.fromLTWH(-41, -41, 82, 82);
    switch (item.id) {
      case 's2':
        path.addRect(const Rect.fromLTWH(-35, -35, 70, 70));
      case 's4':
        path.addRect(const Rect.fromLTWH(-44, -25, 88, 50));
      case 's5':
        path.addOval(const Rect.fromLTWH(-46, -29, 92, 58));
      case 's7':
        path
          ..moveTo(0, 39)
          ..cubicTo(-86, -14, -23, -61, 0, -25)
          ..cubicTo(23, -61, 86, -14, 0, 39)
          ..close();
      case 's8':
        path
          ..moveTo(0, -45)
          ..lineTo(31, 0)
          ..lineTo(0, 45)
          ..lineTo(-31, 0)
          ..close();
      case 's9':
        path
          ..moveTo(15, -40)
          ..cubicTo(-60, -43, -46, 65, 41, 23)
          ..cubicTo(-1, 23, -12, -15, 15, -40)
          ..close();
      case 's3':
      case 's6':
      case 's10':
        final n = item.id == 's3'
            ? 3
            : item.id == 's6'
                ? 10
                : 5;
        path.addPolygon([
          for (int i = 0; i < n; i++)
            Offset.fromDirection(-math.pi / 2 + 2 * math.pi * i / n,
                    n == 10 && i.isOdd ? 22 : 46) +
                Offset(0, n == 3 ? 8 : 0)
        ], true);
      case 's1':
        path.addOval(circle);
      default:
        // A scalloped paint swatch keeps color prompts distinct from circles.
        path.moveTo(36, 0);
        const angle = math.pi * 2 / 9;
        for (var i = 0; i < 9; i++) {
          final control = Offset.fromDirection((i + .5) * angle, 53);
          final next = Offset.fromDirection((i + 1) * angle, 36);
          path.quadraticBezierTo(control.dx, control.dy, next.dx, next.dy);
        }
        path.close();
    }
    canvas.drawPath(path.shift(const Offset(0, 3)),
        Paint()..color = const Color(0x2615325f));
    final brush = Paint()..color = item.color;
    if (item.id == 'c12') {
      brush.shader = const LinearGradient(
              colors: [Color(0xff9f6709), Color(0xffffeb80), Color(0xffbb7307)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight)
          .createShader(circle);
    }
    canvas.drawPath(path, brush);
    if (!item.isShape && item.id != 'c9') return;
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2.6
          ..color = const Color(0x88243852));
  }

  @override
  bool shouldRepaint(_Token oldDelegate) => item != oldDelegate.item;
}

class Seascape extends CustomPainter {
  final Animation<double> clock;
  final int progress;
  Seascape(this.clock, this.progress) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    final phase = clock.value * math.pi * 2;
    final w = size.width, h = size.height;
    final brush = Paint();
    void rect(double x, double y, double width, double height, int color,
        [double r = 0]) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, width, height), Radius.circular(r)),
          brush..color = Color(color));
    }

    void dot(double x, double y, double r, int color) =>
        c.drawCircle(Offset(x, y), r, brush..color = Color(color));
    dot(w * .80, h * .32, 26, 0xffffda68);
    for (final x in [.16, .53]) {
      for (final i in [-1, 0, 1]) {
        dot(w * x + 18 * i + 8 * math.sin(phase), h * .26 + i.abs() * 5,
            i == 0 ? 16 : 11, 0xccffffff);
      }
    }
    final shore = h * .68;
    c.drawOval(Rect.fromLTWH(w - 96, shore - 22, 140, 48),
        brush..color = const Color(0xff79be68));
    rect(w - 58, shore - 67, 22, 55, 0xfffcfaf1);
    rect(w - 58, shore - 39, 22, 13, 0xffec5645);
    rect(w - 61, shore - 72, 28, 12, 0xff173b54, 3);
    rect(w - 51, shore - 70, 8, 7, 0xffffcf48);
    c.drawPath(
        Path()
          ..moveTo(w - 65, shore - 72)
          ..lineTo(w - 47, shore - 86)
          ..lineTo(w - 29, shore - 72)
          ..close(),
        brush..color = const Color(0xffd93842));
    for (int j = 0; j < 3; j++) {
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w + 4; x += 4) {
        path.lineTo(x, shore + j * 18 + 4 * math.sin(phase * (j + 1) + x / 20));
      }
      path
        ..lineTo(w, h)
        ..close();
      c.drawPath(
          path,
          brush
            ..color = [
              const Color(0xff2bcbcf),
              const Color(0xff179dbd),
              const Color(0xff0975a6)
            ][j]);
    }
    for (int i = 0; i < 11; i++) {
      rect((i * 71.0 + 8 * math.sin(phase + i)) % w, shore + 10 + i * 17 % 43,
          18, 3, 0x88ffffff, 2);
    }
    c.translate(
        62 + (w - 145) * progress / 5, shore + 6 + 4 * math.sin(phase * 2));
    c.rotate(.05 * math.sin(phase * 2));
    rect(-2, -78, 4, 80, 0xff183756);
    c.drawPath(
        Path()
          ..moveTo(5, -72)
          ..lineTo(39, -10)
          ..lineTo(5, -10)
          ..close(),
        brush..color = Colors.white);
    c.drawPath(
        Path()
          ..moveTo(-6, -56)
          ..lineTo(-38, -10)
          ..lineTo(-6, -10)
          ..close(),
        brush..color = const Color(0xffffcf42));
    c.drawPath(
        Path()
          ..moveTo(0, -78)
          ..lineTo(-26, -71)
          ..lineTo(0, -64)
          ..close(),
        brush..color = const Color(0xffef4251));
    c.drawPath(
        Path()
          ..moveTo(-49, -6)
          ..lineTo(49, -6)
          ..lineTo(31, 15)
          ..lineTo(-32, 15)
          ..close(),
        brush..color = const Color(0xff9b332e));
    rect(-48, -6, 96, 7, 0xffff7649, 3);
    for (final x in [-22.0, 0.0, 22.0]) {
      dot(x, 7, 4, 0xfffff1cf);
    }
  }

  @override
  bool shouldRepaint(Seascape oldDelegate) =>
      clock != oldDelegate.clock || progress != oldDelegate.progress;
}
