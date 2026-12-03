import 'dart:math' as math;
import 'dart:ui';

/// A pressed fern, a copper seed spike and a sprig of opposite leaves.
void paintHufflepuff(Canvas canvas, Size size, Color ink, bool dark) {
  if (size.isEmpty || !size.isFinite) return;

  final aspect = size.width / size.height;
  final openness = ((aspect - 0.62) / 0.85).clamp(0.0, 1.0);
  final scale = math.min(size.width / 365, size.height / (685 + 65 * openness));
  final w = size.width / scale;
  final h = size.height / scale;
  final x = w * (0.97 - 0.25 * openness);
  final y = h * (0.59 + 0.11 * openness);
  final pigments = _Pigments(ink, dark);

  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.scale(scale);
  _fern(canvas, pigments, Offset(x + 94, h + 14), Offset(w * 0.24, h * 0.84), Offset(-12, h * 0.51));
  _spike(canvas, pigments, Offset(x - 48, h + 16), Offset(w * 0.98, h * (0.09 + 0.23 * openness)));

  canvas.translate(x, y);
  final twig = Path()
    ..moveTo(161, h - y + 8)
    ..cubicTo(119, 133, 54, 116, 27, 47)
    ..cubicTo(7, -1, -31, -56, -36, -118);
  _stroke(canvas, twig, pigments.stem, 4.4);
  _stroke(canvas, twig.shift(const Offset(-0.9, 0)), pigments.brass, 1.1);

  // Pressed in pairs. Each pair twists a little further around the twig.
  _leaf(canvas, pigments, const Offset(-31, -90), const Offset(-116, -163), 22, -11);
  _leaf(canvas, pigments, const Offset(-36, -117), const Offset(-16, -204), 19, 10);
  _leaf(canvas, pigments, const Offset(-19, -55), const Offset(56, -144), 33, 20);
  _leaf(canvas, pigments, const Offset(1, -11), const Offset(-177, -87), 45, -22);
  _leaf(canvas, pigments, const Offset(3, -8), const Offset(104, -115), 46, 14);
  _leaf(canvas, pigments, const Offset(28, 48), const Offset(-161, -8), 53, -20);
  _leaf(canvas, pigments, const Offset(31, 53), const Offset(164, -16), 37, 22);
  _leaf(canvas, pigments, const Offset(72, 113), const Offset(-60, 155), 33, -20);
  canvas.restore();
}

class _Pigments {
  _Pigments(Color ink, bool dark)
    : olive = dark ? const Color(0xCB818255) : const Color(0xC7979866),
      green = dark ? const Color(0xF64D5946) : const Color(0xEA70794E),
      umber = dark ? const Color(0xF13D4335) : const Color(0xDF666247),
      stem = Color.lerp(dark ? const Color(0xFF908253) : const Color(0xFF70603D), ink, 0.16)!,
      copper = dark ? const Color(0xEFCA975B) : const Color(0xDD966837),
      brass = dark ? const Color(0xFFEDD39B) : const Color(0xFFE3C58C),
      shadow = dark ? const Color(0x590C100E) : const Color(0x344F452B);

  final Color olive, green, umber, stem, copper, brass, shadow;
}

void _stroke(Canvas c, Path path, Color color, double width) {
  c.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round,
  );
}

void _leaf(Canvas c, _Pigments p, Offset base, Offset tip, double width, double bend) {
  final axis = tip - base;
  final length = axis.distance;
  c.save();
  c.translate(base.dx, base.dy);
  c.rotate(axis.direction);

  // Work in blade coordinates. The curved midrib divides two differently lit planes.
  double rib(double t) => bend * math.sin(t * math.pi) * (0.68 + 0.67 * t) + 0.16 * width * math.sin(2 * math.pi * t);
  double span(double t) => width * math.pow(math.sin(math.pi * t), 0.86) * (1.19 - 0.42 * t);
  final blade = Path()..moveTo(0, 0);
  for (final side in [-1, 1]) {
    for (var i = 1; i <= 13; i++) {
      final t = side < 0 ? i / 13 : 1 - i / 13;
      final before = t + side / 13;
      final mid = (before + t) / 2;
      final fullness = side < 0 ? 1.0 : 0.79;
      blade.quadraticBezierTo(
        length * mid,
        rib(mid) + side * span(mid) * fullness,
        length * t,
        rib(t) + side * span(t) * fullness,
      );
      if (i < 13) blade.relativeLineTo(side * 0.9, -side * 1.3);
    }
  }
  blade.close();
  c.drawPath(blade.shift(const Offset(2, 3)), Paint()..color = p.shadow);
  c.drawPath(
    blade,
    Paint()
      ..shader = Gradient.linear(
        Offset(length * 0.18, -width),
        Offset(length * 0.7, width),
        [p.olive, p.green, p.umber],
        [0, 0.6, 1],
      ),
  );
  c.save();
  c.clipPath(blade);
  final ridge = Path()..moveTo(0, 0);
  for (var i = 1; i <= 24; i++) {
    final t = i / 24;
    ridge.lineTo(length * t, rib(t));
  }
  final fold = Path.from(ridge)
    ..lineTo(length, -width * 2)
    ..lineTo(0, -width * 2)
    ..close();
  c.drawPath(fold, Paint()..color = p.brass.withValues(alpha: 0.14));
  final veins = Path();
  for (var i = 1; i <= 7; i++) {
    for (final side in [-1, 1]) {
      final t = 0.10 * i + side * 0.012;
      final end = t + 0.23 * (1 - t);
      final reach = side < 0 ? -0.96 : 0.74;
      veins.moveTo(length * t, rib(t));
      veins.quadraticBezierTo(
        length * (t + 0.04),
        rib(t) + span(t) * reach * 0.57,
        length * end,
        rib(end) + span(end) * reach,
      );
    }
  }
  _stroke(c, veins, p.brass.withValues(alpha: 0.61), 0.82);
  _stroke(c, ridge, p.copper, 2);
  _stroke(c, ridge.shift(const Offset(0, -0.55)), p.brass, 0.78);
  c.restore();
  c.restore();
}

Offset _quadratic(Offset a, Offset b, Offset c, double t) =>
    Offset.lerp(Offset.lerp(a, b, t)!, Offset.lerp(b, c, t)!, t)!;

void _fern(Canvas c, _Pigments p, Offset base, Offset elbow, Offset tip) {
  final stem = Path()
    ..moveTo(base.dx, base.dy)
    ..quadraticBezierTo(elbow.dx, elbow.dy, tip.dx, tip.dy);
  _stroke(c, stem, p.stem, 3.2);
  _stroke(c, stem, p.copper, 1.4);
  for (var i = 0; i < 18; i++) {
    for (final side in [-1, 1]) {
      final t = 0.08 + i * 0.05 + side * 0.007;
      final root = _quadratic(base, elbow, tip, t);
      final tangent = Offset.lerp(elbow - base, tip - elbow, t)!;
      final length = (37 + 106 * math.sin(math.pi * math.pow(t, 0.69))) * (1 - 0.55 * t);
      c.save();
      c.translate(root.dx, root.dy);
      c.rotate(tangent.direction + side * (1.10 - 0.45 * t));
      c.scale(length / 100, side * length / 100);
      final divisions = 5 + (length / 20).round();
      final pinnae = Path();
      for (var j = 0; j < divisions; j++) {
        final u = j / divisions;
        final x = 92 * u;
        final y = -18 * u * u;
        final width = 3 + 9 * math.sin(math.pi * (0.19 + 0.81 * u));
        for (final edge in [-1, 1]) {
          pinnae.moveTo(x, y);
          pinnae.relativeQuadraticBezierTo(2, edge * width * 0.86, 13 + 4 * u, edge * width - 2);
          pinnae.relativeQuadraticBezierTo(-5, -edge * width * 0.72, -13 - 4 * u, -edge * width + 2);
          pinnae.close();
        }
      }
      final rachis = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(54, 0, 100, -20);
      c.drawPath(pinnae, Paint()..color = Color.lerp(p.green, p.olive, 0.38 + 0.23 * math.sin(i + side.toDouble()))!);
      _stroke(c, rachis, p.stem, 1.9);
      _stroke(c, rachis, p.copper, 0.8);
      c.restore();
    }
  }
}

void _spike(Canvas c, _Pigments p, Offset foot, Offset crown) {
  final bow = Offset(crown.dx - 56, foot.dy * 0.61);
  final stalk = Path()
    ..moveTo(foot.dx, foot.dy)
    ..quadraticBezierTo(bow.dx, bow.dy, crown.dx, crown.dy);
  _stroke(c, stalk, p.stem, 2.9);
  _stroke(c, stalk, p.brass, 0.95);
  for (var i = 0; i < 19; i++) {
    final t = 0.55 + i * 0.024;
    final node = _quadratic(foot, bow, crown, t);
    final tangent = Offset.lerp(bow - foot, crown - bow, t)!;
    final side = i.isEven ? 1 : -1;
    final length = 31 + 15 * math.sin(i / 18 * math.pi) - i * 0.85;
    c.save();
    c.translate(node.dx, node.dy);
    c.rotate(tangent.direction + side * (0.64 - i * 0.017));
    c.scale(length / 40, side * length / 40);
    final husk = Path()
      ..moveTo(0, 0)
      ..cubicTo(10, -8, 23, -6, 39, -2)
      ..cubicTo(27, 0, 16, 10, 0, 0)
      ..close();
    c.drawPath(
      husk,
      Paint()
        ..shader = Gradient.linear(
          const Offset(16, -6),
          const Offset(22, 6),
          [p.brass, p.copper, p.umber],
          [0, 0.48, 1],
        ),
    );
    final awn = Path()
      ..moveTo(4, 0)
      ..quadraticBezierTo(27, 1, 39, -2)
      ..relativeQuadraticBezierTo(9, -1, 18, -5);
    _stroke(c, awn, p.copper, 1.05);
    c.restore();
  }
}
