import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme_style.dart';
import '../theme_design.dart';
import '../tokens.dart';

/// Static illustrations shared by the theme picker and the character sheet.
/// They use the same drawing coordinates at any display density.
class ThemeArtwork extends StatelessWidget {
  const ThemeArtwork({super.key, required this.preset, this.palette});

  final ThemePreset preset;
  final Palette? palette;

  @override
  Widget build(BuildContext context) {
    final colors = palette ?? context.palette;
    return ExcludeSemantics(
      child: CustomPaint(
        painter: ThemeArtworkPainter(preset: preset, ink: colors.accent, highlight: colors.flame),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// An illustrated plate at the top of the character sheet.
class ThemeBanner extends StatelessWidget {
  const ThemeBanner({super.key, required this.preset, this.portrait});

  final ThemePreset preset;
  final Widget? portrait;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final design = ThemeDesign.of(preset);
    final direction = Directionality.of(context);
    final frame = design.frame(BorderSide(color: p.accent.withValues(alpha: .48)), scale: .8);
    final (height, focus) = switch (design.hero) {
      HeroArrangement.landscape => (128.0, AlignmentDirectional.centerEnd),
      HeroArrangement.folio => (86.0, AlignmentDirectional.centerStart),
      HeroArrangement.citadel => (103.0, AlignmentDirectional.centerEnd),
      _ => (110.0, AlignmentDirectional.center),
    };
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: frame,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.sunken, p.glow, p.accentContainer],
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: frame, textDirection: direction),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: ThemeEngraving(preset: preset, color: p.accent.withValues(alpha: .55)),
              ),
              if (portrait != null)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.sm, AppSpace.xs, AppSpace.sm, AppSpace.xs),
                  child: Row(
                    children: [
                      portrait!,
                      Expanded(child: ThemeArtwork(preset: preset)),
                    ],
                  ),
                )
              else
                Align(
                  alignment: focus,
                  child: FractionallySizedBox(widthFactor: .72, heightFactor: .9, child: ThemeArtwork(preset: preset)),
                ),
            ],
          ),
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
      case ThemePreset.waterTribe:
        circle(89, 30, 13, accent);
        for (var i = 0; i < 3; i++) {
          final y = 51.0 + i * 10;
          path(
            Path()
              ..moveTo(20, y)
              ..cubicTo(40, y - 19, 52, y - 18, 69, y)
              ..cubicTo(86, y + 15, 104, y + 13, 124, y - 4),
            i == 0 ? stroke : accent,
          );
        }
        star(45, 25, 6);
      case ThemePreset.earthKingdom:
        polygon(
          const [Offset(20, 69), Offset(56, 24), Offset(69, 37), Offset(85, 17), Offset(123, 69)],
          closed: true,
          filled: true,
        );
        polygon(const [Offset(40, 69), Offset(50, 56), Offset(66, 56), Offset(74, 44), Offset(95, 44)], paint: accent);
        polygon(const [Offset(63, 69), Offset(72, 59), Offset(89, 59), Offset(96, 51), Offset(109, 51)], paint: accent);
        polygon(const [Offset(79, 26), Offset(85, 32), Offset(91, 26)]);
      case ThemePreset.fireNation:
        final fire = Path()
          ..moveTo(72, 66)
          ..cubicTo(48, 64, 51, 44, 59, 34)
          ..cubicTo(60, 46, 69, 47, 68, 37)
          ..cubicTo(63, 26, 78, 21, 80, 11)
          ..cubicTo(99, 43, 97, 61, 72, 66)
          ..close();
        path(fire, wash);
        path(fire);
        path(
          Path()
            ..moveTo(69, 62)
            ..quadraticBezierTo(63, 53, 78, 42)
            ..quadraticBezierTo(87, 60, 69, 62),
          accent,
        );
        polygon(const [Offset(49, 70), Offset(57, 77), Offset(87, 77), Offset(95, 70)], closed: true);
        star(100, 29, 4);
        star(47, 29, 3);
      case ThemePreset.airNomads:
        for (var i = 0; i < 3; i++) {
          final y = 28.0 + i * 17;
          final end = 101.0 - (i == 1 ? -14 : i * 4);
          path(
            Path()
              ..moveTo(18.0 + i * 8, y + 9)
              ..cubicTo(43, y - 18, 64, y + 18, end, y)
              ..cubicTo(end + 13, y - 8, end + 9, y - 19, end - 2, y - 16),
            i == 1 ? stroke : accent,
          );
        }
      case ThemePreset.shire:
        path(
          Path()
            ..moveTo(19, 65)
            ..quadraticBezierTo(65, 8, 122, 65),
        );
        circle(72, 53, 20, wash);
        circle(72, 53, 20);
        circle(72, 53, 16);
        line(72, 37, 72, 69, accent);
        circle(77, 52, 1.5, accent);
        path(
          Path()
            ..moveTo(18, 72)
            ..quadraticBezierTo(43, 65, 58, 72)
            ..quadraticBezierTo(85, 79, 120, 70),
          accent,
        );
        circle(104, 24, 7, accent);
      case ThemePreset.rivendell:
        polygon(const [Offset(17, 60), Offset(46, 22), Offset(58, 41), Offset(83, 15), Offset(126, 61)], paint: accent);
        path(
          Path()
            ..moveTo(19, 69)
            ..quadraticBezierTo(72, 27, 125, 69)
            ..moveTo(34, 69)
            ..quadraticBezierTo(72, 42, 110, 69),
        );
        for (final x in [41.0, 57.0, 72.0, 87.0, 103.0]) {
          final d = (x - 72).abs() / 40;
          line(x, 49 + 15 * d * d, x, 57 + 13 * d * d);
        }
        path(
          Path()
            ..moveTo(60, 77)
            ..quadraticBezierTo(75, 68, 90, 77),
          accent,
        );
      case ThemePreset.mordor:
        polygon(
          const [Offset(16, 73), Offset(40, 56), Offset(69, 34), Offset(82, 34), Offset(105, 62), Offset(129, 73)],
          closed: true,
          filled: true,
        );
        path(
          Path()
            ..moveTo(70, 35)
            ..lineTo(67, 48)
            ..lineTo(80, 53)
            ..lineTo(72, 70),
          accent,
        );
        path(
          Path()
            ..moveTo(79, 33)
            ..cubicTo(98, 22, 65, 24, 81, 14)
            ..quadraticBezierTo(89, 9, 100, 15),
          accent,
        );
        line(31, 47, 38, 43, accent);
        line(108, 49, 115, 45, accent);
      case ThemePreset.jedi:
        canvas.drawOval(const Rect.fromLTWH(24, 31, 96, 28), accent);
        circle(72, 45, 22, wash);
        circle(72, 45, 22);
        star(72, 45, 14);
        line(58, 59, 86, 31);
        line(58, 31, 86, 59);
        star(114, 22, 4);
      case ThemePreset.sith:
        circle(72, 44, 23, wash);
        circle(72, 44, 23, accent);
        path(
          Path()
            ..moveTo(82, 24)
            ..quadraticBezierTo(56, 43, 82, 64),
        );
        polygon(const [Offset(22, 64), Offset(49, 47), Offset(43, 65)], closed: true, filled: true);
        polygon(const [Offset(122, 64), Offset(95, 47), Offset(101, 65)], closed: true, filled: true);
        line(72, 12, 72, 18, accent);
        line(72, 70, 72, 76, accent);
      case ThemePreset.tatooine:
        circle(53, 31, 13, accent);
        circle(87, 25, 9, accent);
        path(
          Path()
            ..moveTo(15, 63)
            ..cubicTo(56, 38, 62, 65, 94, 53)
            ..quadraticBezierTo(111, 47, 129, 60),
        );
        path(
          Path()
            ..moveTo(15, 74)
            ..cubicTo(43, 60, 59, 76, 76, 68)
            ..quadraticBezierTo(100, 55, 129, 73),
          accent,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(ThemeArtworkPainter old) => old.preset != preset || old.ink != ink || old.highlight != highlight;
}
