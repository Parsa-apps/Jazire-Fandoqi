import 'package:flutter/material.dart';
import '../../app/app_fonts.dart';
import '../../core/audio_service.dart';
import '../../core/furniture.dart';
import '../../core/game_data.dart';
import '../../core/growth/parent_controls.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/play_limit.dart';
import 'scene.dart';

const _teal = Color(0xff076c63),
    _gold = Color(0xffffd253),
    _paper = Color(0xfffff6dc);
String _fa(int n) => PersianDigits.toFa(n);
TextStyle _font(double size, [Color color = ink]) =>
    AppFonts.kids(fontSize: size, color: color, height: 1.4);

class CottageBadge extends StatelessWidget {
  const CottageBadge({super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Material(
              elevation: 4,
              color: _gold,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white, width: 2)),
              child: InkWell(
                  onTap: () {
                    if (!canStartPlay(context)) return;
                    AudioService.select();
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        settings: const RouteSettings(name: '/cottage'),
                        builder: (_) => const Cottage()));
                  },
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.cottage_rounded, color: ink, size: 24),
                        Text('خانهٔ من', style: _font(13))
                      ]))))));
}

class Cottage extends StatefulWidget {
  const Cottage({super.key});
  @override
  State<Cottage> createState() => _CottageState();
}

class _CottageState extends State<Cottage> with SingleTickerProviderStateMixin {
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 6));
  Zone zone = Zone.wall;
  Furnishing? preview;
  bool night = false;
  final scroll = ScrollController();
  List<_Target> hunt = [];
  int found = 0, gain = 0;
  bool hint = false;
  void _startHunt() {
    if (!canStartPlay(context)) return;
    setState(() {
      preview = null;
      hint = false;
      found = 0;
      gain = 0;
      hunt = _Target.values.toList()..shuffle();
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void _find(_Target? tapped) {
    if (found >= hunt.length || !canStartPlay(context)) return;
    if (tapped != hunt[found]) {
      AudioService.select();
      setState(() => hint = true);
      return;
    }
    found++;
    if (found == hunt.length) {
      gain = GameData.completeRoomHunt();
      AudioService.playWin();
    } else {
      AudioService.playCorrect();
    }
    setState(() => hint = false);
  }

  Widget _clue() {
    final done = found == hunt.length;
    return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < hunt.length; i++)
                  Icon(
                      i < found
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: i < found ? const Color(0xffe99409) : _teal,
                      size: 32)
              ]),
              const SizedBox(height: 8),
              if (!done) ...[
                Icon(hunt[found].icon, color: _teal, size: 46),
                Semantics(
                    liveRegion: true,
                    child: Text(hunt[found].clue,
                        style: _font(20), textAlign: TextAlign.center)),
                Text(hint ? 'جای طلایی را لمس کن.' : 'جواب را در اتاق لمس کن.',
                    style: _font(16, _teal)),
                if (!hint)
                  TextButton(
                      onPressed: () => setState(() => hint = true),
                      child: Text('راهنما', style: _font(16, _teal))),
              ] else ...[
                Text('همه را پیدا کردی!', style: _font(22)),
                Text(
                    gain > 0
                        ? '${_fa(gain)} سکه گرفتی!'
                        : 'جست‌وجوی امروز کامل شد.',
                    style: _font(18, _teal)),
              ],
              const SizedBox(height: 8),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: _teal, minimumSize: const Size(180, 48)),
                  onPressed: () => setState(() => hunt = []),
                  child:
                      Text('برگشت به چیدمان', style: _font(16, Colors.white)))
            ])));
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

  @override
  void dispose() {
    scroll.dispose();
    clock.dispose();
    super.dispose();
  }

  void _tab(Zone z) {
    AudioService.select();
    setState(() {
      zone = z;
      preview = null;
    });
  }

  void _pick(Furnishing item) {
    AudioService.select();
    setState(() => preview = item == GameData.placed(zone) ? null : item);
  }

  void _apply(Furnishing item) {
    if (item != preview || !canStartPlay(context)) return;
    final purchase = !GameData.ownsFurniture(item);
    if (GameData.furnish(item, confirmSpend: purchase)) {
      if (purchase) {
        AudioService.playCoin();
      } else {
        AudioService.playCorrect();
      }
      setState(() => preview = null);
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
          backgroundColor: night ? const Color(0xff182f4b) : _paper,
          body: SafeArea(
              child: ValueListenableBuilder<int>(
                  valueListenable: GameData.changes,
                  builder: (_, __, ___) {
                    final current = preview ?? GameData.placed(zone);
                    final owned = GameData.ownsFurniture(current);
                    final canShop = ParentControls.shopVisible;
                    final options = zone.options
                        .where((f) => canShop || GameData.ownsFurniture(f));
                    final room = {
                      for (final z in Zone.values)
                        z: z == zone ? current : GameData.placed(z)
                    };
                    return Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 510),
                            child: SingleChildScrollView(
                                controller: scroll,
                                padding:
                                    const EdgeInsets.fromLTRB(12, 6, 12, 24),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(children: [
                                        IconButton.filled(
                                            tooltip: 'بازگشت',
                                            onPressed: () =>
                                                Navigator.maybePop(context),
                                            style: IconButton.styleFrom(
                                                backgroundColor: ink),
                                            icon: const Icon(
                                                Icons.arrow_forward_rounded,
                                                color: Colors.white,
                                                textDirection:
                                                    TextDirection.ltr)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: FittedBox(
                                                alignment:
                                                    Alignment.centerRight,
                                                fit: BoxFit.scaleDown,
                                                child: Text('خانهٔ فندقی',
                                                    style: _font(23,
                                                        night ? cream : ink)))),
                                        IconButton(
                                            tooltip: night ? 'روز' : 'شب',
                                            onPressed: () =>
                                                setState(() => night = !night),
                                            icon: Icon(
                                                night
                                                    ? Icons.wb_sunny_rounded
                                                    : Icons.dark_mode_rounded,
                                                color: night ? _gold : ink)),
                                        Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 5),
                                            decoration: BoxDecoration(
                                                color: ink,
                                                borderRadius:
                                                    BorderRadius.circular(22)),
                                            child: Row(children: [
                                              const Icon(
                                                  Icons.monetization_on_rounded,
                                                  color: _gold,
                                                  size: 21),
                                              const SizedBox(width: 4),
                                              Text(_fa(GameData.coins),
                                                  semanticsLabel:
                                                      '${_fa(GameData.coins)} سکه',
                                                  style:
                                                      _font(16, Colors.white))
                                            ]))
                                      ]),
                                      const SizedBox(height: 8),
                                      _stage(room),
                                      const SizedBox(height: 12),
                                      if (hunt.isNotEmpty)
                                        _clue()
                                      else ...[
                                        FilledButton.icon(
                                            key: const ValueKey('hunt'),
                                            style: FilledButton.styleFrom(
                                                backgroundColor: _teal,
                                                minimumSize: const Size(0, 52)),
                                            onPressed: _startHunt,
                                            icon: const Icon(
                                                Icons.search_rounded,
                                                color: Colors.white),
                                            label: Text(
                                                GameData.isTodayStationDone(
                                                        'roomHunt')
                                                    ? 'کارآگاه خانه • بازی دوباره'
                                                    : 'کارآگاه خانه • جایزهٔ ۶ سکه‌ای',
                                                style: _font(16, Colors.white),
                                                textAlign: TextAlign.center)),
                                        const SizedBox(height: 10),
                                        Material(
                                            color: night
                                                ? const Color(0xffeef3ff)
                                                : Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(26),
                                            elevation: 2,
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                        10, 12, 10, 14),
                                                child: Column(children: [
                                                  Row(children: [
                                                    for (final z in Zone.values)
                                                      Expanded(
                                                          child: Material(
                                                              color: zone == z
                                                                  ? _teal
                                                                  : Colors
                                                                      .transparent,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          16),
                                                              child: InkWell(
                                                                  key: ValueKey(
                                                                      z),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              16),
                                                                  onTap: () =>
                                                                      _tab(z),
                                                                  child: Padding(
                                                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                                                      child: Column(children: [
                                                                        Icon(
                                                                            [
                                                                              Icons.wallpaper_rounded,
                                                                              Icons.grid_view_rounded,
                                                                              Icons.chair_rounded,
                                                                              Icons.toys_rounded
                                                                            ][z
                                                                                .index],
                                                                            color: zone == z
                                                                                ? Colors.white
                                                                                : ink),
                                                                        Text(
                                                                            z.title,
                                                                            style: _font(15, zone == z ? Colors.white : ink))
                                                                      ])))))
                                                  ]),
                                                  const SizedBox(height: 12),
                                                  Row(children: [
                                                    for (final f in options)
                                                      Expanded(
                                                          child: _tile(
                                                              f, current == f))
                                                  ]),
                                                  const SizedBox(height: 12),
                                                  if (preview == null) ...[
                                                    Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          const Icon(
                                                              Icons
                                                                  .check_circle_rounded,
                                                              color: _teal,
                                                              size: 20),
                                                          const SizedBox(
                                                              width: 6),
                                                          Flexible(
                                                              child: Text(
                                                                  '${current.title} در اتاق توست',
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style: _font(
                                                                      16,
                                                                      _teal)))
                                                        ]),
                                                    Text(
                                                        'برای امتحان کردن، روی یک گزینه بزن.',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: _font(14))
                                                  ] else ...[
                                                    Text(
                                                        owned
                                                            ? 'پیش‌نمایش ${current.title}'
                                                            : GameData.coins >=
                                                                    current
                                                                        .price
                                                                ? 'بعد از خرید ${_fa(GameData.coins - current.price)} سکه می‌ماند.'
                                                                : '${_fa(current.price - GameData.coins)} سکهٔ دیگر لازم داری.',
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: _font(16)),
                                                    const SizedBox(height: 8),
                                                    Row(children: [
                                                      Expanded(
                                                          child: FilledButton(
                                                              style: FilledButton.styleFrom(
                                                                  backgroundColor:
                                                                      _gold,
                                                                  minimumSize:
                                                                      const Size(
                                                                          0, 50),
                                                                  padding: const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          6)),
                                                              onPressed: owned || canShop && GameData.coins >= current.price
                                                                  ? () => _apply(
                                                                      current)
                                                                  : null,
                                                              child: Text(
                                                                  owned
                                                                      ? 'انتخاب کن'
                                                                      : 'خرید با ${_fa(current.price)} سکه',
                                                                  textAlign: TextAlign
                                                                      .center,
                                                                  style: _font(16)))),
                                                      TextButton(
                                                          onPressed: () =>
                                                              setState(() =>
                                                                  preview =
                                                                      null),
                                                          child: Text('لغو',
                                                              style: _font(
                                                                  16, _teal)))
                                                    ]),
                                                  ]
                                                ]))),
                                        const SizedBox(height: 12),
                                      ]
                                    ]))));
                  }))));
  Widget _stage(Map<Zone, Furnishing> room) => ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: AspectRatio(
          aspectRatio: 1.25,
          child: LayoutBuilder(builder: (_, box) {
            final s = box.maxWidth / 400;
            Widget hit(Zone z, double x, double y, double w, double h) =>
                Positioned(
                    left: x * s,
                    top: y * s,
                    width: w * s,
                    height: h * s,
                    child: Semantics(
                        button: true,
                        label: 'تغییر ${z.title}',
                        child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _tab(z))));
            return Stack(children: [
              Positioned.fill(
                  child: RepaintBoundary(
                      child: CustomPaint(
                          painter: CottagePainter(room, clock, night)))),
              Positioned(
                  left: 163 * s,
                  top: 123 * s,
                  width: 123 * s,
                  height: 143 * s,
                  child: Image.asset('assets/theme_v2/squirrel_hero.webp',
                      cacheWidth: 320,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter)),
              if (hunt.isEmpty) ...[
                hit(Zone.wall, 0, 0, 400, 144),
                hit(Zone.sofa, 20, 146, 180, 90),
                hit(Zone.rug, 44, 237, 222, 80),
                hit(Zone.toy, 266, 196, 98, 94),
              ] else if (found < hunt.length) ...[
                Positioned.fill(
                    child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: () => _find(null))),
                for (final target in hunt)
                  Positioned(
                      left: target.rect.left * s,
                      top: target.rect.top * s,
                      width: target.rect.width * s,
                      height: target.rect.height * s,
                      child: Semantics(
                          button: true,
                          label: target.title,
                          child: GestureDetector(
                              key: ValueKey('find-${target.name}'),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _find(target),
                              child: DecoratedBox(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      border: hint && target == hunt[found]
                                          ? Border.all(color: _gold, width: 5)
                                          : null))))),
              ],
              if (preview != null)
                Positioned(
                    top: 8,
                    right: 8,
                    child: IgnorePointer(
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                color: ink,
                                borderRadius: BorderRadius.circular(14)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4, horizontal: 10),
                                child: Text('پیش‌نمایش',
                                    style: _font(13, Colors.white))))))
            ]);
          })));
  Widget _tile(Furnishing item, bool selected) {
    final owned = GameData.ownsFurniture(item);
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
            color: selected ? const Color(0xffd5f7ea) : const Color(0xfffff7e6),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                    color: selected ? _teal : const Color(0xffecdfc7),
                    width: selected ? 2 : 1)),
            child: InkWell(
                key: ValueKey(item),
                onTap: () => _pick(item),
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                    child: Column(children: [
                      if (item.zone == Zone.toy)
                        CustomPaint(
                            size: const Size(44, 42), painter: _Toy(item))
                      else
                        Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                                color: Color(item.tint),
                                shape: BoxShape.circle),
                            child: GameData.placed(zone) == item
                                ? const Icon(Icons.check_rounded,
                                    color: Colors.white)
                                : null),
                      const SizedBox(height: 4),
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(item.title, style: _font(14))),
                      FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                              owned
                                  ? item.price == 0
                                      ? 'رایگان'
                                      : 'مال من'
                                  : '${_fa(item.price)} سکه',
                              style: _font(12, _teal)))
                    ])))));
  }
}

class _Toy extends CustomPainter {
  final Furnishing item;
  _Toy(this.item);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(.59);
    drawToy(canvas, item, 0);
  }

  @override
  bool shouldRepaint(_Toy oldDelegate) => item != oldDelegate.item;
}

enum _Target {
  window('پنجره', 'از کجا آسمان را می‌بینی؟', Icons.window_rounded,
      Rect.fromLTWH(52, 36, 149, 109)),
  books('کتاب‌ها', 'کتاب‌های روی قفسه کجا هستند؟', Icons.menu_book_rounded,
      Rect.fromLTWH(292, 54, 76, 71)),
  flower('گلدان', 'کدام گیاه به آب نیاز دارد؟', Icons.local_florist_rounded,
      Rect.fromLTWH(278, 129, 95, 88)),
  pillow('کوسن', 'کوسن روی مبل را پیدا کن.', Icons.chair_rounded,
      Rect.fromLTWH(40, 147, 94, 78)),
  toy('اسباب‌بازی', 'اسباب‌بازی روی زمین کجاست؟', Icons.toys_rounded,
      Rect.fromLTWH(264, 218, 101, 77));

  const _Target(this.title, this.clue, this.icon, this.rect);
  final String title, clue;
  final IconData icon;
  final Rect rect;
}
