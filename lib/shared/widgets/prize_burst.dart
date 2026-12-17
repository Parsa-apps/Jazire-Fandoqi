import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/growth/growth_store.dart';

const _gold = Color(0xffffce4d);

/// Plays once for a positive award. Never changes the balance.
class PrizeBurst extends StatelessWidget {
  final Widget child;
  final int stars;
  const PrizeBurst({super.key, required this.stars, required this.child});
  @override
  Widget build(BuildContext context) {
    if (stars <= 0 ||
        MediaQuery.disableAnimationsOf(context) ||
        GrowthStore.reduceMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1250),
      child: child,
      builder: (_, t, content) =>
          CustomPaint(foregroundPainter: _Stars(t), child: content),
    );
  }
}

class _Stars extends CustomPainter {
  final double t;
  _Stars(this.t);
  @override
  void paint(Canvas c, Size size) {
    if (t <= 0 || t >= 1) return;
    final brush = Paint();
    final center = size.center(Offset.zero);
    for (int i = 0; i < 24; i++) {
      final a = math.pi * i / 12;
      final r = size.shortestSide * (.15 + .30 * Curves.easeOut.transform(t));
      final pos = center + Offset.fromDirection(a, r) + Offset(0, 22 * t * t);
      final radius = (6 + i % 5) * math.sin(t * math.pi);
      final star = Path()
        ..addPolygon([
          for (int j = 0; j < 10; j++)
            pos +
                Offset.fromDirection(a + j * math.pi / 5 + t * 2,
                    j.isEven ? radius : radius * .43)
        ], true);
      c.drawPath(
          star,
          brush
            ..color =
                const [_gold, Color(0xff68e6d3), Color(0xffff8551)][i % 3]);
    }
  }

  @override
  bool shouldRepaint(_Stars oldDelegate) => oldDelegate.t != t;
}
