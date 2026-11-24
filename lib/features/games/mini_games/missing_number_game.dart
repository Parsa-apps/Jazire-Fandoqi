import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart';
import '../../../core/growth/persian_digits.dart';
import 'mini_game_models.dart';
import 'mini_game_scaffold.dart';

/// ═══════════════════════════════════════════════════════════════
/// ❓ عدد گم‌شده — بازی ۱۱ از شهر بازی‌های تازه (نسخهٔ ۸.۰.۰)
///
/// یک ردیفِ سه‌عددیِ پشت‌سرهم که یک جای آن خالی است؛ کودک عددِ
/// جاافتاده را از بین گزینه‌ها پیدا می‌کند. پایهٔ درک «قبل و بعد»
/// و شمارش پیوسته است و با درک مکانی اعداد در محور ذهنی همراه می‌شود.
/// مهارت: counting | مأموریت: counting
/// ═══════════════════════════════════════════════════════════════
class MissingNumberGame extends StatelessWidget {
  const MissingNumberGame({super.key});

  static const MiniGameSpec spec = MiniGameSpec(
    title: 'عدد گم‌شده ❓',
    gameId: 'عدد گم‌شده',
    skill: 'counting',
    missionId: 'counting',
    gradient: AppGradients.ocean,
    introCoach: 'یک عدد جا افتاده است! یکی‌یکی بشمار و پیدایش کن ❓',
    rewardCoach: 'شمارش بی‌نقص! هیچ عددی دیگر گم نمی‌شود 🔢🌟',
    rounds: 6,
  );

  /// ساخت دورها — خالص و قابل تست واحد.
  ///
  /// هر دور یک توالیِ سه‌عددیِ متوالی (۱ تا ۲۰) با یک جای خالی در
  /// جای تصادفی (اول/وسط/آخر) است. گزینه‌ها سه عدد‌اند: پاسخ درست
  /// و دو مزاحمِ نزدیک (حداکثر ±۳) که با عددِ درست و اعدادِ نمایان
  /// تکرار نمی‌شوند.
  static List<MiniGameRound> buildRounds({
    int count = 6,
    Random? rng,
  }) {
    final random = rng ?? Random();
    // شروع هر توالی: ۱ تا ۱۸ تا سه‌عددیِ متوالی کامل در بازهٔ ۱..۲۰ بسازد.
    final starts = List<int>.generate(18, (i) => i + 1)..shuffle(random);
    final rounds = <MiniGameRound>[];
    for (var i = 0; i < count && i < starts.length; i++) {
      final start = starts[i];
      final triple = <int>[start, start + 1, start + 2];
      final blankIndex = random.nextInt(3);
      final answer = triple[blankIndex];
      final options = <MiniGameOption>[
        MiniGameOption(PersianDigits.toFa(answer), correct: true),
        for (final distractor in _distractorsFor(answer, triple, random))
          MiniGameOption(PersianDigits.toFa(distractor)),
      ]..shuffle(random);
      final scene = <String>[
        for (var j = 0; j < 3; j++)
          j == blankIndex ? '⬜' : PersianDigits.toFa(triple[j]),
      ].join('  ');
      rounds.add(MiniGameRound(
        prompt: 'کدام عدد جا مانده است؟',
        scene: scene,
        sceneFontSize: 52,
        sceneIsText: true,
        options: options,
        hint: 'از اولِ ردیف یکی‌یکی بشمار؛ عددِ وسطِ راه گم شده! 😉',
      ));
    }
    return rounds;
  }

  /// دو مزاحمِ یکتا در بازهٔ ۱..۲۰، نزدیک به پاسخ ولی نه در خود توالی.
  static List<int> _distractorsFor(
    int answer,
    List<int> sequence,
    Random random,
  ) {
    final taken = <int>{...sequence};
    final candidates = <int>[
      for (var d = 1; d <= 3; d++) ...<int>[answer - d, answer + d],
      answer + 4,
      answer - 4,
    ].where((n) => n >= 1 && n <= 20 && !taken.contains(n));
    final picked = candidates.toSet().toList()..shuffle(random);
    return picked.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MiniGameScaffold(
      spec: spec,
      roundFactory: () => buildRounds(),
    );
  }
}
