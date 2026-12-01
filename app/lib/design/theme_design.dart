import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'components/hogwarts_artwork.dart';
import 'theme_style.dart';
import 'tokens.dart';

extension FantasyMetal on Palette {
  Color get metal {
    final house = HogwartsHouse.forPreset(preset);
    return isDark ? house?.lightTrim ?? const Color(0xFFCC9A67) : house?.darkTrim ?? const Color(0xFF82583A);
  }
}

/// Shapes, panel ornament, and layout are separate from a preset's palette.
class ThemeDesign {
  const ThemeDesign({
    this.startTop = 12,
    this.endTop = 12,
    this.startBottom = 12,
    this.endBottom = 12,
    this.bevel = true,
  });

  final double startTop;
  final double endTop;
  final double startBottom;
  final double endBottom;
  final bool bevel;

  static ThemeDesign of(ThemePreset? preset) => switch (preset) {
    null => const ThemeDesign(),
    ThemePreset.gryffindor => const ThemeDesign(startTop: 4, endTop: 4, startBottom: 15, endBottom: 15, bevel: false),
    ThemePreset.slytherin => const ThemeDesign(startTop: 30, endTop: 7, startBottom: 7, endBottom: 30, bevel: false),
    ThemePreset.ravenclaw => const ThemeDesign(startTop: 9, endTop: 9, startBottom: 4, endBottom: 4),
    ThemePreset.hufflepuff => const ThemeDesign(startTop: 12, endTop: 12, startBottom: 8, endBottom: 8, bevel: false),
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

  final ThemePreset? preset;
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
    void diamond(double x, double y, double radius) => track([
      Offset(x, y - radius),
      Offset(x + radius, y),
      Offset(x, y + radius),
      Offset(x - radius, y),
      Offset(x, y - radius),
    ]);

    for (final x in [25.0, w - 25]) {
      for (final y in [6.0, h - 6]) {
        canvas.drawCircle(Offset(x, y), 1.65, pen);
      }
    }
    line(32, 6, w - 32, 6);
    line(32, h - 6, w - 32, h - 6);

    switch (preset) {
      case null:
        // Copper book corners with a leaf curling around the pin.
        for (final x in [0.0, w]) {
          for (final y in [0.0, h]) {
            canvas.save();
            canvas.translate(x, y);
            canvas.scale(x == 0 ? 1 : -1, y == 0 ? 1 : -1);
            track(const [Offset(5, 23), Offset(5, 15), Offset(15, 5), Offset(20, 5)]);
            curve(
              Path()
                ..moveTo(10, 21)
                ..quadraticBezierTo(9, 11, 20, 10)
                ..quadraticBezierTo(17, 17, 12, 17),
            );
            canvas.restore();
          }
        }
        diamond(w / 2, 7, 3.5);
        diamond(w / 2, h - 7, 3.5);
      case ThemePreset.gryffindor:
        for (var x = 33.0; x < w - 33; x += 8) {
          line(x, 10, x + 3, 10);
          line(x, h - 10, x + 3, h - 10);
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
        for (final sign in [-1, 1]) {
          diamond(w / 2 + sign * 11, 8, 3);
          diamond(w / 2 + sign * 11, h - 8, 3);
        }
        line(w / 2, 3, w / 2, 13);
        line(w / 2, h - 13, w / 2, h - 3);
      case ThemePreset.hufflepuff:
        for (final y in [7.0, h - 7]) {
          curve(
            Path()
              ..moveTo(w / 2 - 17, y)
              ..quadraticBezierTo(w / 2 - 6, y - 5, w / 2, y)
              ..quadraticBezierTo(w / 2 + 6, y + 5, w / 2 + 17, y),
          );
          diamond(w / 2, y, 3);
        }
    }
  }

  @override
  bool shouldRepaint(ThemeEngraving old) => old.preset != preset || old.color != color;
}

/// A round engraved metal seal used behind a sigil or a primary action.
class SealEngraving extends CustomPainter {
  const SealEngraving(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius - 2, pen);
    canvas.drawCircle(center, radius * .78, pen);
    for (var i = 0; i < 16; i++) {
      final angle = i * math.pi / 8;
      final ray = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(center + ray * (radius * .79), center + ray * (radius - 3), pen);
    }
    if (size.shortestSide >= 80) {
      final tips = [
        for (var i = 0; i < 8; i++)
          center + Offset(math.sin(i * math.pi / 4), -math.cos(i * math.pi / 4)) * (radius * (i.isEven ? .72 : .51)),
      ];
      canvas.drawPath(Path()..addPolygon(tips, true), pen..color = color.withValues(alpha: .48));
    }
  }

  @override
  bool shouldRepaint(SealEngraving oldDelegate) => oldDelegate.color != color;
}
