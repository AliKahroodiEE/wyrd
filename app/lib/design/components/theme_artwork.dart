import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme_design.dart';
import '../theme_style.dart';
import '../tokens.dart';
import 'hogwarts_artwork.dart';

/// A still sample of the same marginal illustration used on the app canvas.
class ThemeArtwork extends StatelessWidget {
  const ThemeArtwork({super.key, required this.preset, this.palette});

  final ThemePreset preset;
  final Palette? palette;

  @override
  Widget build(BuildContext context) {
    final colors = palette ?? context.palette;
    return ExcludeSemantics(
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: ThemeDesign.of(preset).frame(BorderSide.none, scale: .45),
          textDirection: Directionality.of(context),
        ),
        child: CustomPaint(
          painter: MarginIllustration(preset: preset, ink: colors.metal.withValues(alpha: .42)),
          child: Center(child: HogwartsCrest(house: HogwartsHouse.forPreset(preset)!, height: 54)),
        ),
      ),
    );
  }
}

/// An off-centre fragment of a larger drawing. The parent clips it at the
/// page edge, like a marginal illustration continuing beyond a printed leaf.
class MarginIllustration extends CustomPainter {
  const MarginIllustration({required this.preset, required this.ink});

  final ThemePreset? preset;
  final Color ink;

  @override
  void paint(Canvas c, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width, size.height) / 200;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(scale);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = .65
      ..color = ink;
    final solid = Paint()..color = ink;
    const tau = 2 * math.pi;
    Offset polar(double r, double a) => Offset(r * math.cos(a), r * math.sin(a));
    void arc(double r, double start, double sweep) =>
        c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r), start, sweep, false, pen);
    void glint(Offset at, double radius) {
      c.drawPath(
        Path()..addPolygon([
          at + Offset(0, -radius),
          at + Offset(radius * .34, -.18 * radius),
          at + Offset(radius * .75, 0),
          at + Offset(radius * .24, radius * .22),
          at + Offset(0, radius),
          at + Offset(-radius * .24, radius * .22),
          at + Offset(-radius * .75, 0),
          at + Offset(-radius * .34, -.18 * radius),
        ], true),
        solid,
      );
    }

    switch (preset) {
      case null:
        // Divisions on the copper limb of an astrolabe.
        for (final r in [56.0, 59.0, 72.0, 85.0, 87.0]) {
          arc(r, .16, tau - .34);
        }
        for (var i = 0; i < 72; i++) {
          final a = i * tau / 72;
          c.drawLine(polar(i % 6 == 0 ? 62 : 69, a), polar(72, a), pen);
          if (i % 12 == 0) glint(polar(78, a), 2.6);
        }
        c.drawLine(polar(90, 2.46), polar(90, 2.46 - math.pi), pen);
      case ThemePreset.gryffindor:
        // Gilt threads break into sparks as they rise off a crimson pennant.
        for (var i = 0; i < 8; i++) {
          final x = i * 3.2;
          c.drawPath(
            Path()
              ..moveTo(-82 + x, 100)
              ..cubicTo(55 + x, 31, -28 - x * .4, 17, 23 + x, -28)
              ..quadraticBezierTo(50 + x, -53, 43 + x * .5, -81),
            pen,
          );
        }
        for (var i = 0; i < 15; i++) {
          final y = 73.0 - i * 11;
          glint(Offset(-28 + i * 5 + 22 * math.sin(i * 2.2), y), i % 4 == 0 ? 3 : 1.4);
        }
      case ThemePreset.slytherin:
        // Interleaved surface ripples, with slivers of reflected silver.
        c.rotate(-.34);
        for (var i = 0; i < 8; i++) {
          final y = -68.0 + 17 * i;
          final path = Path()
            ..moveTo(-110, y + 22)
            ..cubicTo(-43, y - 31, -9, y + 39, 48, y + 5)
            ..quadraticBezierTo(80, y - 12, 112, y + 2);
          c.drawPath(path, pen);
          if (i.isEven) c.drawPath(path.shift(const Offset(0, 3)), pen);
        }
      case ThemePreset.ravenclaw:
        arc(67, .3, 4.4);
        arc(91, 1.2, 3.9);
        const stars = [
          Offset(-82, -15),
          Offset(-47, -41),
          Offset(-16, -20),
          Offset(21, -53),
          Offset(57, -31),
          Offset(41, 15),
          Offset(7, 36),
        ];
        c.drawPath(Path()..addPolygon(stars, false), pen);
        for (var i = 0; i < stars.length; i++) {
          glint(stars[i], i.isEven ? 3.7 : 2.1);
          if (i % 3 == 0) c.drawCircle(stars[i], 5.8, pen);
        }
        for (var i = 0; i < 30; i++) {
          c.drawCircle(polar(18 + 75 * ((i * .618) % 1), i * 2.4), i % 4 == 0 ? 1 : .45, solid);
        }
      case ThemePreset.hufflepuff:
        // Two pressed fronds. Each leaf is a tapered pair of ink contours.
        for (final angle in [-.42, .22]) {
          c.save();
          c.rotate(angle);
          c.drawPath(
            Path()
              ..moveTo(-24, 103)
              ..quadraticBezierTo(20, 19, 12, -86),
            pen,
          );
          for (var i = 0; i < 8; i++) {
            final y = 68.0 - i * 18;
            final root = Offset(12 - math.pow((y + 67) / 140, 2) * 22, y);
            final span = 22.0 - i * 1.4;
            for (final side in [-1, 1]) {
              final tip = root + Offset(side * span, -span * 1.16);
              c.drawPath(
                Path()
                  ..moveTo(root.dx, root.dy)
                  ..quadraticBezierTo(tip.dx, root.dy - 5, tip.dx, tip.dy)
                  ..quadraticBezierTo(root.dx + side * 4, tip.dy + 5, root.dx, root.dy),
                pen,
              );
            }
          }
          c.restore();
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(MarginIllustration old) => old.ink != ink || old.preset != preset;
}
