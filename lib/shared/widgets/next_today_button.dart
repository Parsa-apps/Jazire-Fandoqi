import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/game_data.dart';
import '../../core/learning/today_path.dart';
import 'today_complete_sheet.dart';

/// دکمهٔ «کار بعدی امروز» — حلقهٔ هدایت‌شده بعد از تمام‌شدن یک فعالیت.
class NextTodayButton extends StatelessWidget {
  final bool outlined;

  const NextTodayButton({
    super.key,
    this.outlined = false,
  });

  static Future<void> go(BuildContext context) async {
    if (!context.mounted) return;
    final next = TodayPath.forChild();
    HapticFeedback.lightImpact();
    AudioService.select();
    if (next.allDone || next.route == '/home' || next.route == '/parent') {
      if (next.allDone && context.mounted) {
        await showTodayCompleteSheet(context);
      }
      if (!context.mounted) return;
      Navigator.of(context).popUntil(
        (route) => route.isFirst || route.settings.name == '/home',
      );
      return;
    }
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pushReplacementNamed(next.route);
    } else {
      navigator.pushNamed(next.route);
    }
  }

  String get _label {
    if (GameData.isDailyLimitReached) return 'وقت استراحت';
    final next = TodayPath.forChild();
    return next.allDone ? 'برگشت به جزیره' : 'بعدی: ${next.title}';
  }

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => go(context),
          child: Text(_label,
              style: AppFonts.vazirmatn(fontWeight: FontWeight.w800)),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => go(context),
        icon: const Icon(Icons.flag_rounded),
        label: Text(_label,
            style: AppFonts.vazirmatn(fontWeight: FontWeight.w900)),
      ),
    );
  }
}
