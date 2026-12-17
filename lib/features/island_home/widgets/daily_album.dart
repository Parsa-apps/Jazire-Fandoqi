import 'package:flutter/material.dart';
import '../../../app/app_fonts.dart';
import '../../../core/audio_service.dart';
import '../../../core/game_data.dart';
import '../../../core/growth/persian_digits.dart';
import '../../../core/learning/today_path.dart';
import '../../../core/play_limit.dart';
import '../../../shared/widgets/today_complete_sheet.dart';

const _ink = Color(0xff143850),
    _sea = Color(0xff056653),
    _sun = Color(0xffffce50);
String _fa(int n) => PersianDigits.toFa(n);
TextStyle _text(double n, [Color c = _ink]) =>
    AppFonts.kids(fontSize: n, color: c, height: 1.45);
const _portraits = {
  'wink': 'fandoghi_wave_v2.webp',
  'think': 'owl_professor_clean.png',
  'wow': 'squirrel_science_clean.png',
  'cheer': 'dino_math_clean.png',
  'proud': 'bunny_artist_clean.png',
  'shy': 'penguin_letters_clean.png',
  'party': 'fandoghi_celebrate_v2.webp',
};
String albumPortrait(String id) => 'assets/mascot/${_portraits[id]!}';
const _questions = {
  'wink': 'اگر بخواهی بدون حرف زدن به دوستت سلام کنی، چه کار می‌کنی؟',
  'think': 'وقتی یک معما سخت می‌شود، از چه کسی کمک می‌گیری؟',
  'wow': 'امروز چه چیزی تو را شگفت‌زده کرد؟',
  'cheer': 'دوستت تا سه شمرد. چطور تشویقش می‌کنی؟',
  'proud': 'اگر کنار خرگوش نقاش باشی، دوست داری چه چیزی بکشی؟',
  'shy': 'وقتی خجالت می‌کشی، چه چیزی به تو کمک می‌کند؟',
  'party': 'دوست داری شادی‌ات را با چه کسی قسمت کنی؟',
};

Future<void> openDailyAlbum(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/daily-album'),
        builder: (_) => const DailyAlbum()));

class DailyBadge extends StatelessWidget {
  const DailyBadge({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: GameData.changes,
      builder: (_, __, ___) {
        final n = TodayPath.countDone();
        final ready =
            n == 4 && !GameData.isTodayStationDone(TodayPath.rewardKey);
        return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Material(
                    color: _ink,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: _sun, width: 2)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                        onTap: () => openDailyAlbum(context),
                        child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 5),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                  ready
                                      ? Icons.card_giftcard_rounded
                                      : Icons.collections_bookmark_rounded,
                                  size: 23,
                                  color: _sun),
                              const SizedBox(width: 5),
                              Column(children: [
                                Text(ready ? 'جایزه‌ام' : 'امروز',
                                    style: _text(14, Colors.white)),
                                Text('${_fa(n)} از ۴', style: _text(12, _sun))
                              ])
                            ]))))));
      });
}

class DailyAlbum extends StatelessWidget {
  const DailyAlbum({super.key});
  static const _missions = {
    'literacy': (
      Icons.menu_book_rounded,
      Color(0xff7357b5),
      'یک نشانه را بنویس',
      '/alphabet'
    ),
    'math': (
      Icons.calculate_rounded,
      Color(0xff166eb8),
      'یک دور بازی با عددها',
      '/math/add'
    ),
    'drawing': (
      Icons.palette_rounded,
      Color(0xffbd4371),
      'یک نقاشی بکش و ذخیره کن',
      '/game/نقاشی'
    ),
    'story': (
      Icons.auto_stories_rounded,
      Color(0xffa05a0f),
      'یک قصه را تا آخر بخوان',
      '/stories/read'
    ),
    'garden': (
      Icons.local_florist_rounded,
      _sea,
      'پنج معمای باغ را حل کن',
      '/garden'
    ),
  };
  Future<void> _launch(BuildContext context, String id) async {
    if (!canStartPlay(context) || !TodayPath.stations.contains(id)) return;
    AudioService.select();
    final next = TodayPath.forChild();
    final route = next.station == id
        ? next.route
        : id == 'math' && GameData.childAge <= 4
            ? '/mini/counting'
            : _missions[id]!.$4;
    await Navigator.of(context).pushNamed(route);
  }

  void _view(BuildContext context, String id) {
    showDialog<void>(
        context: context,
        builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
                backgroundColor: const Color(0xfffff8e6),
                scrollable: true,
                title: Text('با هم حرف بزنیم',
                    style: _text(22), textAlign: TextAlign.center),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset(albumPortrait(id), height: 170, cacheWidth: 400),
                  Text(_questions[id]!,
                      style: _text(18), textAlign: TextAlign.center)
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text('برگشت به آلبوم', style: _text(16, _sea)))
                ])));
  }

  @override
  Widget build(BuildContext context) => Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
          backgroundColor: const Color(0xfffff7df),
          body: SafeArea(
              child: ValueListenableBuilder<int>(
                  valueListenable: GameData.changes,
                  builder: (_, __, ___) {
                    final next = TodayPath.forChild();
                    final earned =
                        GameData.isTodayStationDone(TodayPath.rewardKey);
                    final n = next.doneCount;
                    final owned = TodayPath.album.where(TodayPath.owns).length;
                    final motion = !MediaQuery.disableAnimationsOf(context);
                    return Center(
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 510),
                            child: ListView(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 10, 14, 24),
                                children: [
                                  Row(children: [
                                    IconButton.filled(
                                        style: IconButton.styleFrom(
                                            backgroundColor: _ink),
                                        onPressed: () =>
                                            Navigator.maybePop(context),
                                        tooltip: 'بازگشت',
                                        icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            textDirection: TextDirection.ltr,
                                            color: Colors.white)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text('آلبوم فندقی',
                                            style: _text(24))),
                                    Text('${_fa(n)} از ۴',
                                        style: _text(17, _sea))
                                  ]),
                                  const SizedBox(height: 12),
                                  Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(26),
                                          gradient: const LinearGradient(
                                              colors: [
                                                Color(0xff006459),
                                                Color(0xff097f86)
                                              ])),
                                      padding: const EdgeInsets.fromLTRB(
                                          8, 10, 14, 8),
                                      child: Row(children: [
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                              Text(
                                                  n == 4
                                                      ? 'هر چهار کار تمام شد!'
                                                      : next.station == 'rest'
                                                          ? 'وقت استراحت'
                                                          : 'بیا با هم بازی کنیم!',
                                                  style:
                                                      _text(19, Colors.white)),
                                              const SizedBox(height: 6),
                                              Text(
                                                  n == 4
                                                      ? earned
                                                          ? 'جایزهٔ امروز را گرفتی.'
                                                          : 'جایزه‌ات آماده است!'
                                                      : next.station == 'rest'
                                                          ? next.reason
                                                          : 'پیشنهاد من برای تو\n${next.title}',
                                                  style: _text(15,
                                                      const Color(0xffffe495))),
                                              const SizedBox(height: 10),
                                              Row(children: [
                                                for (var i = 0; i < 4; i++)
                                                  Expanded(
                                                      child: Container(
                                                          height: 8,
                                                          margin:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      2),
                                                          decoration: BoxDecoration(
                                                              color: i < n
                                                                  ? _sun
                                                                  : Colors
                                                                      .white30,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          8))))
                                              ])
                                            ])),
                                        TweenAnimationBuilder<double>(
                                            key: ValueKey(n),
                                            duration: motion
                                                ? const Duration(
                                                    milliseconds: 620)
                                                : Duration.zero,
                                            tween: Tween(begin: .65, end: 1),
                                            curve: Curves.easeOutBack,
                                            builder: (_, v, child) =>
                                                Transform.scale(
                                                    scale: v, child: child),
                                            child: Image.asset(
                                                albumPortrait([
                                                  'wink',
                                                  'think',
                                                  'wow',
                                                  'cheer',
                                                  'party'
                                                ][n]),
                                                fit: BoxFit.contain,
                                                width: 104,
                                                height: 104,
                                                cacheWidth: 280))
                                      ])),
                                  if (n == 4 && !earned)
                                    Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: FilledButton.icon(
                                            style: FilledButton.styleFrom(
                                                backgroundColor: _sun,
                                                foregroundColor: _ink,
                                                minimumSize: const Size(0, 54)),
                                            onPressed: () =>
                                                showTodayCompleteSheet(context),
                                            icon: const Icon(
                                                Icons.card_giftcard_rounded),
                                            label: Text('گرفتن ۲۰ ستاره',
                                                style: _text(18)))),
                                  for (final id in TodayPath.stations)
                                    _row(context, id, next.station == id),
                                  const SizedBox(height: 18),
                                  Row(children: [
                                    Expanded(
                                        child: Text('عکس‌های من',
                                            style: _text(21))),
                                    Text('${_fa(owned)} از ۷',
                                        style: _text(16, _sea))
                                  ]),
                                  Text(
                                      owned == 0
                                          ? 'هر روز با تکمیل چهار کار و گرفتن جایزه، یک عکس باز کن.'
                                          : 'روی عکس بزن و با خانواده حرف بزن.',
                                      style: _text(14, _sea)),
                                  const SizedBox(height: 10),
                                  LayoutBuilder(
                                      builder: (_, box) => Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                for (final id in TodayPath.album)
                                                  SizedBox.square(
                                                      dimension: (box.maxWidth - 24) /
                                                          4,
                                                      child: Material(
                                                          color: TodayPath.owns(id)
                                                              ? Colors.white
                                                              : const Color(
                                                                  0xfff0e2c5),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                  18),
                                                          clipBehavior:
                                                              Clip.antiAlias,
                                                          child: TodayPath.owns(id)
                                                              ? InkWell(
                                                                  onTap: () => _view(
                                                                      context, id),
                                                                  child: Image.asset(
                                                                      albumPortrait(id),
                                                                      semanticLabel: 'عکس ${_fa(TodayPath.album.indexOf(id) + 1)}',
                                                                      cacheWidth: 200))
                                                              : const Icon(Icons.lock_rounded, color: Color(0xff937650), semanticLabel: 'عکس قفل است')))
                                              ])),
                                ])));
                  }))));
  Widget _row(BuildContext context, String id, bool recommended) {
    final (icon, c, detail, _) = _missions[id]!;
    final done = GameData.isTodayStationDone(id);
    return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Material(
            color: done ? const Color(0xffd9f6e5) : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    width: recommended ? 2 : 1,
                    color: recommended ? _sun : const Color(0xffe6d9bb))),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
                key: ValueKey('mission-$id'),
                onTap: () => _launch(context, id),
                child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(children: [
                      CircleAvatar(
                          radius: 22,
                          backgroundColor: c,
                          child: Icon(icon, color: Colors.white)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(TodayPath.stationTitles[id]!,
                                style: _text(17)),
                            Text(done ? 'انجام شد' : detail,
                                style: _text(14, _sea))
                          ])),
                      Icon(
                          done
                              ? Icons.check_circle_rounded
                              : Icons.play_circle_fill_rounded,
                          color: done ? _sea : c,
                          size: 30)
                    ])))));
  }
}
