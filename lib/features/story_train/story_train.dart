import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/game_data.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/play_limit.dart';
import '../../core/growth/parent_controls.dart';
import 'journeys.dart';
import 'railway.dart';

const _ink = Color(0xff183756);
const _sea = Color(0xff07695f);
const _paper = Color(0xfffff7df);
const _gold = Color(0xffffd260);
const _sky = Color(0xffa1e2fb);
String _fa(int n) => PersianDigits.toFa(n);
TextStyle _title(double size, [Color color = _ink]) =>
    AppFonts.kids(fontSize: size, color: color, height: 1.35);
TextStyle _body(double size, [Color color = _ink]) => AppFonts.vazirmatn(
    fontSize: size, color: color, fontWeight: FontWeight.w700, height: 1.65);
int get _stamps => journeys.where((j) => GameData.trainStep(j.id) == 6).length;

bool _canRide(BuildContext context) {
  if (!canStartPlay(context)) return false;
  const route = '/story-train';
  if (!ParentControls.isRouteBlocked(route)) return true;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(ParentControls.blockReason(route))));
  return false;
}

class TrainTicket extends StatelessWidget {
  final bool compact;
  const TrainTicket({super.key, required this.compact});

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(maxWidth: compact ? 232 : 265),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x55213c56), offset: Offset(0, 4), blurRadius: 6)
            ]),
        child: Material(
          color: _paper,
          shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.white, width: 2),
              borderRadius: BorderRadius.circular(26)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              if (!_canRide(context)) return;
              AudioService.select();
              Navigator.of(context).push(MaterialPageRoute<void>(
                  settings: const RouteSettings(name: '/story-train'),
                  builder: (_) => const TrainStation()));
            },
            child: SizedBox(
                height: compact ? 50 : 60,
                child: Row(children: [
                  SizedBox(
                      width: compact ? 69 : 84,
                      child: const Railway(compact: true)),
                  Expanded(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(children: [
                            Text('قطار قصه‌ها', style: _title(19)),
                            Text(
                                _stamps == 0
                                    ? '۸ قصهٔ تعاملی'
                                    : '${_fa(_stamps)} از ۸ مهر سفر',
                                style: _title(12, _sea)),
                          ]))),
                  const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: CircleAvatar(
                          radius: 15,
                          backgroundColor: _sea,
                          child: Icon(Icons.arrow_forward_rounded,
                              color: Colors.white, size: 20))),
                ])),
          ),
        ),
      );
}

class TrainStation extends StatefulWidget {
  const TrainStation({super.key});
  @override
  State<TrainStation> createState() => _TrainStationState();
}

class _TrainStationState extends State<TrainStation> {
  Future<void> _open(Journey trip) async {
    if (!_canRide(context)) return;
    AudioService.select();
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => TrainRide(trip: trip),
        settings: RouteSettings(name: '/story-train/${trip.id}')));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    return Scaffold(
        backgroundColor: _sky,
        body: SafeArea(
            bottom: false,
            child: CustomScrollView(slivers: [
              SliverToBoxAdapter(
                  child: Column(children: [
                _bar(context, 'قطار قصه‌ها', '${_fa(_stamps)} از ۸ مهر'),
                const SizedBox(height: 104, child: Railway()),
              ])),
              SliverToBoxAdapter(
                  child: ColoredBox(
                      color: _paper,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                        child: Text('کجا بریم؟', style: _title(23)),
                      ))),
              DecoratedSliver(
                  decoration: const BoxDecoration(color: _paper),
                  sliver: SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        14, 0, 14, 24 + MediaQuery.paddingOf(context).bottom),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: large || width < 310
                              ? 1
                              : width >= 710
                                  ? 3
                                  : 2,
                          mainAxisExtent: large
                              ? 265
                              : width >= 550
                                  ? 230
                                  : 192,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 12),
                      itemCount: journeys.length,
                      itemBuilder: (context, index) {
                        final trip = journeys[index];
                        final step = GameData.trainStep(trip.id);
                        final done = step == 6;
                        final tint = const [
                          _sea,
                          Color(0xffab4623),
                          Color(0xff5b438e),
                          Color(0xff1d568f)
                        ][index % 4];
                        final label = done
                            ? 'مهر گرفتی'
                            : step == 0
                                ? trip.skill
                                : 'ادامه از ایستگاه ${_fa(step ~/ 2 + 1)}';
                        return Material(
                            color: Colors.white,
                            elevation: 2,
                            shadowColor: const Color(0x44503d16),
                            clipBehavior: Clip.antiAlias,
                            borderRadius: BorderRadius.circular(22),
                            child: InkWell(
                                onTap: () => _open(trip),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                        child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                          Hero(
                                              tag: trip.id,
                                              child: Image.asset(trip.cover,
                                                  fit: BoxFit.cover,
                                                  cacheWidth: 720,
                                                  excludeFromSemantics: true)),
                                          Positioned(
                                              top: 8,
                                              right: 8,
                                              child: CircleAvatar(
                                                  radius: 15,
                                                  backgroundColor:
                                                      done ? _sea : tint,
                                                  child: done
                                                      ? const Icon(
                                                          Icons.check_rounded,
                                                          color: Colors.white)
                                                      : Text(_fa(index + 1),
                                                          style: _title(16,
                                                              Colors.white)))),
                                        ])),
                                    Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            10, 9, 10, 10),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(trip.title,
                                                      style: _title(18))),
                                              const SizedBox(height: 5),
                                              Row(children: [
                                                Expanded(
                                                    child: FittedBox(
                                                        alignment: Alignment
                                                            .centerRight,
                                                        fit: BoxFit.scaleDown,
                                                        child: Text(label,
                                                            style: _body(
                                                                13, tint)))),
                                                Icon(
                                                    done
                                                        ? Icons.replay_rounded
                                                        : Icons
                                                            .play_circle_fill_rounded,
                                                    size: 24,
                                                    color: tint),
                                              ]),
                                            ])),
                                  ],
                                )));
                      },
                    ),
                  )),
            ])));
  }
}

Widget _bar(BuildContext context, String title, String counter) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
    child: Row(children: [
      IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: _ink),
          tooltip: 'بازگشت',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
      const SizedBox(width: 8),
      Expanded(
          child: FittedBox(
              alignment: Alignment.centerRight,
              fit: BoxFit.scaleDown,
              child: Text(title, style: _title(23)))),
      const SizedBox(width: 6),
      DecoratedBox(
          decoration: BoxDecoration(
              color: _paper, borderRadius: BorderRadius.circular(40)),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(counter, style: _title(14)))),
    ]));

class TrainRide extends StatefulWidget {
  final Journey trip;
  const TrainRide({super.key, required this.trip});
  @override
  State<TrainRide> createState() => _TrainRideState();
}

class _TrainRideState extends State<TrainRide> with WidgetsBindingObserver {
  Journey get trip => widget.trip;
  late final int initial = GameData.trainStep(trip.id);
  late int station = initial == 6 ? 0 : initial ~/ 2;
  final int _flip = math.Random().nextInt(2);
  late bool retry = initial.isOdd;
  bool solved = false, finished = false, speaking = false;
  bool get replay => initial == 6;
  Stop get stop => trip.stops[station];
  final scroll = ScrollController();
  int _speech = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _stopVoice() {
    _speech++;
    if (speaking) AudioService.stopSpeaking();
    speaking = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _stopVoice();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopVoice();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_canRide(context)) return;
    _stopVoice();
    final request = _speech;
    final enabled = AudioService.canPlayAudio;
    final ready = enabled && await AudioService.canSpeakPersian();
    if (!mounted || request != _speech) return;
    if (!ready) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(enabled
                ? 'صدای فارسی روی این دستگاه آماده نیست. با هم بخوانید.'
                : 'صدا در تنظیمات خاموش است.')));
      return;
    }
    speaking = true;
    final text = retry
        ? stop.hint
        : '${stop.scene} ${stop.question} ${options.join(' یا ')}؟';
    await AudioService.speak(text);
  }

  List<String> get options => (station + _flip).isEven
      ? [stop.answer, stop.other]
      : [stop.other, stop.answer];

  void _answer(String choice) {
    if (solved || !_canRide(context)) return;
    _stopVoice();
    final correct = choice == stop.answer;
    if (!replay) GameData.answerTrain(trip.id, station, correct);
    if (correct) {
      HapticFeedback.lightImpact();
      AudioService.playCorrect();
      if (replay && station == 2) GameData.markTodayStation('story');
    } else {
      AudioService.select();
    }
    setState(() {
      solved = correct;
      retry = !correct;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      }
    });
  }

  void _next() {
    if (!solved) return;
    if (station < 2 && !_canRide(context)) return;
    _stopVoice();
    setState(() {
      if (station == 2) {
        finished = true;
        AudioService.win();
      } else {
        station++;
        retry = false;
        solved = false;
      }
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    return Scaffold(
        backgroundColor: _paper,
        body: SafeArea(
            child: Column(children: [
          _bar(context, trip.title,
              finished ? 'پایان سفر' : 'ایستگاه ${_fa(station + 1)} از ۳'),
          Expanded(
              child: SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Hero(
                                tag: trip.id,
                                child: Image.asset(trip.cover,
                                    fit: BoxFit.cover,
                                    cacheWidth: 900,
                                    height: (MediaQuery.sizeOf(context).height *
                                            .24)
                                        .clamp(125, 245),
                                    excludeFromSemantics: true))),
                        const SizedBox(height: 12),
                        if (!finished) ...[
                          Row(children: [
                            for (int i = 0; i < 3; i++)
                              Expanded(
                                  child: AnimatedContainer(
                                      duration: motion
                                          ? const Duration(milliseconds: 260)
                                          : Duration.zero,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      height: 9,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: i < station ||
                                                  i == station && solved
                                              ? _sea
                                              : i == station
                                                  ? _gold
                                                  : const Color(0xffe6d7b8)))),
                            IconButton(
                                onPressed: _listen,
                                tooltip: 'بلند بخوان',
                                color: _sea,
                                icon: const Icon(Icons.volume_up_rounded,
                                    size: 30)),
                          ]),
                          TweenAnimationBuilder<double>(
                              key: ValueKey(station),
                              duration: motion
                                  ? const Duration(milliseconds: 320)
                                  : Duration.zero,
                              tween: Tween(begin: 0, end: 1),
                              curve: Curves.easeOutCubic,
                              builder: (_, v, child) => Transform.translate(
                                  offset: Offset(18 * (1 - v), 0),
                                  child: Opacity(opacity: v, child: child)),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(stop.scene, style: _body(18)),
                                    const SizedBox(height: 12),
                                    Text(stop.question,
                                        style: _title(21, _sea)),
                                  ])),
                          const SizedBox(height: 12),
                          for (final choice in options)
                            Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _choice(choice)),
                          if (retry)
                            Semantics(
                                liveRegion: true,
                                child: Text('سرنخ فندقی • ${stop.hint}',
                                    style: _body(16))),
                          if (solved)
                            _button(station == 2 ? 'پایان سفر' : 'ایستگاه بعدی',
                                _next),
                        ] else ...[
                          TweenAnimationBuilder<double>(
                              duration: motion
                                  ? const Duration(milliseconds: 560)
                                  : Duration.zero,
                              tween: Tween(begin: .55, end: 1),
                              curve: Curves.easeOutBack,
                              builder: (_, v, child) =>
                                  Transform.scale(scale: v, child: child),
                              child: Image.asset(
                                  'assets/mascot/fandoghi_celebrate_v2.webp',
                                  height: 114,
                                  cacheWidth: 320)),
                          Text(
                              replay
                                  ? 'باز هم به مقصد رسیدیم!'
                                  : 'یک مهر و یک ستاره گرفتی!',
                              textAlign: TextAlign.center,
                              style: _title(23, _sea)),
                          const SizedBox(height: 12),
                          Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22)),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('حالا با خانواده', style: _title(20)),
                                    Text(trip.family, style: _body(17)),
                                  ])),
                          const SizedBox(height: 18),
                          _button('بازگشت به ایستگاه',
                              () => Navigator.pop(context)),
                        ]
                      ])),
            ),
          )),
        ])));
  }

  Widget _choice(String choice) {
    final good = solved && choice == stop.answer;
    final missed = retry && choice == stop.other;
    return Material(
        color: good
            ? _sea
            : missed
                ? const Color(0xfff0e2c7)
                : Colors.white,
        borderRadius: BorderRadius.circular(19),
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        child: InkWell(
            onTap: solved || missed ? null : () => _answer(choice),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(children: [
                  Icon(
                      good
                          ? Icons.check_circle_rounded
                          : missed
                              ? Icons.lightbulb_rounded
                              : Icons.circle_outlined,
                      color: good ? Colors.white : _sea),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(choice,
                          style: _body(17, good ? Colors.white : _ink))),
                ]))));
  }

  Widget _button(String label, VoidCallback onTap) => FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
          backgroundColor: _gold, minimumSize: const Size(0, 58)),
      child: Text(label, style: _title(19)));
}
