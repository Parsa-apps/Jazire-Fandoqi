import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/furniture.dart';

const cream = Color(0xffffefc3),
    wood = Color(0xff934725),
    ink = Color(0xff25354c);
Color shade(Color c, double amount) =>
    Color.lerp(c, amount < 0 ? Colors.black : Colors.white, amount.abs())!;

/// Coordinates use a 400 x 320 stage, shared by the painting and touch targets.
class CottagePainter extends CustomPainter {
  final Map<Zone, Furnishing> room;
  final Animation<double> clock;
  final bool night;
  CottagePainter(this.room, this.clock, this.night) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.scale(size.width / 400, size.height / 320);
    final t = clock.value * math.pi * 2;
    final brush = Paint();
    void box(double x, double y, double w, double h, double r, Color color) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          brush..color = color);
    }

    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          brush..color = color);
    }

    void line(
        double x, double y, double a, double b, double width, Color color) {
      canvas.drawLine(
          Offset(x, y),
          Offset(a, b),
          brush
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width
            ..color = color);
    }

    void poly(List<Offset> pts, Color color) =>
        canvas.drawPath(Path()..addPolygon(pts, true), brush..color = color);
    void glow(double x, double y, double r, Color color) {
      final rect = Rect.fromCircle(center: Offset(x, y), radius: r);
      canvas.drawOval(
          rect,
          Paint()
            ..shader = RadialGradient(colors: [color, color.withOpacity(0)])
                .createShader(rect));
    }

    final wall = Color(room[Zone.wall]!.tint);
    final rug = Color(room[Zone.rug]!.tint);
    final sofa = Color(room[Zone.sofa]!.tint);
    const timber = Color(0xffd98947);
    box(0, 0, 400, 320, 0, shade(wall, .21));
    for (double x = 0; x < 400; x += 18) {
      box(x, 0, 9, 204, 0, Colors.white.withOpacity(.085));
    }
    poly(const [Offset.zero, Offset(36, 25), Offset(36, 206), Offset(0, 234)],
        shade(wall, -.12));
    poly(const [
      Offset(400, 0),
      Offset(364, 25),
      Offset(364, 206),
      Offset(400, 234)
    ], shade(wall, -.04));
    box(0, 204, 400, 116, 0, const Color(0xfff1bc72));
    for (double x = -300; x < 750; x += 55) {
      line(x, 204, 200 + (x - 200) * 1.75, 320, 1.3, const Color(0xffcc8648));
    }
    for (final y in [217.0, 237.0, 265.0, 303.0]) {
      line(0, y, 400, y, 2, const Color(0xffd69753));
      line(0, y + 2, 400, y + 2, 1, const Color(0xffffd990));
    }
    for (final side in [false, true]) {
      canvas.save();
      if (side) {
        canvas.translate(400, 0);
        canvas.scale(-1, 1);
      }
      poly(const [
        Offset(0, 184),
        Offset(36, 192),
        Offset(36, 207),
        Offset(0, 233)
      ], wood);
      line(0, 183, 36, 193, 5, timber);
      line(0, 0, 36, 21, 17, wood);
      line(0, 4, 36, 25, 5, timber);
      box(27, 14, 14, 192, 3, wood);
      box(29, 20, 5, 182, 2, timber);
      canvas.restore();
    }
    box(32, 192, 336, 15, 2, wood);
    box(32, 191, 336, 5, 2, timber);
    box(18, 0, 364, 26, 6, wood);
    box(19, 5, 362, 13, 4, timber);
    // Window with a separate moving sky and hills behind the mullions.
    box(59, 42, 140, 109, 18, shade(wood, -.20));
    box(61, 40, 136, 106, 16, timber);
    final pane = RRect.fromRectAndRadius(
        const Rect.fromLTWH(69, 47, 120, 91), const Radius.circular(11));
    canvas.save();
    canvas.clipRRect(pane);
    box(68, 45, 124, 96, 0,
        night ? const Color(0xff193868) : const Color(0xff7cddfb));
    if (night) {
      oval(160, 69, 28, 28, cream);
      oval(166, 65, 25, 25, const Color(0xff193868));
      for (int i = 0; i < 14; i++) {
        canvas.drawCircle(Offset(74.0 + i * 43 % 110, 52.0 + i * 19 % 50),
            1 + .5 * math.sin(t + i), brush..color = cream);
      }
    } else {
      oval(160, 68, 31, 31, const Color(0xffffdf69));
      final drift = math.sin(t) * 10;
      oval(97 + drift, 74, 55, 14, Colors.white);
      oval(98 + drift, 69, 25, 18, Colors.white);
    }
    oval(86, 145, 145, 85,
        night ? const Color(0xff205574) : const Color(0xff68ba79));
    oval(175, 144, 148, 65,
        night ? const Color(0xff173e4c) : const Color(0xff308d70));
    canvas.restore();
    box(126, 46, 6, 94, 1, cream);
    box(68, 90, 121, 5, 1, cream);
    box(51, 139, 155, 11, 5, wood);
    box(50, 137, 156, 6, 3, cream);
    // Framed landscape.
    box(221, 53, 62, 69, 6, wood);
    box(225, 56, 54, 61, 3, cream);
    box(229, 61, 46, 51, 2, const Color(0xff5eacbf));
    oval(260, 74, 14, 14, const Color(0xffffd264));
    poly(const [
      Offset(229, 106),
      Offset(246, 79),
      Offset(256, 95),
      Offset(264, 88),
      Offset(275, 106),
      Offset(275, 112),
      Offset(229, 112)
    ], const Color(0xff166968));
    poly(const [Offset(240, 88), Offset(246, 79), Offset(252, 88)], cream);
    // A shelf and a leafy plant.
    box(296, 111, 63, 8, 2, wood);
    for (int i = 0; i < 4; i++) {
      final h = 25.0 + (i * 7 % 14), x = 301.0 + i * 9;
      box(x, 111 - h, 8, h, 1,
          [ink, const Color(0xffe56950), cream, const Color(0xff15998c)][i]);
      box(x + 1, 105, 6, 2, 1, const Color(0xfff7be6d));
    }
    oval(346, 103, 17, 16, Colors.amber);
    line(344, 96, 348, 89, 2, wood);
    oval(326, 221, 69, 11, const Color(0x33163346));
    for (var i = 0; i < 7; i++) {
      canvas.save();
      canvas.translate(326, 187);
      canvas.rotate((i - 3) * .33 + .025 * math.sin(t + i));
      final h = 35.0 + i * 13 % 20;
      oval(0, -h / 2, 17, h,
          i.isEven ? const Color(0xff11755c) : const Color(0xff48ab63));
      line(0, -1, 0, -h * .8, 1.4, const Color(0xff97ce70));
      canvas.restore();
    }
    poly(const [
      Offset(305, 184),
      Offset(347, 184),
      Offset(340, 219),
      Offset(312, 219)
    ], const Color(0xffb25534));
    box(302, 181, 48, 9, 3, cream);
    box(313, 198, 26, 4, 2, cream);
    // Woven rug.
    oval(202, 268, 320, 93, const Color(0x55391c22));
    oval(202, 265, 321, 93, rug);
    oval(202, 265, 302, 82, cream);
    oval(202, 265, 291, 76, rug);
    oval(202, 265, 224, 55, shade(rug, .2));
    for (int i = 0; i < 18; i++) {
      final a = i * math.pi / 9;
      final x = 202 + 131 * math.cos(a), y = 265 + 32 * math.sin(a);
      poly([
        Offset(x - 5, y),
        Offset(x, y - 3),
        Offset(x + 5, y),
        Offset(x, y + 3)
      ], cream);
    }
    // Sofa with recessed seat, piped cushions and turned feet.
    oval(117, 239, 181, 25, const Color(0x44291d19));
    for (final x in [50.0, 173.0]) {
      box(x, 216, 13, 27, 5, wood);
    }
    box(37, 156, 164, 70, 19, shade(sofa, -.25));
    for (final x in [41.0, 119.0]) {
      box(x, 154, 77, 65, 16, sofa);
      box(x + 7, 157, 63, 4, 2, shade(sofa, .35));
      oval(x + 38, 178, 7, 7, shade(sofa, -.22));
    }
    box(35, 203, 169, 30, 12, shade(sofa, -.16));
    box(49, 193, 141, 25, 10, shade(sofa, .23));
    box(53, 211, 135, 6, 3, sofa);
    for (final x in [29.0, 179.0]) {
      box(x, 184, 30, 48, 12, shade(sofa, -.12));
      box(x, 182, 30, 18, 9, shade(sofa, .18));
    }
    canvas.save();
    canvas.translate(82, 185);
    canvas.rotate(-.25);
    box(-17, -18, 36, 36, 8, cream);
    poly(const [Offset(0, -12), Offset(12, 0), Offset(0, 12), Offset(-12, 0)],
        rug);
    canvas.restore();
    // Suspended fairy lights.
    double sag(double x) => 17 + 22 * math.sin(x / 400 * math.pi);
    for (double x = 0; x < 400; x += 8) {
      line(x, sag(x), x + 8, sag(x + 8), 1.6, ink);
    }
    if (night) {
      box(0, 0, 400, 320, 0, const Color(0x6911234d));
    }
    for (int i = 0; i < 12; i++) {
      final x = 24.0 + 32 * i, y = sag(x);
      line(x, y, x, y + 5, 3, ink);
      glow(x, y + 8, (night ? 28 : 12) + 3 * math.sin(t + i),
          night ? const Color(0x99ffce59) : const Color(0x99fffddd));
      oval(x, y + 8, 8, 10,
          i.isEven ? const Color(0xffffdf66) : const Color(0xfffff8ce));
    }
    if (night) {
      glow(201, 147, 180, const Color(0x44ffcd6b));
    }
    oval(222, 256, 97, 17, const Color(0x44291820));
    oval(311, 271, 75, 12, const Color(0x44291820));
    canvas.save();
    canvas.translate(309, 237);
    canvas.rotate(.035 * math.sin(t));
    drawToy(canvas, room[Zone.toy]!, t);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CottagePainter oldDelegate) =>
      night != oldDelegate.night ||
      room != oldDelegate.room ||
      clock != oldDelegate.clock;
}

void drawToy(Canvas c, Furnishing item, double phase) {
  final p = Paint();
  void block(double x, double y, double w, double h, Color col,
          [double r = 4]) =>
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          p..color = col);
  void dot(double x, double y, double r, Color col) =>
      c.drawCircle(Offset(x, y), r, p..color = col);
  void poly(List<Offset> pts, Color col) =>
      c.drawPath(Path()..addPolygon(pts, true), p..color = col);
  const red = Color(0xffef4347),
      gold = Color(0xffffc134),
      blue = Color(0xff196dc0);
  switch (item) {
    case Furnishing.boat:
      block(-2, -30, 4, 46, wood);
      poly(const [Offset(3, -29), Offset(26, 6), Offset(3, 6)], Colors.white);
      poly(const [Offset(-5, -21), Offset(-25, 6), Offset(-5, 6)], gold);
      poly(const [
        Offset(-35, 10),
        Offset(35, 10),
        Offset(21, 29),
        Offset(-21, 29)
      ], blue);
      block(-35, 9, 70, 5, red);
      for (final x in [-14.0, 0.0, 14.0]) {
        dot(x, 20, 3, cream);
      }
    case Furnishing.ball:
      dot(0, 3, 29, red);
      for (int i = 0; i < 3; i++) {
        c.drawArc(
            const Rect.fromLTWH(-29, -26, 58, 58),
            i * 2 * math.pi / 3 + .12 * math.sin(phase),
            math.pi / 3,
            true,
            p..color = cream);
      }
      dot(0, 3, 8, blue);
      dot(-11, -12, 5, Colors.white70);
    case Furnishing.rocket:
      poly(const [
        Offset(-18, 10),
        Offset(-30, 29),
        Offset(0, 23),
        Offset(29, 29),
        Offset(17, 9)
      ], red);
      block(-16, -23, 32, 49, Colors.white, 14);
      poly(const [Offset(-15, -12), Offset(0, -37), Offset(15, -12)], red);
      dot(0, 2, 10, ink);
      dot(0, 2, 7, Colors.lightBlueAccent);
      block(-9, 21, 18, 6, blue);
    case Furnishing.robot:
      for (final x in [-12.0, 12.0]) {
        block(x - 6, 13, 12, 18, ink);
        block(x - 7, 25, 14, 6, blue);
      }
      block(-2, -31, 4, 13, ink);
      dot(0, -32, 5, red);
      for (final x in [-24.0, 24.0]) {
        block(x - 4, -2, 8, 21, blue);
      }
      block(-19, -8, 38, 31, const Color(0xff159886));
      block(-25, -26, 50, 29, cream, 8);
      block(-20, -20, 40, 18, ink, 8);
      for (final x in [-10.0, 10.0]) {
        dot(x + math.sin(phase) * 2, -11, 4, Colors.cyanAccent);
      }
      dot(0, 12, 5, gold);
    default:
      break;
  }
}
