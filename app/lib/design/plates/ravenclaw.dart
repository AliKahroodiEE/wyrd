import 'dart:math' as math;
import 'dart:ui';

const _rad = math.pi / 180;

/// The observatory plate, in the parent's logical (unmirrored) coordinates.
void paintRavenclaw(Canvas canvas, Size size, Color ink, bool dark) {
  if (size.isEmpty || !size.isFinite) return;
  final w = size.width;
  final h = size.height;
  final blend = ((w / h - .58) / .78).clamp(0.0, 1.0);
  final spread = blend * blend * (3 - 2 * blend);
  final centre = Offset(w * (.99 - .27 * spread), h * (.42 + .27 * spread));
  final radius = math.min(w * (.76 - .46 * spread), h * (.34 + .035 * spread));
  final field = Offset.zero & size;
  final silver = Color.lerp(dark ? const Color(0xffccddf6) : const Color(0xff324c75), ink, .22)!;
  final blue = dark ? const Color(0xff516ea6) : const Color(0xff627ca7);

  canvas.save();
  canvas.clipRect(field);
  canvas.drawRect(
    field,
    Paint()
      ..shader = Gradient.linear(Offset(0, h * .1), Offset(w * .88, h), [
        blue.withValues(alpha: .015),
        blue.withValues(alpha: dark ? .17 : .10),
      ]),
  );
  _horizon(canvas, size, silver, blue, spread, radius);

  // All instrument dimensions below are in units of a 100-unit globe radius.
  canvas.translate(centre.dx, centre.dy);
  canvas.scale(radius / 100);
  _orbit(canvas, silver, front: false);
  _globe(canvas, silver, blue, dark);
  _orbit(canvas, silver, front: true);

  // A detached northern asterism leads the eye down the portrait margin.
  final crown = Path()
    ..addPolygon(const [Offset(-42, -115), Offset(-31, -126), Offset(-19, -122), Offset(-4, -145)], false);
  canvas.drawPath(crown, _pen(silver, .38, .43));
  _star(canvas, const Offset(-42, -115), 1.3, silver);
  _star(canvas, const Offset(-31, -126), 2.2, silver);
  _star(canvas, const Offset(-19, -122), 1.1, silver);
  _star(canvas, const Offset(-4, -145), 3.5, silver);
  canvas.restore();
}

Paint _pen(Color ink, double width, double alpha) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..strokeWidth = width
  ..color = ink.withValues(alpha: alpha);

void _horizon(Canvas c, Size size, Color silver, Color blue, double spread, double radius) {
  final w = size.width;
  final h = size.height;
  final start = Offset(-.08 * w, (.82 - .17 * spread) * h);
  final end = Offset(w * 1.09, h * (.48 + .02 * spread));
  final path = Path()
    ..moveTo(start.dx, start.dy)
    ..cubicTo(w * .29, h * 1.03, w * .59, h * .78, end.dx, end.dy);
  final breadth = radius * .049;
  final ribbon = Path.from(path)
    ..relativeLineTo(0, breadth)
    ..cubicTo(w * .59, h * .78 + breadth, w * .29, h * 1.03 + breadth, start.dx, start.dy + breadth)
    ..close();
  c.drawPath(ribbon, Paint()..color = blue.withValues(alpha: .10));
  c.drawPath(path, _pen(silver, radius * .0046, .55));
  c.drawPath(path.shift(Offset(0, breadth)), _pen(silver, radius * .0027, .41));

  final arc = path.computeMetrics().first;
  final divisions = (arc.length / (radius * .037)).ceil().clamp(1, 240);
  final cuts = Path();
  for (var i = 0; i < divisions; i++) {
    final tick = arc.getTangentForOffset(arc.length * i / divisions);
    if (tick == null) continue;
    final point = tick.position;
    final depth = breadth * (i % 6 == 0 ? .98 : .40);
    cuts.moveTo(point.dx, point.dy);
    cuts.relativeLineTo(-tick.vector.dy * depth, tick.vector.dx * depth);
  }
  c.drawPath(cuts, _pen(silver, radius * .0026, .45));

  // Three survey fixes sit just above the graduated horizon.
  final route = <Offset>[
    Offset(.054 * w, start.dy - .034 * h),
    Offset(.145 * w, start.dy + .016 * h),
    Offset(.24 * w, start.dy - .048 * h),
  ];
  c.drawPath(Path()..addPolygon(route, false), _pen(silver, radius * .003, .39));
  for (final point in route) {
    _star(c, point, radius * .010, silver);
  }
  c.drawCircle(route[1], radius * .023, _pen(silver, radius * .0028, .61));
}

// Project a globe seen from 17 degrees north. Depth selects the visible
// hemisphere so the parallels close around the pole and break at the limb.
({Offset point, double depth}) _project(double lon, double lat) {
  final a = lon * _rad;
  final b = lat * _rad;
  final up = math.sin(b);
  final forward = math.cos(b) * math.cos(a);
  return (
    point: Offset(100 * math.cos(b) * math.sin(a), 100 * (.29237 * forward - .95630 * up)),
    depth: .29237 * up + .95630 * forward,
  );
}

void _gridLine(Path path, double lon, double lat, double dLon, double dLat, int steps) {
  var moving = true;
  for (var i = 0; i <= steps; i++) {
    final p = _project(lon + i * dLon, lat + i * dLat);
    if (p.depth < 0) {
      moving = true;
    } else {
      if (moving) {
        path.moveTo(p.point.dx, p.point.dy);
      } else {
        path.lineTo(p.point.dx, p.point.dy);
      }
      moving = false;
    }
  }
}

void _globe(Canvas c, Color silver, Color blue, bool dark) {
  const limb = Rect.fromLTRB(-100, -100, 100, 100);
  c.save();
  c.rotate(-24 * _rad);
  final lit = dark ? Color.lerp(blue, silver, .18)! : const Color(0xffdae0e4);
  final shade = dark ? const Color(0xff151e35) : const Color(0xff8295b3);
  c.drawOval(
    limb,
    Paint()
      ..shader = Gradient.radial(
        const Offset(-38, -50),
        171,
        [lit, Color.lerp(lit, shade, .52)!, shade],
        const [0, .58, 1],
      ),
  );

  // The sheets of an engraved atlas globe meet at tapered meridian seams.
  for (var lon = -75; lon < 90; lon += 60) {
    final points = <Offset>[];
    double foot(double meridian) => -math.atan(math.cos(meridian * _rad) / math.tan(17 * _rad)) / _rad;
    final left = lon.toDouble();
    final right = left + 30;
    for (var i = 0; i <= 44; i++) {
      points.add(_project(left, 90 + (foot(left) - 90) * i / 44).point);
    }
    for (var i = 1; i <= 16; i++) {
      final meridian = left + 30 * i / 16;
      points.add(_project(meridian, foot(meridian)).point);
    }
    for (var i = 0; i <= 44; i++) {
      points.add(_project(right, foot(right) + (90 - foot(right)) * i / 44).point);
    }
    c.drawPath(Path()..addPolygon(points, true), Paint()..color = silver.withValues(alpha: dark ? .07 : .08));
  }
  final graticule = Path();
  for (var lon = -165; lon <= 180; lon += 30) {
    _gridLine(graticule, lon.toDouble(), -90, 0, 2, 90);
  }
  for (var lat = -60; lat <= 75; lat += 15) {
    _gridLine(graticule, -180, lat.toDouble(), 2, 0, 180);
  }
  c.drawPath(graticule, _pen(silver, .32, .48));
  final ruled = Path();
  _gridLine(ruled, -180, 0, 2, 0, 180);
  _gridLine(ruled, -180, 1.6, 2, 0, 180);
  _gridLine(ruled, 15, -90, 0, 2, 90);
  c.drawPath(ruled, _pen(silver, .53, .70));
  final hatching = Path();
  for (var i = 0; i < 45; i++) {
    final latitude = -51 + i * 1.8;
    _gridLine(hatching, 51 + 6 * math.cos(i / 10), latitude, 1.5, .14, 28);
  }
  c.drawPath(hatching, _pen(silver, .27, .34));

  _constellation(c, silver, const [
    Offset(-59, 26),
    Offset(-42, 40),
    Offset(-25, 36),
    Offset(-12, 51),
    Offset(4, 47),
    Offset(20, 61),
  ], 2);
  _constellation(c, silver, const [
    Offset(-13, -24),
    Offset(-1, -18),
    Offset(12, -23),
    Offset(27, -9),
    Offset(41, -6),
  ], 3);
  c.drawOval(limb, _pen(silver, .92, .80));

  final pivot = _project(0, 90).point;
  c.drawLine(pivot, const Offset(0, -108), _pen(silver, .86, .86));
  c.drawCircle(pivot, 2.4, _pen(silver, .6, .92));
  c.drawCircle(const Offset(0, -108), 1.4, Paint()..color = silver);
  c.restore();
}

void _constellation(Canvas c, Color silver, List<Offset> coordinates, int primary) {
  final stars = [for (final p in coordinates) _project(p.dx, p.dy).point];
  c.drawPath(Path()..addPolygon(stars, false), _pen(silver, .50, .78));
  for (var i = 0; i < stars.length; i++) {
    _star(c, stars[i], i == primary ? 3.1 : (i.isEven ? 1.65 : 1.05), silver);
  }
  c.drawCircle(stars[primary], 4.8, _pen(silver, .30, .72));
}

void _orbit(Canvas c, Color silver, {required bool front}) {
  c.save();
  c.rotate(-21 * _rad);
  if (!front) {
    // Bound the rear rail to the field outside the limb.
    c.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(const Rect.fromLTRB(-176, -106, 176, 106))
        ..addOval(const Rect.fromLTRB(-100, -100, 100, 100)),
    );
  }
  const rail = Rect.fromLTRB(-169, -39, 133, 43);
  final start = front ? 0.0 : math.pi;
  c.drawArc(rail, start, math.pi, false, _pen(silver, front ? 1.18 : .66, front ? .92 : .58));
  c.drawArc(rail.inflate(2.5), start, math.pi, false, _pen(silver, .30, front ? .74 : .39));
  if (front) {
    final cuts = Path();
    for (var i = 1; i < 90; i++) {
      final a = i * math.pi / 90;
      final x = math.cos(a);
      final y = math.sin(a);
      cuts.moveTo(-18 + 151 * x, 2 + 41 * y);
      final depth = i % 5 == 0 ? 2.4 : 1.1;
      cuts.relativeLineTo(depth * x, depth * y);
    }
    c.drawPath(cuts, _pen(silver, .32, .82));
    const bearing = Offset(-169, 2);
    c.drawCircle(bearing, 4.1, _pen(silver, .62, .84));
    _star(c, bearing, 2.5, silver);
  }
  c.restore();
}

void _star(Canvas c, Offset at, double r, Color ink) {
  final star = Path()
    ..moveTo(at.dx, at.dy - r * 1.4)
    ..relativeQuadraticBezierTo(r * .06, r * 1.25, r, r * 1.4)
    ..relativeQuadraticBezierTo(-r * .94, r * .15, -r, r * 1.4)
    ..relativeQuadraticBezierTo(-r * .06, -r * 1.25, -r, -r * 1.4)
    ..relativeQuadraticBezierTo(r * .94, -r * .15, r, -r * 1.4)
    ..close();
  c.drawPath(star, Paint()..color = ink);
}
