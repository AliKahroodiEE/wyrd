import 'dart:math' as math;
import 'dart:ui';

/// Moonlight breaking over a limestone sill and a stand of lake sedges.
void paintSlytherin(Canvas canvas, Size size, Color ink, bool dark) {
  if (size.isEmpty || !size.isFinite) return;
  final aspect = size.width / size.height;
  final portrait = ((1.35 - aspect) / .8).clamp(0.0, 1.0);
  final unit = math.min(size.height / 560, size.width / (900 - 420 * portrait));
  final x = size.width * (.72 - .055 * portrait);
  final y = size.height * (.70 - .15 * portrait);
  final left = -x / unit;
  final right = (size.width - x) / unit;
  final bottom = (size.height - y) / unit;

  final jade = dark ? const Color(0xff47a987) : const Color(0xff548b76);
  final deep = dark ? const Color(0xff082a29) : const Color(0xff244f48);
  final stone = dark ? const Color(0xff305650) : const Color(0xff758a79);
  final silver = Color.lerp(dark ? const Color(0xffd1f5df) : const Color(0xfff0edd7), ink, .13)!;
  final etching = Color.lerp(dark ? silver : deep, ink, .22)!;
  final brush = Paint();

  void fill(Path path, Color color, double opacity) {
    canvas.drawPath(path, brush..color = color.withValues(alpha: opacity));
  }

  void rule(Path path, Color color, double opacity, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.translate(x, y);
  canvas.scale(unit);

  // Distant water barely stains the paper. Its upper shore recedes behind the reeds.
  final water = Path()
    ..moveTo(left, 24)
    ..cubicTo(left * .68, 33, left * .49, -43, -122, -56)
    ..cubicTo(-22, -65, 48, -54, right, -105)
    ..lineTo(right, bottom)
    ..lineTo(left, bottom)
    ..close();
  canvas.drawPath(
    water,
    Paint()
      ..shader = Gradient.linear(
        const Offset(0, -95),
        Offset(0, bottom),
        [
          jade.withValues(alpha: .06),
          jade.withValues(alpha: dark ? .46 : .36),
          deep.withValues(alpha: dark ? .76 : .29),
        ],
        const [0, .62, 1],
      ),
  );

  // Mineral green pools beneath the reflection, feathering into the shallows.
  canvas.drawPath(
    water,
    Paint()
      ..shader = Gradient.radial(const Offset(-8, -31), 210, [
        jade.withValues(alpha: dark ? .25 : .49),
        jade.withValues(alpha: 0),
      ]),
  );
  final hollow = Path()
    ..moveTo(left, bottom * .43)
    ..cubicTo(left * .72, bottom * .39, left * .68, bottom * .88, left * .30, bottom * .66)
    ..cubicTo(-84, bottom * .60, 24, 90, right, 91)
    ..quadraticBezierTo(24, 103, left * .28, bottom * .78)
    ..cubicTo(left * .58, bottom * .98, left * .82, bottom * .57, left, bottom * .65)
    ..close();
  fill(hollow, deep, dark ? .28 : .12);

  // A drowned shelf runs in from the opposite bank. Only its lip catches light.
  final lip = Path()
    ..moveTo(left - 2, -16)
    ..cubicTo(left * .78, -23, left * .65, 49, left * .43, 44)
    ..cubicTo(left * .29, 43, -126, 14, -62, 21)
    ..cubicTo(-121, 23, -160, 53, left * .42, 62)
    ..cubicTo(left * .67, 77, left * .82, 13, left - 2, 22)
    ..close();
  fill(lip, jade, dark ? .34 : .25);
  final current = Path()
    ..moveTo(left - 2, 9)
    ..cubicTo(left * .79, -1, left * .66, 66, left * .43, 54)
    ..cubicTo(left * .28, 46, -106, 14, -56, 21)
    ..cubicTo(5, 31, -45, 56, -95, 66)
    ..cubicTo(-132, 74, -132, 80, -115, 80);
  rule(current, dark ? silver : deep, dark ? .56 : .44, 1.45);

  // One broken column of light. Each terrace doubles back along a wave trough.
  final light = Path()
    ..moveTo(19, -77)
    ..quadraticBezierTo(62, -85, 110, -83)
    ..lineTo(63, -70)
    ..quadraticBezierTo(38, -66, 96, -66)
    ..cubicTo(103, -63, 59, -54, 17, -49)
    ..quadraticBezierTo(1, -44, 71, -46)
    ..cubicTo(87, -43, 24, -31, -20, -27)
    ..quadraticBezierTo(-36, -22, 52, -24)
    ..cubicTo(86, -20, 22, -6, -39, 0)
    ..quadraticBezierTo(-65, 5, 22, 1)
    ..cubicTo(58, 1, -2, 16, -75, 21)
    ..quadraticBezierTo(-124, 23, -142, 32)
    ..cubicTo(-157, 28, -125, 15, -76, 9)
    ..quadraticBezierTo(-52, 3, -105, 7)
    ..cubicTo(-127, 6, -82, -9, -29, -16)
    ..quadraticBezierTo(-18, -20, -72, -17)
    ..cubicTo(-91, -19, -42, -34, 4, -39)
    ..quadraticBezierTo(22, -45, -27, -40)
    ..cubicTo(-44, -43, 3, -56, 43, -60)
    ..quadraticBezierTo(57, -65, 14, -61)
    ..quadraticBezierTo(-11, -61, 52, -75)
    ..close();
  canvas.drawPath(
    light,
    Paint()
      ..shader = Gradient.linear(
        const Offset(35, -80),
        const Offset(40, 30),
        [silver.withValues(alpha: .20), silver.withValues(alpha: dark ? .77 : .92), jade.withValues(alpha: .19)],
        const [0, .62, 1],
      ),
  );

  // Thin lenticular flashes shed from the main reflection.
  for (final (sx, sy, span, rise) in const [
    (65.0, -90.0, 39.0, 2.0),
    (9.0, -72.0, 53.0, 2.3),
    (-21.0, -53.0, 46.0, 2.3),
    (-61.0, -33.0, 76.0, 4.5),
    (-94.0, -11.0, 102.0, 5.5),
    (-154.0, 14.0, 64.0, 3.5),
    (-128.0, 39.0, 84.0, 4.0),
    (-59.0, 31.0, 36.0, 2.0),
    (-176.0, 65.0, 70.0, 3.0),
  ]) {
    fill(
      Path()
        ..moveTo(sx, sy)
        ..quadraticBezierTo(sx + span * .42, sy - rise * 1.55, sx + span, sy - rise)
        ..quadraticBezierTo(sx + span * .31, sy + 2, sx, sy),
      silver,
      .74,
    );
  }

  // Fractured bedding planes on the near bank, with seams following the fold.
  final bank = Path()
    ..moveTo(-47, 85)
    ..lineTo(-20, 64)
    ..lineTo(27, 53)
    ..lineTo(71, 17)
    ..lineTo(102, 12)
    ..lineTo(143, -21)
    ..lineTo(right + 2, -55)
    ..lineTo(right + 2, 95)
    ..lineTo(97, 82)
    ..lineTo(44, 88)
    ..lineTo(-9, 81)
    ..close();
  fill(bank, deep, dark ? .87 : .62);
  fill(
    Path()
      ..moveTo(-47, 85)
      ..lineTo(-19, 64)
      ..lineTo(27, 53)
      ..lineTo(71, 17)
      ..lineTo(102, 12)
      ..lineTo(64, 36)
      ..lineTo(39, 61)
      ..lineTo(3, 67)
      ..close(),
    stone,
    .87,
  );
  fill(
    Path()
      ..moveTo(56, 63)
      ..lineTo(99, 30)
      ..lineTo(143, -21)
      ..lineTo(right + 2, -55)
      ..lineTo(right + 2, -39)
      ..lineTo(151, -10)
      ..lineTo(115, 33)
      ..close(),
    jade,
    .35,
  );
  for (var i = 0; i < 7; i++) {
    final d = i * 2.55;
    rule(
      Path()
        ..moveTo(-18 + d * 1.8, 72 + d * .39)
        ..quadraticBezierTo(37 + d, 67 + d * .23, 52 + d, 47 + d * .56)
        ..lineTo(86 + d * 1.55, 23 + d * .64),
      etching,
      i.isEven ? .37 : .19,
      .85,
    );
  }

  canvas.save();
  canvas.translate(107, 17);
  // A common root with unequal blades. In a tall crop the culms reach up
  // the outer margin, leaving the writing area open.
  final reach = 1 + portrait * math.min(.95, size.height / unit / 1050);
  canvas.scale(1, reach);
  for (final (root, tip, high, bow, width) in const [
    (-24.0, -78.0, -69.0, -14.0, 5.0),
    (-18.0, -66.0, -123.0, -9.0, 4.2),
    (-9.0, -36.0, -161.0, -20.0, 4.0),
    (-5.0, 11.0, -146.0, -17.0, 5.4),
    (1.0, 57.0, -120.0, 1.0, 5.0),
    (8.0, 80.0, -91.0, 9.0, 4.7),
    (15.0, 68.0, -55.0, 12.0, 4.0),
  ]) {
    final knee = root + bow;
    final blade = Path()
      ..moveTo(root, 0)
      ..quadraticBezierTo(knee, high * .62, tip, high)
      ..quadraticBezierTo(knee + width * 2, high * .57, root + width, 0)
      ..close();
    fill(blade, dark ? jade : deep, .80);
    rule(
      Path()
        ..moveTo(root + width * .45, -2)
        ..quadraticBezierTo(knee + width, high * .59, tip, high),
      dark ? silver : stone,
      .70,
      .75,
    );
  }

  // Drooping sedge spikelets, attached alternately to each wiry rachis.
  for (final (root, lean, height) in const [(-14.0, -49.0, 141.0), (1.0, 29.0, 189.0), (10.0, 50.0, 149.0)]) {
    final stem = Path()
      ..moveTo(root, 0)
      ..quadraticBezierTo(root + lean * .13, -height * .67, root + lean, -height);
    rule(stem, etching, .82, 1.35);
    for (var i = 0; i < 5; i++) {
      final t = .75 + i * .055;
      final ax = root + lean * (.26 * (1 - t) * t + t * t);
      final ay = -height * (1.34 * (1 - t) * t + t * t);
      final spread = (i.isEven ? -1 : 1) * (10.0 - i);
      final length = 18.0 - i * 2;
      fill(
        Path()
          ..moveTo(ax, ay)
          ..quadraticBezierTo(ax + spread, ay - 4, ax + spread, ay + length)
          ..quadraticBezierTo(ax + spread * .40, ay + length * .78, ax, ay),
        etching,
        .83,
      );
    }
  }
  canvas.restore();
  // The culms disappear into a fissure with a narrow, uneven mineral lip.
  fill(
    Path()
      ..moveTo(62, 34)
      ..quadraticBezierTo(84, 19, 92, 17)
      ..lineTo(98, 14)
      ..lineTo(107, 16)
      ..lineTo(119, 12)
      ..lineTo(131, 13)
      ..lineTo(148, 6)
      ..quadraticBezierTo(131, 24, 103, 23)
      ..close(),
    stone,
    .94,
  );
  rule(
    Path()
      ..moveTo(81, 24)
      ..lineTo(98, 15)
      ..lineTo(106, 17)
      ..lineTo(120, 13),
    silver,
    .55,
    1.0,
  );
  canvas.restore();
}
