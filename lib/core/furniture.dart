enum Furnishing {
  mint(Zone.wall, 'نعنایی', 0, 0xff72cebc),
  peach(Zone.wall, 'هلویی', 0, 0xffffae80),
  lilac(Zone.wall, 'یاسی', 5, 0xffb29ae0),
  sky(Zone.wall, 'آسمانی', 10, 0xff80c9f1),
  cranberry(Zone.rug, 'اناری', 0, 0xffd35260),
  lagoon(Zone.rug, 'دریایی', 0, 0xff2188ad),
  honey(Zone.rug, 'عسلی', 5, 0xffee9826),
  meadow(Zone.rug, 'چمنی', 10, 0xff239a7c),
  coral(Zone.sofa, 'مرجانی', 0, 0xffeb6944),
  ocean(Zone.sofa, 'اقیانوس', 0, 0xff4274b5),
  grape(Zone.sofa, 'انگوری', 8, 0xff8953b9),
  sunshine(Zone.sofa, 'آفتاب', 12, 0xfff2ab26),
  boat(Zone.toy, 'قایق', 0, 0xff137eaa),
  ball(Zone.toy, 'توپ', 0, 0xffd94450),
  rocket(Zone.toy, 'موشک', 6, 0xffd45c3d),
  robot(Zone.toy, 'ربات', 12, 0xff258b80);

  const Furnishing(this.zone, this.title, this.price, this.tint);
  final Zone zone;
  final String title;
  final int price, tint;
  String get key => 'cottage_$name';
}

enum Zone {
  wall('دیوار'),
  rug('فرش'),
  sofa('مبل'),
  toy('بازی');

  const Zone(this.title);
  final String title;
  Iterable<Furnishing> get options =>
      Furnishing.values.where((f) => f.zone == this);
}
