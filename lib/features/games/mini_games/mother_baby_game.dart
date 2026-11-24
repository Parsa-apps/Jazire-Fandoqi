import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/app_colors.dart';
import 'mini_game_models.dart';
import 'mini_game_scaffold.dart';

/// ═══════════════════════════════════════════════════════════════
/// 🐣 مادر و بچه — بازی ۱۲ از شهر بازی‌های تازه (نسخهٔ ۸.۰.۰)
///
/// نوزاد یک حیوان نشان داده می‌شود و کودک مادرش را از بین
/// گزینه‌ها پیدا می‌کند. پایهٔ شناخت جانوران، توجه به جزئیات
/// بصری (پرها، گوش‌ها، دم) و واژگان «نوزاد/مادر» است.
/// مهارت: animals
/// ═══════════════════════════════════════════════════════════════
class MotherBabyGame extends StatelessWidget {
  const MotherBabyGame({super.key});

  static const MiniGameSpec spec = MiniGameSpec(
    title: 'مادر و بچه 🐣',
    gameId: 'مادر و بچه',
    skill: 'animals',
    gradient: AppGradients.sunset,
    introCoach: 'این نوزاد کیست؟ مادرش را برایش پیدا کن 🐣💗',
    rewardCoach: 'تو حیوانات و بچه‌هایشان را خیلی خوب می‌شناسی! 🐣🌿',
    rounds: 6,
  );

  /// زوج‌های نوزاد → مادر با نام فارسی نوزاد (برای راهنما و پرامپت).
  static const Map<String, String> babies = <String, String>{
    '🐣': 'جوجه',
    '🐱': 'بچه‌گربه',
    '🐶': 'بچه‌سگ',
    '🐰': 'بچه‌خرگوش',
    '🐴': 'کره‌اسب',
    '🐮': 'گوساله',
    '🐷': 'بچه‌خوک',
  };

  static const Map<String, String> mothers = <String, String>{
    '🐔': 'مرغ',
    '🐈': 'گربه',
    '🐕': 'سگ',
    '🐇': 'خرگوش',
    '🐎': 'اسب',
    '🐄': 'گاو',
    '🐖': 'خوک',
  };

  /// رابطهٔ نوزاد → مادر (نوار کلیدی با زوج‌های بالا یکسان است).
  static const Map<String, String> babyToMother = <String, String>{
    '🐣': '🐔',
    '🐱': '🐈',
    '🐶': '🐕',
    '🐰': '🐇',
    '🐴': '🐎',
    '🐮': '🐄',
    '🐷': '🐖',
  };

  /// ساخت دورها — خالص و قابل تست واحد.
  ///
  /// هر دور یک نوزاد را صحنه می‌کند و سه مادر (پاسخ درست + دو
  /// مزاحم) ارائه می‌دهد. نوزادها در یک جلسه تکرار نمی‌شوند تا
  /// از هر ۷ زوج، در ۶ دور، شش زوج متفاوت دیده شود.
  static List<MiniGameRound> buildRounds({
    int count = 6,
    int optionCount = 3,
    Random? rng,
  }) {
    final random = rng ?? Random();
    final babyEmojis = babies.keys.toList()..shuffle(random);
    final rounds = <MiniGameRound>[];
    for (var i = 0; i < count && i < babyEmojis.length; i++) {
      final baby = babyEmojis[i];
      final mother = babyToMother[baby]!;
      final otherMothers = mothers.keys.where((m) => m != mother).toList()
        ..shuffle(random);
      final mainCount = (optionCount - 1).clamp(2, mothers.length - 1);
      final options = <MiniGameOption>[
        MiniGameOption(mother, correct: true),
        for (var j = 0; j < mainCount; j++) MiniGameOption(otherMothers[j]),
      ]..shuffle(random);
      final babyName = babies[baby]!;
      rounds.add(MiniGameRound(
        prompt: 'مادرِ این نوزاد کدام است؟',
        scene: baby,
        sceneFontSize: 64,
        options: options,
        hint: 'این «$babyName» است؛ مادرش را در حالت بزرگ‌تر پیدا کن 😉',
      ));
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
