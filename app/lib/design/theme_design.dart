import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme_style.dart';

enum HeroArrangement { standard, crest, landscape, folio, citadel }

/// Shapes, panel ornament, and layout are separate from a preset's palette.
class ThemeDesign {
  const ThemeDesign({
    this.startTop = 18,
    this.endTop = 18,
    this.startBottom = 18,
    this.endBottom = 18,
    this.bevel = false,
    this.hero = HeroArrangement.standard,
    this.preset,
  });

  final double startTop;
  final double endTop;
  final double startBottom;
  final double endBottom;
  final bool bevel;
  final HeroArrangement hero;
  final ThemePreset? preset;

  static ThemeDesign of(ThemePreset? preset) => switch (preset) {
    null => const ThemeDesign(),
    ThemePreset.gryffindor => ThemeDesign(
      preset: preset,
      startTop: 4,
      endTop: 4,
      startBottom: 15,
      endBottom: 15,
      hero: HeroArrangement.crest,
    ),
    ThemePreset.slytherin => ThemeDesign(
      preset: preset,
      startTop: 30,
      endTop: 7,
      startBottom: 7,
      endBottom: 30,
      hero: HeroArrangement.citadel,
    ),
    ThemePreset.ravenclaw => ThemeDesign(
      preset: preset,
      startTop: 9,
      endTop: 9,
      startBottom: 4,
      endBottom: 4,
      bevel: true,
      hero: HeroArrangement.crest,
    ),
    ThemePreset.hufflepuff => ThemeDesign(
      preset: preset,
      startTop: 19,
      endTop: 19,
      startBottom: 19,
      endBottom: 19,
      bevel: true,
      hero: HeroArrangement.folio,
    ),
    ThemePreset.waterTribe => ThemeDesign(
      preset: preset,
      startTop: 27,
      endTop: 27,
      startBottom: 10,
      endBottom: 10,
      hero: HeroArrangement.landscape,
    ),
    ThemePreset.earthKingdom => ThemeDesign(
      preset: preset,
      startTop: 3,
      endTop: 19,
      startBottom: 19,
      endBottom: 3,
      bevel: true,
      hero: HeroArrangement.folio,
    ),
    ThemePreset.fireNation => ThemeDesign(
      preset: preset,
      startTop: 8,
      endTop: 8,
      startBottom: 24,
      endBottom: 8,
      bevel: true,
      hero: HeroArrangement.citadel,
    ),
    ThemePreset.airNomads => ThemeDesign(
      preset: preset,
      startTop: 13,
      endTop: 38,
      startBottom: 38,
      endBottom: 13,
      hero: HeroArrangement.folio,
    ),
    ThemePreset.shire => ThemeDesign(
      preset: preset,
      startTop: 36,
      endTop: 36,
      startBottom: 16,
      endBottom: 16,
      hero: HeroArrangement.landscape,
    ),
    ThemePreset.rivendell => ThemeDesign(
      preset: preset,
      startTop: 26,
      endTop: 26,
      startBottom: 6,
      endBottom: 6,
      bevel: true,
      hero: HeroArrangement.landscape,
    ),
    ThemePreset.mordor => ThemeDesign(
      preset: preset,
      startTop: 22,
      endTop: 4,
      startBottom: 4,
      endBottom: 22,
      bevel: true,
      hero: HeroArrangement.citadel,
    ),
    ThemePreset.jedi => ThemeDesign(
      preset: preset,
      startTop: 14,
      endTop: 14,
      startBottom: 14,
      endBottom: 14,
      bevel: true,
      hero: HeroArrangement.crest,
    ),
    ThemePreset.sith => ThemeDesign(
      preset: preset,
      startTop: 2,
      endTop: 28,
      startBottom: 2,
      endBottom: 28,
      bevel: true,
      hero: HeroArrangement.citadel,
    ),
    ThemePreset.tatooine => ThemeDesign(
      preset: preset,
      startTop: 8,
      endTop: 29,
      startBottom: 8,
      endBottom: 29,
      hero: HeroArrangement.landscape,
    ),
  };

  OutlinedBorder frame(BorderSide side, {double scale = 1}) {
    final corners = BorderRadiusDirectional.only(
      topStart: Radius.circular(startTop * scale),
      topEnd: Radius.circular(endTop * scale),
      bottomStart: Radius.circular(startBottom * scale),
      bottomEnd: Radius.circular(endBottom * scale),
    );
    return bevel
        ? BeveledRectangleBorder(borderRadius: corners, side: side)
        : RoundedRectangleBorder(borderRadius: corners, side: side);
  }
}

/// Fine engraving at the perimeter of a surface. The center is left clear
/// for labels and controls.
class ThemeEngraving extends CustomPainter {
  const ThemeEngraving({required this.preset, required this.color});

  final ThemePreset preset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 90 || size.height < 30) return;
    final w = size.width;
    final h = size.height;
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.25
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(double x1, double y1, double x2, double y2) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), pen);
    void track(List<Offset> points) => canvas.drawPath(Path()..addPolygon(points, false), pen);
    void curve(Path path) => canvas.drawPath(path, pen);
    void arc(double x, double y, double radius, double start, double sweep) =>
        canvas.drawArc(Rect.fromCircle(center: Offset(x, y), radius: radius), start, sweep, false, pen);

    switch (preset) {
      case ThemePreset.gryffindor:
        line(18, 6, w - 18, 6);
        for (var i = 0; i < 4; i++) {
          final x = w / 2 - 14 + i * 8;
          track([Offset(x, 6), Offset(x, 10), Offset(x + 4, 10), Offset(x + 4, 6)]);
        }
      case ThemePreset.slytherin:
        curve(
          Path()
            ..moveTo(9, h * 0.30)
            ..cubicTo(3, h * 0.43, 15, h * 0.56, 7, h * 0.72),
        );
        curve(
          Path()
            ..moveTo(w - 9, h * 0.30)
            ..cubicTo(w - 3, h * 0.43, w - 15, h * 0.56, w - 7, h * 0.72),
        );
      case ThemePreset.ravenclaw:
        for (var i = 0; i < 3; i++) {
          final y = 7.0 + i * 3;
          line(16 + i * 4.0, y, 37 + i * 4.0, y);
          line(w - 37 - i * 4.0, y, w - 16 - i * 4.0, y);
        }
      case ThemePreset.hufflepuff:
        for (final center in [Offset(w * 0.5 - 9, 8), Offset(w * 0.5, 8), Offset(w * 0.5 + 9, 8)]) {
          final hex = [
            for (var i = 0; i <= 6; i++) center + Offset(math.cos(i * math.pi / 3), math.sin(i * math.pi / 3)) * 4,
          ];
          track(hex);
        }
      case ThemePreset.waterTribe:
        for (final y in [h - 9, h - 5]) {
          curve(
            Path()
              ..moveTo(w * .22, y)
              ..quadraticBezierTo(w * .36, y - 5, w * .5, y)
              ..quadraticBezierTo(w * .64, y + 5, w * .78, y),
          );
        }
      case ThemePreset.earthKingdom:
        track([
          const Offset(12, 19),
          const Offset(12, 12),
          const Offset(20, 12),
          const Offset(20, 6),
          const Offset(38, 6),
        ]);
        track([
          Offset(w - 12, h - 19),
          Offset(w - 12, h - 12),
          Offset(w - 20, h - 12),
          Offset(w - 20, h - 6),
          Offset(w - 38, h - 6),
        ]);
      case ThemePreset.fireNation:
        final center = w / 2;
        for (var i = -1; i <= 1; i++) {
          final x = center + i * 11;
          track([Offset(x - 4, 5), Offset(x, 11), Offset(x + 4, 5)]);
        }
        line(center - 28, 5, center + 28, 5);
      case ThemePreset.airNomads:
        curve(
          Path()
            ..moveTo(18, h - 10)
            ..cubicTo(26, h - 17, 40, h - 2, 53, h - 9),
        );
        curve(
          Path()
            ..moveTo(w - 18, 10)
            ..cubicTo(w - 26, 17, w - 40, 2, w - 53, 9),
        );
      case ThemePreset.shire:
        arc(25, 14, 11, math.pi, math.pi);
        arc(w - 25, 14, 11, math.pi, math.pi);
        line(37, 6, w - 37, 6);
      case ThemePreset.rivendell:
        final x = w / 2;
        track([Offset(x - 30, 8), Offset(x - 9, 8), Offset(x, 4), Offset(x + 9, 8), Offset(x + 30, 8)]);
        arc(x, h - 3, 19, math.pi + .4, math.pi - .8);
      case ThemePreset.mordor:
        final x = w / 2;
        track([
          Offset(x - 40, h - 6),
          Offset(x - 16, h - 6),
          Offset(x - 9, h - 11),
          Offset(x - 2, h - 6),
          Offset(x + 9, h - 13),
          Offset(x + 15, h - 6),
          Offset(x + 40, h - 6),
        ]);
      case ThemePreset.jedi:
        line(18, 7, w * .40, 7);
        line(w * .60, 7, w - 18, 7);
        arc(w / 2, 8, 4, 0, math.pi * 2);
      case ThemePreset.sith:
        for (var i = 0; i < 3; i++) {
          final offset = i * 5.0;
          line(9 + offset, h - 6, 17 + offset, h - 13);
          line(w - 9 - offset, 13, w - 17 - offset, 6);
        }
      case ThemePreset.tatooine:
        final x = w / 2;
        arc(x - 5, 8, 4, math.pi, math.pi);
        arc(x + 6, 7, 3, math.pi, math.pi);
        line(x - 26, 8, x + 26, 8);
    }
  }

  @override
  bool shouldRepaint(ThemeEngraving old) => old.preset != preset || old.color != color;
}
