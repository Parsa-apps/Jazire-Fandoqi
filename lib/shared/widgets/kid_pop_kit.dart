import 'package:flutter/material.dart';

import '../../app/app_fonts.dart';
import '../../app/kid_pop_style.dart';
import 'kid_motion.dart';

/// ══════════════════════════════════════════════════════════════════════════
/// 🍭 KID POP KIT — کارت/دکمه/برچسب آماده برای تم کودکانه
///
/// همه آفلاین و سبک: رنگ + حاشیۀ استیکری + سایۀ سخت، بدون بلور.
/// هر ویجت `child` را دست‌نخورده داخل خودش می‌گذارد، پس تست‌های
/// find.text / find.byKey بعد از جایگزینی هم سبز می‌مانند.
/// ══════════════════════════════════════════════════════════════════════════

/// 🃏 کارت استیکری: سطح سفید، حاشیۀ رنگی ضخیم، سایۀ تُپل، فشردن ژله‌ای.
class StickerCard extends StatelessWidget {
  const StickerCard({
    super.key,
    required this.child,
    this.accent,
    this.index = 0,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.radius = 28,
    this.enter = true,
    this.breath = false,
    this.fill,
    this.glow = false,
  });

  final Widget child;
  final Color? accent;
  final int index;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// ورود پلکانی هنگام ساخت صفحه.
  final bool enter;

  /// نبض آرام (فقط برای دکمۀ طلایی/جایزه).
  final bool breath;
  final Color? fill;

  /// سایۀ رنگی نرم پشت کارت (برای آیتم‌های ویژه).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final c = accent ?? KidPop.accentAt(index);
    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        gradient: fill == null
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[KidPop.tint(fill!, 0.22), fill!],
              ),
        color: fill == null ? Colors.white : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: KidPop.edge(c), width: 3.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: KidPop.edge(c).withOpacity(0.9),
            offset: const Offset(0, 6),
            blurRadius: 0,
          ),
          if (glow)
            BoxShadow(
              color: c.withOpacity(0.28),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );

    card = SquashTap(onTap: onTap, child: card);
    if (breath) card = BreathLoop(amount: 0.035, child: card);
    if (enter) card = PopEntrance(index: index, child: card);
    return card;
  }
}

/// 🟠 دکمۀ تُپل «فشار واقعی»: لبۀ سخت زیر دکمه هنگام فشردن کوتاه می‌شود
/// و دکمه داخلش فرو می‌رود — همان حس دکمۀ پلاستیکی اسباب‌بازی.
class ChunkyCta extends StatefulWidget {
  const ChunkyCta({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.expand = false,
    this.height = 62,
    this.depth = 7,
    this.breath = false,
    this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final bool expand;
  final double height;

  /// ارتفاع لبۀ سه‌بعدی در حالت آزاد.
  final double depth;
  final bool breath;
  final TextStyle? textStyle;

  @override
  State<ChunkyCta> createState() => _ChunkyCtaState();
}

class _ChunkyCtaState extends State<ChunkyCta> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final base = widget.color ?? KidPop.grape;
    final edge = KidPop.edge(base);
    final motion = enabled && !KidMotion.reduced(context);
    final depth = motion && _down ? 2.0 : widget.depth;

    Widget button = AnimatedContainer(
      duration: _down ? KidMotion.tap : KidMotion.pop,
      curve: _down ? Curves.easeOut : Curves.easeOutBack,
      transform: Matrix4.identity()
        ..translate(0.0, motion && _down ? (widget.depth - depth) * 0.55 : 0.0),
      decoration: BoxDecoration(
        color: enabled ? base : KidPop.tint(base, 0.55),
        borderRadius: BorderRadius.circular(widget.height / 2.2),
        border: Border.all(color: enabled ? edge : edge.withOpacity(0.5), width: 3),
        boxShadow: <BoxShadow>[
          BoxShadow(color: edge, offset: Offset(0, depth), blurRadius: 0),
        ],
      ),
      child: SizedBox(
        height: widget.height,
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (widget.icon != null) ...<Widget>[
                Icon(widget.icon, color: Colors.white, size: 24),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: widget.textStyle ??
                      AppFonts.kids(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.breath && enabled) button = BreathLoop(amount: 0.03, child: button);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTap: enabled
            ? () {
                widget.onPressed?.call();
                if (mounted) setState(() => _down = false);
              }
            : null,
        child: widget.expand ? SizedBox(width: double.infinity, child: button) : button,
      ),
    );
  }
}

/// 🏷️ برچسب آب‌نباتی («۱۲ قصه»، «رایگان»، «جدید»).
class PopChip extends StatelessWidget {
  const PopChip({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.index = 0,
    this.dark = false,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final int index;

  /// روی پس‌زمینۀ تیره: متن تیره روی رنگ روشن.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = color ?? KidPop.accentAt(index);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? KidPop.tint(c, 0.88) : c,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: KidPop.edge(c), width: 2.4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 15, color: dark ? KidPop.edge(c) : Colors.white),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: AppFonts.kids(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: dark ? KidPop.edge(c) : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
