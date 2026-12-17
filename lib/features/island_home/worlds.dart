import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/app_fonts.dart';
import '../../core/growth/growth_store.dart';
import '../../core/play_limit.dart';
import '../../core/growth/parent_controls.dart';
import '../../core/game_data.dart';
import '../../core/listening_mark.dart';
import '../../core/growth/persian_digits.dart';
import '../../core/learning/today_path.dart';
import '../garden/garden.dart';
import '../cottage/cottage.dart';
import '../harbor/harbor.dart';
import '../story_train/story_train.dart';
import 'widgets/daily_album.dart';

const _ink = Color(0xff143954);
const _gold = Color(0xffffce4d);

Future<void> showWorlds(BuildContext home, VoidCallback openMap) async {
  final mark = ListeningMark.current;
  final destinations = <(String, IconData, String, Widget Function()?)>[
    (
      'آلبوم امروز',
      Icons.collections_bookmark_rounded,
      '/daily-album',
      () => const DailyAlbum()
    ),
    ('خانهٔ من', Icons.cottage_rounded, '/cottage', () => const Cottage()),
    ('بندر صداها', Icons.sailing_rounded, '/harbor', () => const Harbor()),
    (
      'باغ پروانه‌ها',
      Icons.local_florist_rounded,
      '/garden',
      () => const GardenGame()
    ),
    if (GrowthStore.storiesAllowed)
      (
        'قطار قصه‌ها',
        Icons.train_rounded,
        '/story-train',
        () => const TrainStation()
      ),
    ('شهربازی', Icons.sports_esports_rounded, '/games-carnival', null),
    if (GrowthStore.storiesAllowed)
      ('قصه‌ها', Icons.menu_book_rounded, '/stories', null),
    if (GrowthStore.cartoonsAllowed)
      ('کارتون', Icons.live_tv_rounded, '/cartoons', null),
    ('لالایی', Icons.nights_stay_rounded, '/lullabies', null),
    ('قرآن کودک', Icons.auto_stories_rounded, '/quran', null),
    ('شعرها', Icons.mic_rounded, '/poems', null),
  ];
  final choice = await showModalBottomSheet<int>(
    context: home,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xfffff7df),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
            top: false,
            child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    const SizedBox.square(dimension: 78, child: FandoqiWave()),
                    Expanded(
                        child: Text('کجا بریم؟',
                            style: AppFonts.kids(fontSize: 24, color: _ink))),
                    CloseButton(onPressed: () => Navigator.pop(context)),
                  ]),
                  const SizedBox(height: 8),
                  if (mark != null &&
                      !ParentControls.isRouteBlocked(mark.route))
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                            color: const Color(0xff06685f),
                            borderRadius: BorderRadius.circular(20),
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              key: const ValueKey('resume-audio'),
                              onTap: () => Navigator.pop(context, -2),
                              leading: const Icon(Icons.headphones_rounded,
                                  color: _gold, size: 30),
                              title: Text('ادامهٔ شنیدن',
                                  style: AppFonts.kids(
                                      fontSize: 16, color: _gold)),
                              subtitle: Text(mark.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppFonts.kids(
                                      fontSize: 15, color: Colors.white)),
                              trailing: Text(
                                  PersianDigits.toFa(
                                      '${mark.position.inMinutes}:${(mark.position.inSeconds % 60).toString().padLeft(2, "0")}'),
                                  textDirection: TextDirection.ltr,
                                  style: AppFonts.kids(
                                      fontSize: 16, color: Colors.white)),
                            ))),
                  GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              MediaQuery.sizeOf(context).width < 340 ? 1 : 2,
                          mainAxisExtent: 76,
                          crossAxisSpacing: 8),
                      itemCount: destinations.length,
                      itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.white,
                              child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  key: ValueKey(destinations[i].$3),
                                  onTap: () => Navigator.pop(context, i),
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      child: Row(children: [
                                        CircleAvatar(
                                            radius: 20,
                                            backgroundColor: const [
                                              Color(0xffffebad),
                                              Color(0xffc7f5e1),
                                              Color(0xffc4eaff),
                                              Color(0xffffdae4)
                                            ][i % 4],
                                            child: Icon(destinations[i].$2,
                                                color: _ink)),
                                        const SizedBox(width: 8),
                                        Expanded(
                                            child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Text(destinations[i].$1,
                                                    style: AppFonts.kids(
                                                        fontSize: 17,
                                                        color: _ink))))
                                      ])))))),
                  FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: _gold,
                          foregroundColor: _ink,
                          minimumSize: const Size(double.infinity, 54)),
                      onPressed: () => Navigator.pop(context, -1),
                      icon: const Icon(Icons.map_rounded),
                      label: Text('همهٔ بازی‌ها روی نقشه',
                          style: AppFonts.kids(fontSize: 18, color: _ink))),
                ])))),
  );
  if (!home.mounted || choice == null) return;
  if (choice == -1) {
    openMap();
    return;
  }
  if (choice == -2) {
    if (mark == null ||
        ParentControls.isRouteBlocked(mark.route) ||
        !canStartPlay(home)) return;
    await Navigator.of(home).pushNamed(mark.route);
    return;
  }
  final target = destinations[choice];
  if (target.$3 != '/daily-album' &&
      target.$3 != '/lullabies' &&
      !canStartPlay(home)) return;
  if (target.$3 != '/daily-album' && ParentControls.isRouteBlocked(target.$3)) {
    return;
  }
  if (target.$4 == null) {
    await Navigator.of(home).pushNamed(target.$3);
    return;
  }
  await Navigator.of(home).push(MaterialPageRoute<void>(
      settings: RouteSettings(name: target.$3), builder: (_) => target.$4!()));
}

/// Animate each part separately. Only the painter is repainted on each tick.
class FandoqiWave extends StatefulWidget {
  const FandoqiWave({super.key});
  @override
  State<FandoqiWave> createState() => _WaveState();
}

class _WaveState extends State<FandoqiWave>
    with SingleTickerProviderStateMixin {
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 4));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        GrowthStore.reduceMotion ||
        !TickerMode.of(context)) {
      clock.stop();
      clock.value = 0;
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: CustomPaint(
          painter: _Squirrel(clock), child: const SizedBox.expand()));
}

class _Squirrel extends CustomPainter {
  final Animation<double> clock;
  _Squirrel(this.clock) : super(repaint: clock);
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);
    final t = clock.value;
    final a = 2 * math.pi * t;
    const fur = Color(0xffcb6122),
        pale = Color(0xffffdfaa),
        brown = Color(0xff482718);
    final p = Paint();
    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          p..color = color);
    }

    canvas.save();
    canvas.translate(-9, 33);
    canvas.rotate(math.sin(a) * .12);
    oval(-19, -11, 32, 45, fur);
    oval(-23, -24, 24, 24, pale);
    oval(-18, -24, 17, 17, fur);
    canvas.restore();
    oval(0, 23, 42, 45, fur);
    oval(0, 27, 29, 33, pale);
    for (final x in [-13.0, 13.0]) {
      oval(x, 42, 18, 10, brown);
    }
    canvas.save();
    canvas.translate(17, 25);
    canvas.rotate(.58 + .28 * math.sin(3 * a));
    oval(0, -12, 12, 32, fur);
    oval(0, -28, 16, 16, pale);
    for (final x in [-5.0, 0.0, 5.0]) {
      oval(x, -35, 5, 8, pale);
    }
    canvas.restore();
    canvas.save();
    canvas.translate(0, -8 + 1.6 * math.sin(a));
    canvas.rotate(.05 * math.sin(a));
    for (final x in [-20.0, 20.0]) {
      oval(x, -24, 19, 30, fur);
      oval(x, -24, 11, 20, const Color(0xfffcab8f));
    }
    oval(0, 0, 66, 54, fur);
    oval(0, 10, 57, 32, pale);
    final blink = ((t - .46).abs() * 30).clamp(.05, 1.0).toDouble();
    for (final x in [-12.0, 12.0]) {
      oval(x, -2, 12, 17 * blink, brown);
      if (blink > .5) {
        oval(x - 2, -5, 4, 4, Colors.white);
      }
    }
    oval(0, 7, 10, 7, brown);
    canvas.drawArc(
        const Rect.fromLTWH(-7, 8, 14, 11),
        0,
        math.pi,
        false,
        Paint()
          ..color = brown
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Squirrel oldDelegate) => clock != oldDelegate.clock;
}

class WorldBar extends StatelessWidget {
  const WorldBar({super.key, required this.openMap});
  final VoidCallback openMap;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
      valueListenable: GameData.changes,
      builder: (_, __, ___) {
        final count = TodayPath.countDone();
        final ready =
            count == 4 && !GameData.isTodayStationDone(TodayPath.rewardKey);
        return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380, maxHeight: 65),
                child: Row(children: [
                  Expanded(
                      flex: 5,
                      child: Material(
                          color: _ink,
                          shape: RoundedRectangleBorder(
                              side: const BorderSide(color: _gold, width: 2),
                              borderRadius: BorderRadius.circular(28)),
                          clipBehavior: Clip.antiAlias,
                          elevation: 4,
                          child: InkWell(
                              key: const ValueKey('worlds'),
                              onTap: () => showWorlds(context, openMap),
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  child: Row(children: [
                                    const Flexible(
                                        child: AspectRatio(
                                            aspectRatio: 1,
                                            child: FandoqiWave())),
                                    Expanded(
                                        flex: 2,
                                        child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text('دنیاهای جزیره',
                                                style: AppFonts.kids(
                                                    fontSize: 19,
                                                    color: Colors.white)))),
                                    const Icon(Icons.explore_rounded,
                                        color: _gold, size: 24)
                                  ]))))),
                  const SizedBox(width: 8),
                  Expanded(
                      flex: 3,
                      child: Material(
                          color: _gold,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              side: const BorderSide(
                                  color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(26)),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                              key: const ValueKey('daily-world'),
                              onTap: () => openDailyAlbum(context),
                              child: Padding(
                                  padding: const EdgeInsets.all(7),
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(children: [
                                        Icon(
                                            ready
                                                ? Icons.card_giftcard_rounded
                                                : Icons
                                                    .collections_bookmark_rounded,
                                            color: _ink),
                                        const SizedBox(width: 6),
                                        Column(children: [
                                          Text(ready ? 'جایزه‌ام' : 'امروز',
                                              style: AppFonts.kids(
                                                  fontSize: 16, color: _ink)),
                                          Text(
                                              '${PersianDigits.toFa(count)} از ۴',
                                              style: AppFonts.kids(
                                                  fontSize: 13, color: _ink))
                                        ])
                                      ])))))),
                ])));
      });
}
