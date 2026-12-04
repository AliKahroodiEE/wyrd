import 'dart:math' as math;
import 'dart:ui';

/// An oblique survey of a copper escarpment and its alluvial valley.
void paintOriginal(Canvas canvas, Size size, Color ink, bool dark) {
  if (size.isEmpty || !size.isFinite || ink.a == 0) return;

  final aspect = size.width / size.height;
  final portrait = ((1.30 - aspect) / .76).clamp(0.0, 1.0);
  final turn = portrait * portrait * (3 - 2 * portrait);
  final scale = size.width / (1010 - 395 * turn);
  final rise = math.min(scale, size.height / 540);
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.translate(size.width * (.72 + .075 * turn), size.height * (.70 - .23 * turn));
  canvas.scale(scale, rise);
  canvas.rotate(-1.02 * turn);
  canvas.translate(-700, -390);
  _SurveyPlate(canvas, ink, dark).paint();
  canvas.restore();
}

class _SurveyPlate {
  _SurveyPlate(this.canvas, this.ink, this.dark);

  final Canvas canvas;
  final Color ink;
  final bool dark;

  late final slate = _pigment(0x435665, 0x94afbd);
  late final copper = _pigment(0x96452f, 0xf5946a);
  late final brass = _pigment(0xb27637, 0xffce87);
  late final water = _pigment(0x607e83, 0x8bc5cf);

  Color _pigment(int day, int night) => Color.lerp(Color(0xff000000 | (dark ? night : day)), ink, .09)!;
  Color _wash(Color color, double density) => color.withValues(alpha: density * ink.a);

  void _fill(Path shape, Color color, double density) {
    canvas.drawPath(shape, Paint()..color = _wash(color, density));
  }

  void _etch(Path line, Color color, double width, double density) {
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..color = _wash(color, density),
    );
  }

  void paint() {
    // These two cuts share the same bends. The exposed strip between them
    // tapers from braided flats in the west to a gorge in the east.
    final far = Path()
      ..moveTo(-850, 685)
      ..cubicTo(-180, 715, -75, 535, 94, 524)
      ..cubicTo(198, 518, 207, 464, 282, 460)
      ..cubicTo(353, 457, 409, 504, 473, 469)
      ..cubicTo(515, 447, 493, 421, 575, 416)
      ..cubicTo(650, 410, 725, 470, 802, 439)
      ..cubicTo(909, 397, 756, 375, 829, 339)
      ..cubicTo(866, 318, 987, 326, 973, 279)
      ..cubicTo(960, 243, 1109, 220, 1234, 190)
      ..lineTo(1730, 80);
    final near = Path()
      ..moveTo(-850, 740)
      ..cubicTo(-175, 764, -56, 560, 104, 552)
      ..cubicTo(199, 546, 220, 481, 287, 482)
      ..cubicTo(353, 479, 424, 521, 487, 482)
      ..cubicTo(536, 451, 511, 433, 579, 429)
      ..cubicTo(655, 426, 730, 485, 813, 449)
      ..cubicTo(928, 400, 768, 372, 835, 345)
      ..cubicTo(889, 321, 995, 329, 979, 279)
      ..cubicTo(969, 247, 1115, 223, 1234, 193)
      ..lineTo(1730, 81);
    Path northOf(Path bank) => Path.from(bank)
      ..lineTo(1730, -1400)
      ..lineTo(-850, -1400)
      ..close();
    canvas.save();
    canvas.clipPath(northOf(far));
    _distantRidge();
    _hill(const Offset(186, 434), 1.20, .64, -.17, slate);
    _hill(const Offset(962, 307), 1.05, .61, -.35, slate);
    _hill(const Offset(677, 383), 1.08, .90, -.06, copper);
    canvas.restore();

    canvas.save();
    canvas.clipPath(northOf(near));
    final floodplain = Path.from(far)
      ..lineTo(1730, 1500)
      ..lineTo(-850, 1500)
      ..close();
    _fill(floodplain, water, dark ? .31 : .26);
    final threads = Path()
      ..moveTo(-82, 583)
      ..cubicTo(-17, 550, 40, 533, 95, 530)
      ..moveTo(144, 524)
      ..cubicTo(210, 504, 233, 463, 285, 467)
      ..moveTo(307, 471)
      ..cubicTo(355, 474, 386, 493, 424, 488)
      ..moveTo(524, 438)
      ..cubicTo(565, 402, 630, 426, 671, 440)
      ..moveTo(734, 456)
      ..cubicTo(778, 465, 833, 445, 849, 421)
      ..moveTo(864, 332)
      ..cubicTo(888, 324, 915, 326, 939, 317);
    _etch(threads, water, 1.25, .80);
    canvas.restore();
    _etch(far, slate, 1.9, .70);
    _etch(near, water, 1.25, .67);

    // A few silt bars and cut-bank terraces, open towards the viewer.
    final bars = Path()
      ..moveTo(-20, 567)
      ..cubicTo(14, 548, 44, 538, 74, 539)
      ..cubicTo(42, 543, 15, 555, -20, 567)
      ..moveTo(321, 472)
      ..cubicTo(346, 472, 363, 481, 382, 485)
      ..cubicTo(356, 484, 336, 475, 321, 472)
      ..moveTo(692, 450)
      ..quadraticBezierTo(718, 456, 736, 457)
      ..quadraticBezierTo(715, 459, 692, 450);
    _fill(bars, brass, .60);
    final terraces = Path()
      ..moveTo(-80, 630)
      ..cubicTo(3, 556, 94, 578, 166, 538)
      ..moveTo(196, 520)
      ..cubicTo(284, 442, 327, 515, 419, 506)
      ..moveTo(350, 508)
      ..quadraticBezierTo(387, 519, 410, 515)
      ..moveTo(552, 441)
      ..cubicTo(629, 418, 697, 494, 786, 470)
      ..quadraticBezierTo(824, 462, 847, 442)
      ..moveTo(671, 469)
      ..cubicTo(713, 482, 742, 485, 772, 479);
    _etch(terraces, slate, 1, .38);
    _compass(const Offset(806, 496));
  }

  void _distantRidge() {
    final crest = Path()
      ..moveTo(-850, 522)
      ..cubicTo(-410, 500, -104, 479, 26, 440)
      ..lineTo(69, 435)
      ..lineTo(121, 414)
      ..lineTo(152, 417)
      ..cubicTo(198, 405, 219, 390, 261, 390)
      ..lineTo(301, 372)
      ..lineTo(327, 374)
      ..lineTo(362, 354)
      ..lineTo(379, 356)
      ..lineTo(419, 340)
      ..lineTo(439, 344)
      ..lineTo(472, 328)
      ..lineTo(490, 333)
      ..cubicTo(524, 334, 551, 310, 581, 307)
      ..lineTo(612, 287)
      ..lineTo(626, 289)
      ..lineTo(655, 273)
      ..lineTo(670, 278)
      ..lineTo(689, 273)
      ..lineTo(719, 290)
      ..lineTo(748, 289)
      ..cubicTo(817, 300, 832, 271, 866, 262)
      ..lineTo(911, 232)
      ..lineTo(925, 236)
      ..lineTo(952, 218)
      ..lineTo(982, 225)
      ..cubicTo(1060, 230, 1100, 155, 1195, 154)
      ..lineTo(1730, 23);
    final slope = Path.from(crest)
      ..lineTo(1730, 1000)
      ..lineTo(-850, 1000)
      ..close();
    _fill(slope, slate, dark ? .19 : .14);
    _etch(crest, slate, 1.15, .46);
    final sun = Path()
      ..moveTo(327, 374)
      ..lineTo(362, 354)
      ..lineTo(379, 356)
      ..lineTo(419, 340)
      ..moveTo(550, 319)
      ..quadraticBezierTo(565, 309, 581, 307)
      ..lineTo(612, 287)
      ..lineTo(626, 289)
      ..lineTo(655, 273)
      ..moveTo(866, 262)
      ..lineTo(911, 232)
      ..lineTo(925, 236)
      ..lineTo(952, 218);
    _etch(sun, brass, 2.15, .81);
    final scarps = Path()
      ..moveTo(419, 341)
      ..lineTo(401, 358)
      ..lineTo(365, 375)
      ..close()
      ..moveTo(612, 289)
      ..lineTo(596, 311)
      ..lineTo(567, 327)
      ..close()
      ..moveTo(655, 274)
      ..lineTo(644, 291)
      ..lineTo(618, 310)
      ..lineTo(626, 291)
      ..close()
      ..moveTo(689, 275)
      ..lineTo(709, 303)
      ..lineTo(721, 316)
      ..lineTo(716, 291)
      ..close()
      ..moveTo(952, 220)
      ..lineTo(944, 240)
      ..lineTo(917, 258)
      ..close();
    _fill(scarps, copper, .28);
  }

  // Two surveyed outlines: a deeply incised foot and an offset, asymmetric
  // crown. Flow lines between homologous points bend around the shoulders.
  static const _foot = [
    Offset(-206, 19),
    Offset(-178, 3),
    Offset(-143, -9),
    Offset(-135, -27),
    Offset(-94, -32),
    Offset(-51, -57),
    Offset(-27, -53),
    Offset(9, -71),
    Offset(42, -69),
    Offset(61, -58),
    Offset(91, -62),
    Offset(126, -43),
    Offset(145, -40),
    Offset(166, -16),
    Offset(188, -6),
    Offset(168, 16),
    Offset(173, 27),
    Offset(119, 49),
    Offset(83, 48),
    Offset(56, 68),
    Offset(15, 62),
    Offset(-19, 74),
    Offset(-67, 57),
    Offset(-108, 61),
    Offset(-125, 45),
    Offset(-164, 49),
    Offset(-182, 32),
  ];

  void _hill(Offset origin, double width, double height, double tilt, Color pigment) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(tilt);
    canvas.scale(width, height);
    Offset station(int i, double level) {
      final base = _foot[i];
      final crown = Offset(34 + base.dx * .19, -29 + base.dy * .16);
      final bend = math.sin(level * math.pi);
      return Offset.lerp(base, crown, level)! +
          Offset(13 * math.sin(i * .83 + origin.dx) * bend, 7 * math.cos(i * 1.41) * bend);
    }

    // Centripetal-looking shoulders with short handles retain the cuts of
    // an engraved plate. The same splines guide both contours and hachures.
    Offset point(int i, double t, double level) {
      final n = _foot.length;
      final a = station((i - 1) % n, level);
      final b = station(i % n, level);
      final c = station((i + 1) % n, level);
      final d = station((i + 2) % n, level);
      final u = 1 - t;
      return b * (u * u * (1 + 2 * t)) +
          c * (t * t * (3 - 2 * t)) +
          (c - a) * (.34 * t * u * u) -
          (d - b) * (.34 * t * t * u);
    }

    for (var j = 0; j <= 14; j++) {
      final level = j / 14;
      final contour = Path();
      for (var i = 0; i < _foot.length; i++) {
        final a = station((i - 1) % _foot.length, level);
        final b = station(i, level);
        final c = station((i + 1) % _foot.length, level);
        final d = station((i + 2) % _foot.length, level);
        if (i == 0) contour.moveTo(b.dx, b.dy);
        final p = b + (c - a) * (.34 / 3);
        final q = c - (d - b) * (.34 / 3);
        contour.cubicTo(p.dx, p.dy, q.dx, q.dy, c.dx, c.dy);
      }
      contour.close();
      if (j % 4 == 0) _fill(contour, pigment, j == 0 ? .14 : .065);
      _etch(contour, pigment, j % 4 == 0 ? 1.55 : .85, j % 4 == 0 ? .66 : .43);
    }

    final hatch = Path();
    for (var i = 1; i < _foot.length; i++) {
      final eastFace = i >= 11 && i <= 21;
      if (!eastFace && i % 4 != 1) continue;
      for (var k = 0; k < 8; k++) {
        final t = (k + .5) / 8;
        final phase = math.sin(i * 3.7 + k * .81);
        final start = (eastFace ? .09 : .32) + phase * .035;
        final depth = (eastFace ? .24 : .14) + .05 * math.cos(i + t * 3);
        final a = point(i, t, start);
        final b = point(i, t, start + depth * .45);
        final c = point(i, t, start + depth);
        hatch.moveTo(a.dx, a.dy);
        hatch.quadraticBezierTo(b.dx + 1, b.dy, c.dx, c.dy);
      }
    }
    _etch(hatch, slate, .84, .53);
    canvas.restore();
  }

  void _compass(Offset at) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(.27);
    final casing = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 13));
    final bail = Path()..addOval(Rect.fromCircle(center: const Offset(0, -15.5), radius: 2.7));
    _etch(bail, brass, 1.45, .86);
    _fill(casing, slate, .20);
    _etch(casing, brass, 1.9, .92);
    final ticks = Path();
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8;
      final unit = Offset(math.sin(a), math.cos(a));
      final tip = unit * 11;
      final root = unit * (i.isEven ? 8.7 : 10.1);
      ticks.moveTo(root.dx, root.dy);
      ticks.lineTo(tip.dx, tip.dy);
    }
    _etch(ticks, brass, .8, .75);
    final needle = Path()
      ..moveTo(0, -10)
      ..lineTo(2.8, 0)
      ..lineTo(0, 10)
      ..lineTo(-2.8, 0)
      ..close();
    _fill(needle, copper, .90);
    _fill(
      Path()
        ..moveTo(0, -10)
        ..lineTo(2.8, 0)
        ..lineTo(0, 1)
        ..lineTo(-2.8, 0)
        ..close(),
      brass,
      .95,
    );
    canvas.drawCircle(Offset.zero, 1.1, Paint()..color = _wash(slate, 1));
    canvas.restore();
  }
}
