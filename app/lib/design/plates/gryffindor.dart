import 'dart:math' as math;
import 'dart:ui';

/// Paints an unlettered silk standard on the logical content canvas.
void paintGryffindor(Canvas canvas, Size size, Color ink, bool dark) {
  if (size.isEmpty || !size.isFinite) return;
  final aspect = size.width / size.height;
  final narrow = ((1.25 - aspect) / .65).clamp(0.0, 1.0);
  final focal = Offset(size.width * (.72 + .10 * narrow), size.height * (.70 - .04 * narrow));
  final heightScale = size.height / 700;
  final widthScale = lerpDouble(size.width / 1000, heightScale * .84, narrow)!;
  final dye = _Dyes(ink, dark);

  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.translate(focal.dx, focal.dy);
  canvas.scale(widthScale, heightScale);
  canvas.rotate(-.67 * narrow);
  canvas.translate(-720, -490);

  // Follow the cloth from the slack train, through the tucked reverse,
  // to the lifted face. Both edges of each crease belong to adjoining plies.
  const train = _Silk(
    _Rail(Offset(-180, 416), Offset(201, 710), Offset(362, 378), Offset(709, 456)),
    _Rail(Offset(-180, 542), Offset(118, 760), Offset(499, 501), Offset(789, 532)),
  );
  const turnover = _Silk(
    _Rail(Offset(709, 456), Offset(704, 448), Offset(663, 424), Offset(646, 390)),
    _Rail(Offset(789, 532), Offset(773, 558), Offset(703, 532), Offset(684, 493)),
  );
  const face = _Silk(
    _Rail(Offset(646, 390), Offset(818, 434), Offset(824, 107), Offset(1190, -116)),
    _Rail(Offset(684, 493), Offset(881, 570), Offset(928, 225), Offset(1265, 81)),
  );

  void silk(_Silk panel, List<Color> colors, Offset from, Offset to, int seed) {
    final outline = panel.band(0, 1);
    final stops = List<double>.generate(colors.length, (i) => i / (colors.length - 1));
    canvas.drawPath(outline, Paint()..shader = Gradient.linear(from, to, colors, stops));
    // A rolled selvedge has a narrow hot crest and a wider fall into shade.
    // Stack translucent warp bands to keep the sheen aligned with the bend.
    final lustre = Paint()..color = dye.glint.withAlpha(9);
    final hollow = Paint()..color = dye.shadow.withAlpha(17);
    for (var i = 0; i < 12; i++) {
      final spread = (12 - i) / 12;
      canvas.drawPath(panel.band(.25 - .16 * spread, .25 + .24 * spread), lustre);
      canvas.drawPath(panel.band(.76 - .23 * spread, .76 + .11 * spread), hollow);
    }
    // Long slivers of reflected light follow the warp through the bend.
    canvas.drawPath(panel.pleat(.18, .05, .27), Paint()..color = dye.sheen);
    canvas.drawPath(panel.pleat(.53, .72, .48), Paint()..color = dye.shade);
    canvas.drawPath(panel.band(.91, 1), Paint()..color = dye.shade);
    panel.weave(canvas, dye, seed);
    panel.cord(canvas, .083, dye);
    panel.cord(canvas, .89, dye);
  }

  silk(train, [dye.wine, dye.scarlet, dye.wine, dye.garnet], const Offset(-90, 600), const Offset(738, 449), 11);
  _spray(canvas, train.at(.39, .65), -.42, .64, dye);
  _spray(canvas, train.at(.61, .68), -.65, .47, dye);

  canvas.save();
  canvas.clipPath(train.band(0, 1));
  final foldedShadow = Paint()
    ..color = dye.shadow.withAlpha(170)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
  canvas.drawPath(turnover.band(0, 1).shift(const Offset(-7, 10)), foldedShadow);
  canvas.drawPath(face.band(0, 1).shift(const Offset(-8, 12)), foldedShadow);
  canvas.restore();

  silk(turnover, [dye.garnet, dye.shadow, dye.wine], const Offset(743, 541), const Offset(684, 432), 31);
  silk(
    face,
    [dye.scarlet, dye.garnet, dye.wine, dye.scarlet, dye.garnet],
    const Offset(673, 480),
    const Offset(1130, -22),
    7,
  );

  for (final (along, across, angle, scale) in const [
    (.09, .68, -.50, .72),
    (.15, .76, .36, .90),
    (.20, .63, .71, .55),
    (.32, .53, .56, .66),
    (.37, .64, .96, .45),
    (.55, .70, .48, .93),
    (.61, .61, .92, .57),
    (.83, .62, .66, .80),
  ]) {
    _spray(canvas, face.at(along, across), angle, scale, dye);
  }
  canvas.restore();
}

class _Dyes {
  _Dyes(Color ink, bool dark)
    : garnet = Color.lerp(Color(dark ? 0xff9a354c : 0xff92394a), ink.withAlpha(255), .10)!,
      scarlet = Color(dark ? 0xffc85a60 : 0xffb75456),
      wine = Color(dark ? 0xff692239 : 0xff652333),
      shadow = Color(dark ? 0xff371929 : 0xff461d2b),
      gold = Color(dark ? 0xffdfae71 : 0xffcc995c),
      glint = Color(dark ? 0xffffdaa1 : 0xfff6d19a),
      leaf = Color(dark ? 0xffb8a578 : 0xffbaa677),
      petal = Color(dark ? 0xfff2bfb0 : 0xffeab9a4);
  final Color garnet, scarlet, wine, shadow, gold, glint, leaf, petal;
  final Color sheen = const Color(0x22ffc0a5);
  final Color shade = const Color(0x32290720);
}

class _Rail {
  const _Rail(this.a, this.b, this.c, this.d);
  final Offset a, b, c, d;

  Offset at(double t) {
    final s = 1 - t;
    return a * (s * s * s) + b * (3 * s * s * t) + c * (3 * s * t * t) + d * (t * t * t);
  }

  void trace(Path path) => path.cubicTo(b.dx, b.dy, c.dx, c.dy, d.dx, d.dy);
  _Rail get reversed => _Rail(d, c, b, a);
}

Paint _thread(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

class _Silk {
  const _Silk(this.top, this.bottom);
  final _Rail top, bottom;

  Offset at(double t, double v) => Offset.lerp(top.at(t), bottom.at(t), v)!;

  _Rail _warp(double v) => _Rail(
    Offset.lerp(top.a, bottom.a, v)!,
    Offset.lerp(top.b, bottom.b, v)!,
    Offset.lerp(top.c, bottom.c, v)!,
    Offset.lerp(top.d, bottom.d, v)!,
  );

  Path _strip(_Rail first, _Rail last) {
    final path = Path()..moveTo(first.a.dx, first.a.dy);
    first.trace(path);
    path.lineTo(last.d.dx, last.d.dy);
    last.reversed.trace(path);
    return path..close();
  }

  Path band(double a, double b) => _strip(_warp(a), _warp(b));

  Path pleat(double edge, double bow, double tip) {
    final near = _warp(edge);
    final far = _Rail(near.a, _warp(bow).b, _warp(tip).c, near.d);
    return _strip(near, far);
  }

  void weave(Canvas canvas, _Dyes dye, int seed) {
    final warp = Path();
    for (var i = 1; i < 37; i++) {
      final rail = _warp(i / 37);
      warp.moveTo(rail.a.dx, rail.a.dy);
      rail.trace(warp);
    }
    canvas.drawPath(warp, _thread(const Color(0x28f7bda8), .55));

    // Broken weft picks catch the light in irregular patches. Sample in
    // material coordinates so the marks turn with the cloth.
    final rand = math.Random(seed);
    final picks = Path();
    for (var patch = 0; patch < 48; patch++) {
      final t = rand.nextDouble() * .97;
      final v = rand.nextDouble() * .84 + .04;
      for (var j = 0; j < 4; j++) {
        final u = t + j * .0017;
        final start = at(u, v + rand.nextDouble() * .016);
        final end = at(u, v + .027 + rand.nextDouble() * .043);
        picks.moveTo(start.dx, start.dy);
        picks.lineTo(end.dx, end.dy);
      }
    }
    canvas.drawPath(picks, _thread(dye.petal.withAlpha(75), .73));
  }

  void cord(Canvas canvas, double v, _Dyes dye) {
    final rail = _warp(v);
    final line = Path()..moveTo(rail.a.dx, rail.a.dy);
    rail.trace(line);
    canvas.drawPath(line, _thread(dye.shadow, 3.5));
    canvas.drawPath(line, _thread(dye.gold, 1.9));
    final ties = Path();
    final shine = Path();
    final metric = line.computeMetrics().first;
    for (var d = 3.0; d < metric.length; d += 9.5) {
      final tangent = metric.getTangentForOffset(d)!;
      final p = tangent.position;
      final along = tangent.vector;
      final across = Offset(-along.dy, along.dx);
      final a = p - across * 1.5 - along * .7;
      final b = p + across * 1.5 + along * .7;
      ties.moveTo(a.dx, a.dy);
      ties.lineTo(b.dx, b.dy);
      final c = p + along * 2;
      final e = p + along * 5;
      shine.moveTo(c.dx, c.dy);
      shine.lineTo(e.dx, e.dy);
    }
    canvas.drawPath(ties, _thread(dye.wine, 1.1));
    canvas.drawPath(shine, _thread(dye.glint, .8));
  }
}

// A stitched cinquefoil, two nodding buds and paired lanceolate leaves.
void _spray(Canvas canvas, Offset base, double angle, double scale, _Dyes dye) {
  canvas.save();
  canvas.translate(base.dx, base.dy);
  canvas.rotate(angle);
  canvas.scale(scale);
  final stems = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(5, -16, -1, -36)
    ..moveTo(2, -9)
    ..quadraticBezierTo(-7, -27, -16, -23)
    ..moveTo(2, -17)
    ..quadraticBezierTo(12, -34, 18, -29);
  canvas.drawPath(stems, _thread(dye.leaf, 1.4));
  final leaves = Path()
    ..moveTo(1, -6)
    ..quadraticBezierTo(-9, -7, -13, -17)
    ..quadraticBezierTo(-2, -16, 1, -6)
    ..moveTo(2, -13)
    ..quadraticBezierTo(6, -23, 13, -21)
    ..quadraticBezierTo(12, -15, 2, -13)
    ..moveTo(1, -26)
    ..quadraticBezierTo(-5, -27, -8, -34)
    ..quadraticBezierTo(-1, -32, 1, -26);
  canvas.drawPath(leaves, Paint()..color = dye.leaf);
  final buds = Path();
  for (final p in const [Offset(-16, -23), Offset(18, -29)]) {
    buds.moveTo(p.dx, p.dy);
    buds.relativeQuadraticBezierTo(-4, 2, -3, 7);
    buds.relativeQuadraticBezierTo(2, -2, 3, 0);
    buds.relativeQuadraticBezierTo(4, -2, 0, -7);
  }
  canvas.drawPath(buds, Paint()..color = dye.gold);
  canvas.translate(-1, -36);
  final petal = Path()
    ..moveTo(0, 0)
    ..cubicTo(-5, -3, -3, -7, -1, -6)
    ..cubicTo(3, -8, 4, -4, 0, 0);
  final floss = Paint()..color = dye.petal;
  for (var i = 0; i < 5; i++) {
    canvas.drawPath(petal, floss);
    canvas.rotate(math.pi * 2 / 5);
  }
  canvas.drawCircle(Offset.zero, 1.8, Paint()..color = dye.glint);
  canvas.restore();
}
