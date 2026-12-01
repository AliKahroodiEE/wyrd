import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme_design.dart';
import '../theme_style.dart';
import '../tokens.dart';
import 'hogwarts_artwork.dart';

/// Static illustrations shared by the theme picker and the character sheet.
/// They use the same drawing coordinates at any display density.
class ThemeArtwork extends StatelessWidget {
  const ThemeArtwork({super.key, required this.preset, this.palette});

  final ThemePreset preset;
  final Palette? palette;

  @override
  Widget build(BuildContext context) {
    final colors = palette ?? context.palette;
    final house = HogwartsHouse.forPreset(preset)!;
    return ExcludeSemantics(
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: ThemeDesign.of(preset).frame(BorderSide.none, scale: .45),
          textDirection: Directionality.of(context),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            HogwartsRoom(house: house),
            ColoredBox(color: colors.canvas.withValues(alpha: colors.isDark ? .12 : .39)),
            Center(child: HogwartsCrest(house: house, height: 54)),
          ],
        ),
      ),
    );
  }
}

/// Original line illustrations. Their silhouettes distinguish presets even
/// when painted in the same two colors.
class ThemeArtworkPainter extends CustomPainter {
  const ThemeArtworkPainter({required this.preset, required this.ink, required this.highlight});

  final ThemePreset preset;
  final Color ink;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final scale = math.min(size.width / 144, size.height / 90);
    canvas.save();
    canvas.translate((size.width - 144 * scale) / 2, (size.height - 90 * scale) / 2);
    canvas.scale(scale);

    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final accent = Paint()
      ..color = highlight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final wash = Paint()..color = ink.withValues(alpha: ink.a * 0.16);

    void line(double x1, double y1, double x2, double y2, [Paint? paint]) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint ?? stroke);
    void circle(double x, double y, double radius, [Paint? paint]) =>
        canvas.drawCircle(Offset(x, y), radius, paint ?? stroke);
    void path(Path path, [Paint? paint]) => canvas.drawPath(path, paint ?? stroke);
    void polygon(List<Offset> points, {bool closed = false, bool filled = false, Paint? paint}) {
      final shape = Path()..addPolygon(points, closed);
      if (filled) path(shape, wash);
      path(shape, paint);
    }

    void star(double x, double y, double radius) {
      line(x - radius, y, x + radius, y, accent);
      line(x, y - radius, x, y + radius, accent);
    }

    switch (preset) {
      case ThemePreset.gryffindor:
        polygon(
          const [
            Offset(28, 72),
            Offset(28, 39),
            Offset(36, 39),
            Offset(36, 46),
            Offset(44, 46),
            Offset(44, 39),
            Offset(53, 39),
            Offset(53, 54),
            Offset(60, 54),
            Offset(60, 32),
            Offset(67, 32),
            Offset(67, 39),
            Offset(77, 39),
            Offset(77, 32),
            Offset(84, 32),
            Offset(84, 54),
            Offset(91, 54),
            Offset(91, 39),
            Offset(100, 39),
            Offset(100, 46),
            Offset(108, 46),
            Offset(108, 39),
            Offset(116, 39),
            Offset(116, 72),
          ],
          closed: true,
          filled: true,
        );
        path(
          Path()
            ..moveTo(64, 72)
            ..lineTo(64, 61)
            ..quadraticBezierTo(72, 51, 80, 61)
            ..lineTo(80, 72),
        );
        line(72, 11, 72, 32, accent);
        polygon(
          const [Offset(72, 12), Offset(96, 13), Offset(88, 19), Offset(96, 24), Offset(72, 23)],
          closed: true,
          paint: accent,
        );
        star(40, 25, 4);
        star(107, 27, 4);
      case ThemePreset.slytherin:
        final serpent = Path()
          ..moveTo(41, 67)
          ..cubicTo(56, 80, 108, 78, 108, 60)
          ..cubicTo(108, 43, 39, 73, 37, 48)
          ..cubicTo(34, 27, 96, 54, 98, 33)
          ..cubicTo(100, 20, 78, 16, 64, 24);
        path(serpent, stroke..strokeWidth = 5);
        path(serpent, accent..strokeWidth = 1.2);
        polygon(const [Offset(64, 24), Offset(48, 23), Offset(57, 33), Offset(69, 28)], closed: true);
        circle(58, 26, 1, accent);
        polygon(
          const [Offset(119, 34), Offset(124, 41), Offset(119, 48), Offset(114, 41)],
          closed: true,
          paint: accent,
        );
      case ThemePreset.ravenclaw:
        final feather = Path()
          ..moveTo(40, 72)
          ..cubicTo(31, 37, 68, 12, 110, 13)
          ..cubicTo(105, 39, 86, 61, 52, 68)
          ..close();
        path(feather, wash);
        path(feather);
        line(34, 78, 100, 20, accent);
        for (var i = 0; i < 4; i++) {
          final x = 50.0 + i * 10;
          final y = 64.0 - i * 9;
          line(x, y, x - 2, y - 19);
          line(x, y, x + 16, y + 2);
        }
        star(31, 29, 5);
        star(113, 56, 5);
      case ThemePreset.hufflepuff:
        for (final center in const [Offset(60, 33), Offset(82, 33), Offset(71, 52)]) {
          final vertices = List.generate(6, (i) {
            final angle = (i * 60 + 30) * math.pi / 180;
            return center + Offset(math.cos(angle), math.sin(angle)) * 12;
          });
          polygon(vertices, closed: true, filled: true);
        }
        for (final direction in [-1, 1]) {
          final x = 72.0 + direction * 30;
          path(
            Path()
              ..moveTo(x, 71)
              ..quadraticBezierTo(x + direction * 15, 57, x + direction * 16, 37),
            accent,
          );
          for (var i = 0; i < 3; i++) {
            final y = 49.0 + i * 7;
            line(x + direction * (14 - i * 3), y, x + direction * (20 - i * 3), y - 9, accent);
          }
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ThemeArtworkPainter old) => old.preset != preset || old.ink != ink || old.highlight != highlight;
}
