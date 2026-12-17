import '../../shared/widgets/prize_burst.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/game_data.dart';
import '../../core/growth/growth_store.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/play_limit.dart';
import 'art.dart';
import 'cargo.dart';

const _ink = Color(0xff143954),
    _sea = Color(0xff056861),
    _gold = Color(0xffffd253),
    _paper = Color(0xfffff7df);
TextStyle _font(double n, [Color color = _ink]) =>
    AppFonts.kids(fontSize: n, color: color, height: 1.42);
String _fa(int n) => PersianDigits.toFa(n);

class HarborBadge extends StatelessWidget {
  const HarborBadge({super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(
              color: _ink,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: _gold, width: 2)),
              clipBehavior: Clip.antiAlias,
              elevation: 4,
              child: InkWell(
                  onTap: () {
                    if (!canStartPlay(context)) return;
                    AudioService.select();
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        settings: const RouteSettings(name: '/harbor'),
                        builder: (_) => const Harbor()));
                  },
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.sailing_rounded,
                            color: _gold, size: 24),
                        Text('بندر صداها', style: _font(13, Colors.white))
                      ]))))));
}

class Harbor extends StatefulWidget {
  const Harbor({super.key, this.makePlayer});
  final AudioPlayer Function()? makePlayer;
  @override
  State<Harbor> createState() => _HarborState();
}

class _HarborState extends State<Harbor>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 6));
  final scroll = ScrollController();
  final random = Random();
  AudioPlayer? voice;
  int request = 0;
  Voyage? voyage;
  late ManifestDeck deck;
  List<Cargo> order = [], choices = [];
  int round = 0, index = 0, sounded = -1, firstPass = 0;
  bool playing = false,
      hint = false,
      missed = false,
      reward = false,
      visual = false;
  bool get solved => order.isNotEmpty && index == order.length;
  bool get finished => round == 5;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context)) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  void _stop() {
    request++;
    playing = false;
    sounded = -1;
    unawaited(voice?.stop());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && playing) {
      setState(() {
        _stop();
        hint = true;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    request++;
    unawaited(voice?.dispose());
    clock.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _deal() {
    final puzzle = deck.deal(round,
        support: GameData.practiceFor('sequence').needsSupport);
    choices = puzzle.choices;
    order = puzzle.order;
    index = 0;
    missed = false;
    hint = false;
  }

  void _start(Voyage trip) {
    if (!canStartPlay(context)) return;
    setState(() {
      voyage = trip;
      round = 0;
      firstPass = 0;
      reward = false;
      visual = !AudioService.canPlayAudio;
      deck = ManifestDeck(trip, random, shapesOnly: GrowthStore.colorBlindMode);
      _deal();
    });
    _top();
    _listen();
  }

  void _top() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> _listen() async {
    if (playing || solved || finished || !canStartPlay(context)) return;
    if (visual || !AudioService.canPlayAudio) {
      setState(() {
        visual = true;
        hint = true;
      });
      return;
    }
    final token = ++request;
    setState(() => playing = true);
    AudioService.beginForegroundAudio();
    try {
      final player = voice ??= widget.makePlayer?.call() ?? AudioPlayer();
      await player.setVolume(AudioService.voiceVolume);
      for (var i = index; i < order.length; i++) {
        if (!mounted || token != request) return;
        await player.stop();
        if (!mounted || token != request) return;
        setState(() => sounded = i);
        await player
            .setAsset(order[i].voice)
            .timeout(const Duration(seconds: 4));
        if (!mounted || token != request) return;
        if (!AudioService.canPlayAudio) {
          setState(() => hint = true);
          return;
        }
        await player.play().timeout(const Duration(seconds: 6));
      }
    } catch (_) {
      if (mounted && token == request) {
        setState(() {
          _stop();
          visual = true;
          hint = true;
        });
      }
    } finally {
      AudioService.endForegroundAudio();
      if (mounted && token == request) {
        setState(() {
          playing = false;
          sounded = -1;
        });
      }
    }
  }

  void _choose(Cargo c) {
    if (playing || solved || finished || !canStartPlay(context)) return;
    if (c != order[index]) {
      if (!missed) {
        GameData.recordAnswer(
            correct: false, skill: 'sequence', firstSubmission: true);
      }
      AudioService.select();
      setState(() {
        missed = true;
        hint = true;
      });
      return;
    }
    index++;
    if (solved) {
      if (!missed) firstPass++;
      GameData.recordAnswer(
          correct: true, skill: 'sequence', firstSubmission: !missed);
      if (round == 4) {
        reward = GameData.grantStationStars(voyage!.stamp, 1) > 0;
        AudioService.playWin();
      } else {
        AudioService.playCorrect();
      }
    } else {
      AudioService.select();
    }
    setState(() {});
  }

  void _next() {
    if (!solved || finished) return;
    if (round < 4 && !canStartPlay(context)) return;
    setState(() {
      round++;
      if (!finished) _deal();
    });
    _top();
    if (!finished) _listen();
  }

  void _back() {
    if (voyage == null) {
      Navigator.pop(context);
      return;
    }
    _stop();
    setState(() {
      voyage = null;
      round = 0;
      order = [];
      choices = [];
    });
    _top();
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: voyage == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
              backgroundColor: _paper,
              body: SafeArea(
                  child: Column(children: [
                Container(
                    color: const Color(0xffa4e8ff),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(children: [
                      IconButton.filled(
                          tooltip: 'بازگشت',
                          onPressed: _back,
                          style: IconButton.styleFrom(backgroundColor: _ink),
                          icon: const Icon(Icons.arrow_forward_rounded,
                              color: Colors.white,
                              textDirection: TextDirection.ltr)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(voyage?.title ?? 'بندر صداها',
                                  style: _font(23)))),
                      if (voyage != null)
                        Text('${_fa(min(round + (solved ? 1 : 0), 5))} از ۵',
                            style: _font(16))
                    ])),
                Expanded(
                    child: SingleChildScrollView(
                        controller: scroll,
                        child: Column(children: [
                          Container(
                              width: double.infinity,
                              height: MediaQuery.sizeOf(context).height < 650
                                  ? 142
                                  : 186,
                              decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                    Color(0xffa4e8ff),
                                    Color(0xfffff3c7)
                                  ])),
                              child: RepaintBoundary(
                                  child: CustomPaint(
                                      painter: Seascape(clock,
                                          min(5, round + (solved ? 1 : 0)))))),
                          Center(
                              child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 480),
                                  child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 16, 16, 32),
                                      child: voyage == null
                                          ? _menu()
                                          : finished
                                              ? _result()
                                              : _puzzle())))
                        ])))
              ])))));
  Widget _menu() => Column(children: [
        Row(children: [
          Image.asset('assets/mascot/fandoghi_wave_v2.webp',
              width: 84, cacheWidth: 190),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('همسفر من می‌شی؟', style: _font(21)),
                Text(
                    AudioService.canPlayAudio
                        ? 'گوش کن و به همان ترتیب روی تصویرها بزن.'
                        : 'صدا خاموش است. تصویرها را از راست به چپ بچین.',
                    style: _font(15, _sea))
              ]))
        ]),
        const SizedBox(height: 12),
        for (final trip in Voyage.values)
          if (!GrowthStore.colorBlindMode || trip == Voyage.shapes)
            Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                    color: Colors.white,
                    elevation: 2,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                        key: ValueKey(trip),
                        onTap: () => _start(trip),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 16),
                            child: Row(children: [
                              CircleAvatar(
                                  radius: 25,
                                  backgroundColor: [
                                    const Color(0xffe6e1ff),
                                    const Color(0xffffe3e3),
                                    const Color(0xffc7f5e7)
                                  ][trip.index],
                                  child: Icon(
                                      [
                                        Icons.category_rounded,
                                        Icons.palette_rounded,
                                        Icons.diamond_rounded
                                      ][trip.index],
                                      color: _ink,
                                      size: 30)),
                              const SizedBox(width: 12),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(trip.title, style: _font(19)),
                                    Text(
                                        [
                                          'دایره، ستاره و دوستانشان',
                                          'از قرمز تا طلایی',
                                          'شکل و رنگ با هم'
                                        ][trip.index],
                                        style: _font(14, _sea))
                                  ])),
                              if (GameData.isTodayStationDone(trip.stamp))
                                const Icon(Icons.star_rounded,
                                    color: Color(0xffec9712)),
                              const Icon(Icons.play_circle_fill_rounded,
                                  size: 35, color: _sea)
                            ]))))),
        if (GrowthStore.colorBlindMode)
          Text('در حالت تشخیص بهتر رنگ‌ها، با شکل‌ها بازی می‌کنیم.',
              style: _font(15)),
      ]);
  Widget _puzzle() {
    final motion = !MediaQuery.disableAnimationsOf(context);
    return Column(children: [
      Semantics(
          liveRegion: true,
          child: Text(
              solved
                  ? 'آفرین! بار قایق آماده شد'
                  : playing
                      ? 'خوب گوش کن…'
                      : missed
                          ? 'از خانهٔ زرد کمک بگیر'
                          : visual
                              ? 'مثل تصویرها بچین'
                              : 'به ترتیب انتخاب کن',
              style: _font(21),
              textAlign: TextAlign.center)),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < order.length; i++)
          Flexible(
              child: AnimatedContainer(
                  duration: motion
                      ? const Duration(milliseconds: 220)
                      : Duration.zero,
                  width: 72,
                  height: 70,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                      color: i < index
                          ? const Color(0xffcef7dc)
                          : i == index
                              ? const Color(0xffffe197)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                          width: 2,
                          color: i < index
                              ? _sea
                              : i == index
                                  ? _gold
                                  : const Color(0xffd0c3ab))),
                  child: Center(
                      child: i < index || hint
                          ? CargoIcon(order[i], size: 44)
                          : Icon(
                              i == sounded
                                  ? Icons.volume_up_rounded
                                  : Icons.question_mark_rounded,
                              color: _ink))))
      ]),
      const SizedBox(height: 10),
      if (solved)
        _button(round == 4 ? 'رسیدیم!' : 'حرکت قایق', _next)
      else
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          if (!visual)
            IconButton.filled(
                tooltip: 'دوباره گوش کن',
                onPressed: playing ? null : _listen,
                style: IconButton.styleFrom(backgroundColor: _sea),
                icon: const Icon(Icons.volume_up_rounded, color: Colors.white)),
          if (!hint)
            TextButton.icon(
                onPressed: () => setState(() => hint = true),
                icon: const Icon(Icons.visibility_rounded),
                label: Text('راهنما', style: _font(15))),
          if (hint)
            Flexible(child: Text(order[index].label, style: _font(19, _sea)))
        ]),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (_, box) {
        final width = min(156.0, (box.maxWidth - 14) / 2);
        final height = MediaQuery.sizeOf(context).height < 650 ? 78.0 : 106.0;
        return Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final c in choices)
                SizedBox(
                    width: width,
                    height: height,
                    child: Material(
                        color: Colors.white,
                        elevation: 2,
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                            key: ValueKey(c.id),
                            onTap: playing ||
                                    solved ||
                                    order.take(index).contains(c)
                                ? null
                                : () => _choose(c),
                            child: Center(
                                child: order.take(index).contains(c)
                                    ? const Icon(Icons.check_circle_rounded,
                                        size: 42, color: _sea)
                                    : CargoIcon(c, size: height * .78)))))
            ]);
      })
    ]);
  }

  Widget _button(String label, VoidCallback action) => FilledButton(
      style: FilledButton.styleFrom(
          backgroundColor: _gold, minimumSize: const Size(215, 52)),
      onPressed: action,
      child: Text(label, style: _font(19)));
  Widget _result() => Column(children: [
        PrizeBurst(
            stars: reward ? 1 : 0,
            child: Image.asset('assets/mascot/fandoghi_celebrate_v2.webp',
                height: 144, cacheWidth: 320)),
        Text('به بندر رسیدیم!', style: _font(25, _sea)),
        if (reward)
          Text('یک ستاره برای سفر امروز گرفتی!',
              style: _font(17), textAlign: TextAlign.center),
        Text('پنج بار قایق را پر کردی. ${_fa(firstPass)} بار با اولین تلاش!',
            textAlign: TextAlign.center, style: _font(16)),
        const SizedBox(height: 18),
        _button('انتخاب سفر بعدی', _back)
      ]);
}
