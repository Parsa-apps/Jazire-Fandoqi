import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_fonts.dart';
import '../../../app/island_world_style.dart';
import '../../../core/audio_service.dart';
import '../../../core/game_data.dart';
import '../../../core/growth/growth.dart';
import '../../../presentation/providers/game_state_provider.dart';
import '../../growth/certificates_screen.dart';
import '../../growth/weekly_report_screen.dart';

/// ═══════════════════════════════════════════════════════════════
/// 📘 REPORT CARD TAB — تب کارنامه و پیشرفت تحصیلی کودک
/// ═══════════════════════════════════════════════════════════════
class ReportCardTab extends ConsumerWidget {
  const ReportCardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(gameStateProvider);
    final total = GameData.totalCorrect + GameData.totalWrong;
    final rate = total == 0 ? 0 : (GameData.totalCorrect / total * 100).toInt();
    final minutes = GameData.todayPlayMinutes;

    return Scaffold(
      backgroundColor: IslandWorldPalette.paper,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // هدر کارنامه
              _buildHeader(context, rate),

              const SizedBox(height: 16),

              // خلاصه آمار عملکرد
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      emoji: '🎯',
                      title: 'پاسخ‌های درست',
                      value: PersianDigits.toFa(GameData.totalCorrect),
                      color: IslandWorldPalette.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      emoji: '⏱️',
                      title: 'زمان یادگیری امروز',
                      value: '${PersianDigits.toFa(minutes)} دقیقه',
                      color: IslandWorldPalette.deepOcean,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── نسخه ۷: سطح جزیره و نوار تجربه ──
              _buildIslandLevelCard(),

              const SizedBox(height: 16),

              // پیشرفت در دروس و مهارت‌ها
              _familyPractice(),
              const SizedBox(height: 18),
              _sectionTitle('🌱 هدف تمرین هر موضوع • ۲۰ تلاش'),
              const SizedBox(height: 8),
              _buildSubjectsProgress(),

              const SizedBox(height: 20),

              // گواهینامه‌ها و مدارک پایان دوره
              _sectionTitle(
                '📜 کارنامه‌ها و گواهی‌های افتخار',
              ),
              const SizedBox(height: 8),
              _buildCertificatesTile(context),

              const SizedBox(height: 14),

              // دکمه گزارش تحلیلی کامل والدین
              GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  AudioService.select();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const WeeklyReportScreen()),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: IslandWorldPalette.skyMist,
                    borderRadius: BorderRadius.circular(
                      IslandWorldMetrics.buttonRadius,
                    ),
                    border: Border.all(
                      color: IslandWorldPalette.deepOcean.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: IslandWorldPalette.deepOcean.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.analytics_rounded,
                        color: IslandWorldPalette.deepOcean,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'مشاهده گزارش تفصیلی والدین',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.vazirmatn(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: IslandWorldPalette.deepOcean,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int rate) {
    final header = Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: IslandWorldGradients.sky,
        borderRadius: BorderRadius.circular(IslandWorldMetrics.cardRadius),
        border: Border.all(color: Colors.white.withOpacity(0.84), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: IslandWorldPalette.deepOcean.withOpacity(0.14),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: IslandWorldPalette.honey.withOpacity(0.28),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('📘', style: TextStyle(fontSize: 34)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'کارنامه پیشرفت تحصیلی',
                  style: AppFonts.kids(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: IslandWorldPalette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  GameData.totalCorrect + GameData.totalWrong == 0
                      ? 'اولین بازی را شروع کنیم!'
                      : 'پاسخ‌های درست در همهٔ تلاش‌ها: ${PersianDigits.toFa(rate)}٪',
                  style: AppFonts.vazirmatn(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: IslandWorldPalette.deepOcean.withOpacity(0.86),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final animationsDisabled =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (animationsDisabled) return header;

    return header
        .animate()
        .fadeIn(duration: IslandWorldMetrics.routeTransition)
        .slideY(
          begin: -0.08,
          duration: IslandWorldMetrics.routeTransition,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildStatCard({
    required String emoji,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: IslandWorldPalette.paper,
        borderRadius: BorderRadius.circular(IslandWorldMetrics.buttonRadius),
        border: Border.all(color: color.withOpacity(0.28), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: IslandWorldPalette.ink.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(
            title,
            style: AppFonts.vazirmatn(
              fontSize: 11,
              color: IslandWorldPalette.mutedInk,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppFonts.vazirmatn(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: AppFonts.vazirmatn(
        fontSize: 15.5,
        fontWeight: FontWeight.w900,
        color: IslandWorldPalette.ink,
      ),
    );
  }

  /// ── نسخه ۷: کارت سطح جزیره — تجربهٔ یادگیری کودک ──
  Widget _buildIslandLevelCard() {
    final level = GameData.islandLevel;
    final progress = GameData.islandLevelProgress;
    final remaining = GameData.xpToNextIslandLevel;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: IslandWorldGradients.meadow,
        borderRadius: BorderRadius.circular(IslandWorldMetrics.cardRadius),
        border: Border.all(
          color: IslandWorldPalette.foliage.withOpacity(0.38),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: IslandWorldPalette.foliageDeep.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🐿️', style: TextStyle(fontSize: 30)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'سطح جزیره: ${PersianDigits.toFa(level)} — ${GameData.islandLevelTitle}',
                  style: AppFonts.vazirmatn(
                    color: IslandWorldPalette.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${PersianDigits.toFa(GameData.xp)} تجربه',
                style: AppFonts.vazirmatn(
                  color: IslandWorldPalette.deepOcean,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius:
                BorderRadius.circular(IslandWorldMetrics.buttonRadius),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: IslandWorldPalette.softOutline,
              valueColor: const AlwaysStoppedAnimation<Color>(
                IslandWorldPalette.foliageDeep,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${PersianDigits.toFa(remaining)} تجربه تا سطح بعد — با بازی و یادگیری جمع می‌شود',
            style: AppFonts.vazirmatn(
              color: IslandWorldPalette.ink,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _familyPractice() {
    const activities = {
      'sequence': (
        'حافظهٔ ترتیبی',
        'نام دو وسیله را بگویید و از کودک بخواهید به همان ترتیب آن‌ها را نشان بدهد.'
      ),
      'patterns': (
        'الگوسازی',
        'با قاشق و چنگال یک ردیف تکراری بسازید و از کودک بخواهید جای خالی را پر کند.'
      ),
      'reading': (
        'درک قصه',
        'با هم قصه‌ای را تعریف کنید. بپرسید اگر جای شخصیت قصه بودی، چه می‌کردی؟'
      ),
      'counting': (
        'شمارش',
        'پنج قاشق روی میز بگذارید. یکی را بردارید و دوباره با هم بشمارید.'
      ),
      'math': (
        'ریاضی',
        'دو سیب کنار یک سیب بگذارید. از کودک بخواهید با جابه‌جایی سیب‌ها جمع را نشان دهد.'
      ),
      'alphabet': (
        'الفبا',
        'نام سه وسیله را بگویید و صدای اول هر کدام را با هم پیدا کنید.'
      ),
      'time': (
        'ساعت',
        'عقربه‌های ساعت را روی کاغذ بکشید و زمان صبحانه را نشان دهید.'
      ),
      'logic': (
        'منطق',
        'سه وسیله انتخاب کنید. از کودک بپرسید کدام متفاوت است و چرا.'
      ),
      'colors': (
        'رنگ‌ها',
        'در اتاق دو وسیلهٔ همرنگ پیدا کنید و رنگشان را نام ببرید.'
      ),
      'shapes': ('شکل‌ها', 'در خانه یک شکل گرد و یک شکل چهارگوش پیدا کنید.'),
      'concepts': (
        'اندازه‌ها',
        'دو لیوان را کنار هم بگذارید و بزرگ‌تر را نشان دهید.'
      ),
      'vocab': (
        'واژه‌ها',
        'یک کلمه بگویید و با هم برایش یک جملهٔ کوتاه بسازید.'
      ),
    };
    final active =
        activities.keys.where((key) => GameData.practiceFor(key).questions > 0);
    final key = active.firstWhere((k) => GameData.practiceFor(k).needsSupport,
        orElse: () => active.isEmpty ? 'counting' : active.first);
    final lesson = activities[key]!;
    final sample = GameData.practiceFor(key);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFE0F8EC), Color(0xFFFFF8D9)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFC5E6DA)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('بازی خانوادگی امروز • ${lesson.$1}',
            style: AppFonts.kids(
                color: const Color(0xFF155348),
                fontSize: 17,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        if (sample.questions > 0)
          Text(
              'در ${PersianDigits.toFa(sample.questions)} پرسش اخیر، ${PersianDigits.toFa(sample.correct)} پاسخ در تلاش اول درست بود.',
              style: AppFonts.vazirmatn(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: IslandWorldPalette.ink)),
        Text(lesson.$2,
            style: AppFonts.vazirmatn(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: IslandWorldPalette.ink)),
      ]),
    );
  }

  Widget _buildSubjectsProgress() {
    const subjects = {
      'reading': 'درک قصه',
      'patterns': 'الگوسازی',
      'sequence': 'حافظهٔ ترتیبی',
      'alphabet': 'فارسی و الفبا',
      'math': 'ریاضی',
      'counting': 'شمارش',
      'colors': 'رنگ‌ها',
      'concepts': 'مفاهیم',
      'logic': 'هوش و منطق',
      'animals': 'جانوران',
      'time': 'ساعت',
      'shapes': 'شکل‌ها',
      'vocab': 'واژه‌ها',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(IslandWorldMetrics.cardRadius),
        border: Border.all(color: IslandWorldPalette.softOutline),
      ),
      child: Column(children: [
        for (final item in subjects.entries)
          if (item.key == 'alphabet' ||
              item.key == 'math' ||
              item.key == 'counting' ||
              (GameData.skills[item.key] ?? 0) > 0 ||
              GameData.practiceFor(item.key).questions > 0)
            _practiceRow(item.key, item.value),
      ]),
    );
  }

  Widget _practiceRow(String key, String title) {
    final attempts = GameData.skills[key] ?? 0;
    final sample = GameData.practiceFor(key);
    final met = attempts >= 20;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 12, alignment: WrapAlignment.spaceBetween, children: [
          Text(title,
              style: AppFonts.kids(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: IslandWorldPalette.ink)),
          Text('${PersianDigits.toFa(attempts)} تلاش',
              style: AppFonts.vazirmatn(
                  color: IslandWorldPalette.deepOcean,
                  fontSize: 14,
                  fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          semanticsLabel: 'هدف تمرین $title',
          semanticsValue: '${PersianDigits.toFa(attempts)} تلاش',
          value: (attempts / 20).clamp(0.0, 1.0),
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: const Color(0xFFEDF3FA),
          color:
              met ? IslandWorldPalette.foliage : IslandWorldPalette.deepOcean,
        ),
        const SizedBox(height: 5),
        Text(
            sample.questions == 0
                ? 'هنوز نتیجهٔ تلاش اول ثبت نشده'
                : 'درست در تلاش اول: ${PersianDigits.toFa(sample.correct)} از ${PersianDigits.toFa(sample.questions)} پرسش اخیر',
            style: AppFonts.vazirmatn(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: IslandWorldPalette.ink)),
      ]),
    );
  }

  Widget _buildCertificatesTile(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        AudioService.tap();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CertificatesScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: IslandWorldPalette.paper,
          borderRadius: BorderRadius.circular(IslandWorldMetrics.buttonRadius),
          border: Border.all(color: IslandWorldPalette.softOutline),
          boxShadow: [
            BoxShadow(
              color: IslandWorldPalette.deepOcean.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: IslandWorldPalette.skyMist,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text('📜', style: TextStyle(fontSize: 26)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'گواهی‌های افتخار و فارغ‌التحصیلی',
                    style: AppFonts.vazirmatn(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: IslandWorldPalette.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'دریافت مدرک پایان دوره‌های آموزشی با نام کودک',
                    style: AppFonts.vazirmatn(
                      fontSize: 11,
                      color: IslandWorldPalette.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: IslandWorldPalette.deepOcean,
            ),
          ],
        ),
      ),
    );
  }
}
