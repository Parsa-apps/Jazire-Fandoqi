import '../../shared/widgets/prize_burst.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/game_data.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/play_limit.dart';
import 'paint.dart';
import 'pattern.dart';

const _ink = Color(0xff183756),
    _green = Color(0xff056653),
    _cream = Color(0xfffff9e6);
TextStyle _title(double size, [Color color = _ink]) =>
    AppFonts.kids(fontSize: size, color: color, height: 1.45);
String _fa(int n) => PersianDigits.toFa(n);

class GardenTicket extends StatelessWidget {
  const GardenTicket({super.key, required this.compact});
  final bool compact;
  @override
  Widget build(BuildContext context) => Material(
      color: const Color(0xffd9ffed),
      elevation: 4,
      shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(26)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
          onTap: () {
            if (!canStartPlay(context)) return;
            AudioService.select();
            Navigator.of(context).push(MaterialPageRoute<void>(
                settings: const RouteSettings(name: '/garden'),
                builder: (_) => const GardenGame()));
          },
          child: SizedBox(
              height: compact ? 50 : 60,
              child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(children: [
                    SizedBox.square(
                        dimension: compact ? 38 : 46,
                        child: const ExcludeSemantics(
                            child: Wings(Butterfly.sun))),
                    Expanded(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(children: [
                              Text('باغ پروانه‌ها', style: _title(18)),
                              Text(
                                  GameData.isTodayStationDone('garden')
                                      ? 'تمرین دوباره'
                                      : '۵ معمای امروز',
                                  style: _title(12, _green)),
                            ]))),
                  ])))));
}

class GardenGame extends StatefulWidget {
  const GardenGame({super.key});
  @override
  State<GardenGame> createState() => _GardenGameState();
}

class _GardenGameState extends State<GardenGame>
    with SingleTickerProviderStateMixin {
  final random = math.Random();
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  final scroll = ScrollController();
  PatternPuzzle _generate() => PatternPuzzle.generate(
      random, GameData.practiceFor('patterns'), GameData.childAge);
  late PatternPuzzle puzzle = _generate();
  final collected = <Butterfly>[];
  final missed = <Butterfly>{};
  int round = 1, independent = 0;
  bool solved = false, finished = false, reward = false;
  bool get guided =>
      missed.isNotEmpty || GameData.practiceFor('patterns').needsSupport;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context)) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _pick(Butterfly kind) {
    if (solved || missed.contains(kind) || !canStartPlay(context)) return;
    final correct = kind == puzzle.answer;
    final first = missed.isEmpty;
    if (first || correct) {
      GameData.recordAnswer(
          correct: correct, skill: 'patterns', firstSubmission: first);
    }
    if (!correct) {
      AudioService.select();
      setState(() => missed.add(kind));
      return;
    }
    HapticFeedback.lightImpact();
    collected.add(kind);
    if (first) independent++;
    if (round == 5) {
      reward = GameData.grantStationStars('garden', 1) > 0;
      AudioService.playWin();
    } else {
      AudioService.playCorrect();
    }
    setState(() => solved = true);
  }

  void _next() {
    if (!solved) return;
    if (round < 5 && !canStartPlay(context)) return;
    setState(() {
      if (round == 5) {
        finished = true;
      } else {
        round++;
        puzzle = _generate();
        missed.clear();
        solved = false;
      }
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
            body: DecoratedBox(
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xff83ddf9), Color(0xfffff9bf)])),
                child: Stack(children: [
                  Positioned.fill(
                      child: RepaintBoundary(
                          child: CustomPaint(painter: Meadow(clock)))),
                  if (!finished)
                    Positioned(
                        bottom: 22,
                        left: 16,
                        right: 16,
                        child: IgnorePointer(
                            child:
                                ExcludeSemantics(child: _collection(motion)))),
                  SafeArea(
                      child: Column(children: [
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: Row(children: [
                          IconButton.filled(
                              style:
                                  IconButton.styleFrom(backgroundColor: _ink),
                              onPressed: () => Navigator.maybePop(context),
                              tooltip: 'بازگشت',
                              icon: const Icon(Icons.arrow_forward_rounded,
                                  textDirection: TextDirection.ltr,
                                  color: Colors.white)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: FittedBox(
                                  alignment: Alignment.centerRight,
                                  fit: BoxFit.scaleDown,
                                  child: Text('باغ پروانه‌ها',
                                      style: _title(24)))),
                          const SizedBox(width: 8),
                          for (int i = 1; i <= 5; i++)
                            Icon(
                                i < round || solved && i == round
                                    ? Icons.local_florist_rounded
                                    : Icons.circle,
                                size: i <= round ? 20 : 14,
                                color: i < round || solved && i == round
                                    ? const Color(0xffb52162)
                                    : i == round
                                        ? _green
                                        : Colors.white),
                        ])),
                    Expanded(
                        child: SingleChildScrollView(
                            controller: scroll,
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
                            child: Center(
                                child: ConstrainedBox(
                                    constraints:
                                        const BoxConstraints(maxWidth: 440),
                                    child: AnimatedSwitcher(
                                        duration: motion
                                            ? const Duration(milliseconds: 260)
                                            : Duration.zero,
                                        child: finished
                                            ? _result()
                                            : _board(motion)))))),
                  ]))
                ]))));
  }

  Widget _card(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _cream,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(
                color: Color(0x26164954), offset: Offset(0, 6), blurRadius: 12)
          ]),
      child: child);
  Widget _board(bool motion) => Column(key: ValueKey(round), children: [
        _card(Column(children: [
          Text('جای کدام پروانه خالی است؟',
              textAlign: TextAlign.center, style: _title(21)),
          const SizedBox(height: 6),
          Semantics(
              liveRegion: true,
              child: Text(
                  solved
                      ? 'آفرین! هر سه ردیف مثل هم شدند.'
                      : guided
                          ? 'بالای جای خالی را نگاه کن.'
                          : 'ردیف آخر را مثل بالایی‌ها بچین.',
                  textAlign: TextAlign.center,
                  style: _title(15, _green))),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (_, box) {
            final size = math.min(74.0,
                (box.maxWidth - 8 * puzzle.unit.length) / puzzle.unit.length);
            return Column(children: [
              for (int row = 0; row < 3; row++)
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (int i = 0; i < puzzle.unit.length; i++)
                    _tile(row, i, size, motion)
                ])
            ]);
          })
        ])),
        const SizedBox(height: 16),
        if (!solved)
          Container(
              decoration: BoxDecoration(
                  color: _green, borderRadius: BorderRadius.circular(26)),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final kind in puzzle.options)
                      Flexible(
                          child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 90),
                                  child: AspectRatio(
                                      aspectRatio: 1,
                                      child: Material(
                                          color: missed.contains(kind)
                                              ? const Color(0xffbbd6ce)
                                              : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          clipBehavior: Clip.antiAlias,
                                          child: InkWell(
                                              key: ValueKey(kind),
                                              onTap: missed.contains(kind)
                                                  ? null
                                                  : () => _pick(kind),
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  child: missed.contains(kind)
                                                      ? const Icon(
                                                          Icons.refresh_rounded,
                                                          color: _green)
                                                      : Wings(kind,
                                                          clock: clock))))))))
                  ]))
        else
          _button(round == 5 ? 'تماشای باغ من' : 'معمای بعدی', _next),
      ]);
  Widget _tile(int row, int i, double size, bool motion) {
    final target = i == puzzle.gap, empty = target && row == 2 && !solved;
    final lit = target && (guided || solved || empty);
    return AnimatedContainer(
        key: row == 1 && target ? const ValueKey('guide-tile') : null,
        duration: motion ? const Duration(milliseconds: 220) : Duration.zero,
        width: size,
        height: size,
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
            color: lit
                ? solved
                    ? const Color(0xffcbf7da)
                    : const Color(0xffffebb0)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                width: lit ? 2.5 : 1.4,
                color: lit
                    ? solved
                        ? _green
                        : const Color(0xffde8300)
                    : const Color(0xffdfdcc9))),
        child: empty
            ? const FittedBox(
                child: Icon(Icons.question_mark_rounded,
                    semanticLabel: 'جای خالی', color: Color(0xff955100)))
            : Wings(puzzle.unit[i], clock: solved && target ? clock : null));
  }

  Widget _button(String text, VoidCallback onPressed) => FilledButton(
      style: FilledButton.styleFrom(
          backgroundColor: const Color(0xffffcb45),
          minimumSize: const Size(220, 56),
          elevation: 4),
      onPressed: onPressed,
      child: Text(text, style: _title(20)));
  Widget _collection(bool motion) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (int i = 0; i < collected.length; i++)
          Flexible(
              child: TweenAnimationBuilder<double>(
                  key: ValueKey(i),
                  duration: motion
                      ? const Duration(milliseconds: 620)
                      : Duration.zero,
                  curve: Curves.easeOutBack,
                  tween: Tween(begin: 0, end: 1),
                  builder: (_, v, child) => Transform.translate(
                      offset: Offset(0, -(1 - v) * 115),
                      child: Transform.scale(scale: v, child: child)),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 64),
                      child: AspectRatio(
                          aspectRatio: 1,
                          child: Wings(collected[i], clock: clock)))))
      ]);

  Widget _result() => _card(Column(children: [
        PrizeBurst(
            stars: reward ? 1 : 0,
            child: _collection(!MediaQuery.disableAnimationsOf(context))),
        Text('پنج معما را حل کردی!',
            style: _title(25, _green), textAlign: TextAlign.center),
        if (reward)
          Text('یک ستاره برای باغ امروز گرفتی!',
              style: _title(17), textAlign: TextAlign.center),
        const SizedBox(height: 18),
        Text(
            independent == 0
                ? 'با کمک راهنما همهٔ معماها را حل کردی.'
                : 'در ${_fa(independent)} معما همان بار اول جواب را پیدا کردی.',
            style: _title(16),
            textAlign: TextAlign.center),
        const Divider(height: 32),
        Text('حالا با دست‌ها بازی کنیم', style: _title(19, _green)),
        Text('دو بار دست بزن، یک بار روی زانو بزن. حالا نوبت کدام حرکت است؟',
            style: _title(16), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        _button('بازگشت به جزیره', () => Navigator.pop(context))
      ]));
}
