import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/audio_service.dart';

enum Voyage {
  shapes('اسکلهٔ شکل‌ها', 'شکل‌ها'),
  colors('ساحل رنگ‌ها', 'رنگ‌ها'),
  mixed('جزیرهٔ گنج', 'گنج');

  const Voyage(this.title, this.label);
  final String title, label;
  String get stamp => 'harbor_$name';
}

class Cargo {
  final String id, label;
  final int hex;
  Color get color => Color(hex);
  const Cargo(this.id, this.label, this.hex);
  bool get isShape => id.startsWith('s');
  String get voice => AudioService.learningVoiceAsset(
      topicId: isShape ? 'shapes' : 'colors', cardId: id)!;
  static const shapes = [
    Cargo('s1', 'دایره', 0xffe25144),
    Cargo('s2', 'مربع', 0xff1975c6),
    Cargo('s3', 'مثلث', 0xff0a9a71),
    Cargo('s4', 'مستطیل', 0xfff08426),
    Cargo('s5', 'بیضی', 0xffad48bd),
    Cargo('s6', 'ستاره', 0xffffbc12),
    Cargo('s7', 'قلب', 0xffdc3967),
    Cargo('s8', 'لوزی', 0xff167594),
    Cargo('s9', 'هلال', 0xff7240c8),
    Cargo('s10', 'پنج‌ضلعی', 0xff539431)
  ];
  static const colors = [
    Cargo('c1', 'قرمز', 0xffe82528),
    Cargo('c2', 'زرد', 0xffffdf17),
    Cargo('c3', 'آبی', 0xff125be2),
    Cargo('c4', 'سبز', 0xff139044),
    Cargo('c5', 'نارنجی', 0xffff8312),
    Cargo('c6', 'بنفش', 0xff8a30ba),
    Cargo('c7', 'صورتی', 0xffff91c9),
    Cargo('c8', 'قهوه‌ای', 0xff864221),
    Cargo('c9', 'سفید', 0xffffffff),
    Cargo('c10', 'سیاه', 0xff15151b),
    Cargo('c11', 'خاکستری', 0xff939397),
    Cargo('c12', 'طلایی', 0xffca921a)
  ];
}

// Each trip uses a shuffled deck so the opening rounds cover different words.
class ManifestDeck {
  final Random random;
  final Voyage voyage;
  final bool shapesOnly;
  late final List<Cargo> _shapes = Cargo.shapes.toList()..shuffle(random);
  late final List<Cargo> _colors = Cargo.colors.toList()..shuffle(random);
  ManifestDeck(this.voyage, this.random, {this.shapesOnly = false});
  ({List<Cargo> order, List<Cargo> choices}) deal(int round,
      {required bool support}) {
    final count = support ? 1 : [1, 1, 2, 2, 3][round];
    final start = [0, 1, 2, 4, 6][round];
    final mixed = voyage == Voyage.mixed && !shapesOnly;
    final primary =
        shapesOnly || voyage == Voyage.shapes || mixed && round.isEven
            ? _shapes
            : _colors;
    final other = primary == _shapes ? _colors : _shapes;
    final order = [
      for (int i = 0; i < count; i++)
        (mixed && i.isOdd ? other : primary)[start + i]
    ];
    final choices = order.toList();
    if (mixed && count == 1) choices.add(other[start]);
    final rest = primary.where((c) => !order.contains(c)).toList()
      ..shuffle(random);
    choices.addAll(rest.take((support
            ? 2
            : round == 0
                ? 2
                : 4) -
        choices.length));
    choices.shuffle(random);
    return (order: order, choices: choices);
  }
}
