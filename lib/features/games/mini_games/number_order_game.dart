import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart';
import '../../../core/growth/persian_digits.dart';
import 'mini_game_models.dart';
import 'mini_game_scaffold.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🔢 ترتیب اعداد — بازی ۸ از دنیای بازی‌های تازه (نسخه ۷.۰.۰)
///
/// یک مجموعه عدد در هر جلسه: کودک در هر دور کوچک‌ترین عددِ
/// باقی‌مانده را انتخاب می‌کند و عملاً اعداد را مرتب می‌کند.
/// این بازی «دورهای وابسته» دارد؛ پس دورهایش از قبل به‌صورت
/// زنجیره ساخته می‌شوند (۵ دور = مرتب‌کردن ۵ عدد).
/// مهارت: counting | مأموریت: counting
/// ═══════════════════════════════════════════════════════════════
class NumberOrderGame extends StatelessWidget {
  const NumberOrderGame({super.key});

  static const MiniGameSpec spec = MiniGameSpec(
    title: 'ترتیب اعداد 🔢',
    gameId: 'ترتیب اعداد',
    skill: 'counting',
    missionId: 'counting',
    gradient: AppGradients.nightSky,
    introCoach: 'اعداد قاطی شده‌اند! از کوچک‌ترین شروع کن و به ترتیب بزن 🔢',
    rewardCoach: 'تو اعداد را مثل یک سرباز صف کشیدی! مرتب و مهربان 🎖️',
    rounds: 5,
  );

  /// ساخت دورها — خالص و قابل تست واحد.
  ///
  /// هر جلسه شش عدد یکتا؛ پنج انتخاب کمترین و عدد پایانی
  /// به‌طور طبیعی آخر صف قرار می‌گیرد.
  static List<MiniGameRound> buildRounds({Random? rng}) {
    final random = rng ?? Random();
    final numbers = List<int>.generate(20, (i) => i + 1)..shuffle(random);
    final remaining = numbers.take(6).toList()..sort();
    final rounds = <MiniGameRound>[];
    final ordered = <int>[];
    while (remaining.length > 1) {
      final smallest = remaining.first;
      final options = <MiniGameOption>[
        for (final n in remaining)
          MiniGameOption(PersianDigits.toFa(n), correct: n == smallest),
      ]..shuffle(random);
      rounds.add(MiniGameRound(
        prompt: 'حالا کوچک‌ترین عدد کدام است؟',
        scene: ordered.isEmpty
            ? '🪜 از کوچک‌ترین شروع کن!'
            : 'صف اعداد: ${ordered.map(PersianDigits.toFa).join('، ')}',
        sceneFontSize: 32,
        sceneIsText: true,
        options: options,
        hint:
            'بین این عددها، «${PersianDigits.toFa(smallest)}» از همه کوچک‌تر است 😉',
      ));
      ordered.add(remaining.removeAt(0));
    }
    return rounds;
  }

  @override
  Widget build(BuildContext context) {
    return MiniGameScaffold(
      spec: spec,
      roundFactory: () => buildRounds(),
    );
  }
}
