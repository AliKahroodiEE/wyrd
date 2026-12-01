import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../design/components/hogwarts_artwork.dart';
import '../../design/theme_design.dart';
import '../../design/tokens.dart';

/// A shared character plaque with a leading crest or personal sigil.
class CharacterProfileBanner extends StatelessWidget {
  const CharacterProfileBanner({
    super.key,
    required this.house,
    required this.emblem,
    required this.toolbar,
    required this.identity,
    required this.progress,
  });

  final HogwartsHouse? house;
  final Widget emblem;
  final Widget toolbar;
  final Widget identity;
  final Widget progress;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final trim = palette.metal;
    final house = this.house;
    final material = palette.isDark ? house?.darkMaterial ?? palette.surface : house?.lightMaterial ?? palette.surface;
    final direction = Directionality.of(context);
    final mountShape = switch (house) {
      HogwartsHouse.gryffindor => const BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
      HogwartsHouse.slytherin => const StadiumBorder(),
      HogwartsHouse.hufflepuff => const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
      HogwartsHouse.ravenclaw || null => const CircleBorder(),
    };
    final mountedEmblem = SizedBox(
      width: 68,
      height: 81,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: palette.sunken,
          shape: mountShape.copyWith(side: BorderSide(color: trim, width: 2)),
        ),
        child: Center(
          child: house == HogwartsHouse.ravenclaw
              ? CustomPaint(
                  painter: SealEngraving(trim.withValues(alpha: .64)),
                  child: SizedBox.square(dimension: 61, child: Center(child: emblem)),
                )
              : emblem,
        ),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        identity,
        const SizedBox(height: AppSpace.sm),
        progress,
      ],
    );
    final plaque = ClipPath(
      clipper: _PlaqueClipper(house, direction),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color.lerp(material, trim, .14)!, material],
          ),
        ),
        child: CustomPaint(
          painter: _PlaquePainter(house, trim, direction),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.lg, 16, AppSpace.lg, 20),
            child: Row(
              children: [
                mountedEmblem,
                const SizedBox(width: AppSpace.sm),
                Expanded(child: details),
              ],
            ),
          ),
        ),
      ),
    );
    final frame = ThemeDesign.of(palette.preset).frame(BorderSide(color: trim.withValues(alpha: .72)));
    return ClipPath(
      clipper: ShapeBorderClipper(shape: frame, textDirection: Directionality.of(context)),
      child: ColoredBox(
        color: palette.canvas,
        child: Stack(
          children: [
            if (house != null) Positioned.fill(child: HogwartsRoom(house: house)),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, palette.canvas.withValues(alpha: .06), palette.canvas],
                    stops: const [0, .52, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: ThemeEngraving(preset: palette.preset, color: trim.withValues(alpha: .56)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.md, AppSpace.sm, AppSpace.md, AppSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  toolbar,
                  SizedBox(height: house == null ? AppSpace.sm : 121),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: SizedBox(width: double.infinity, child: plaque),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// House-specific silhouettes applied to the same profile contents.
Path _plaqueOutline(HogwartsHouse? house, Rect rect, TextDirection direction) {
  final Rect(:left, :top, :right, :bottom) = rect;
  final center = rect.center.dx;
  return switch (house) {
    null => const BeveledRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(9), bottom: Radius.circular(15)),
    ).getOuterPath(rect),
    HogwartsHouse.gryffindor =>
      Path()..addPolygon([
        Offset(left + 8, top),
        Offset(right - 8, top),
        Offset(right, top + 8),
        Offset(right, bottom - 14),
        Offset(right - 7, bottom - 8),
        Offset(center + 32, bottom - 8),
        Offset(center, bottom),
        Offset(center - 32, bottom - 8),
        Offset(left + 7, bottom - 8),
        Offset(left, bottom - 14),
        Offset(left, top + 8),
      ], true),
    HogwartsHouse.slytherin => const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.horizontal(start: Radius.circular(40), end: Radius.circular(14)),
    ).getOuterPath(rect, textDirection: direction),
    HogwartsHouse.ravenclaw => const BeveledRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(22)),
    ).getOuterPath(rect),
    HogwartsHouse.hufflepuff =>
      Path()
        ..moveTo(left, top + 25)
        ..quadraticBezierTo(left, top + 12, left + 24, top + 10)
        ..quadraticBezierTo(center, top - 10, right - 24, top + 10)
        ..quadraticBezierTo(right, top + 12, right, top + 25)
        ..lineTo(right, bottom - 15)
        ..quadraticBezierTo(right, bottom - 2, right - 18, bottom)
        ..lineTo(left + 18, bottom)
        ..quadraticBezierTo(left, bottom - 2, left, bottom - 15)
        ..close(),
  };
}

class _PlaqueClipper extends CustomClipper<Path> {
  const _PlaqueClipper(this.house, this.direction);

  final HogwartsHouse? house;
  final TextDirection direction;

  @override
  Path getClip(Size size) => _plaqueOutline(house, Offset.zero & size, direction);

  @override
  bool shouldReclip(_PlaqueClipper oldClipper) => oldClipper.house != house || oldClipper.direction != direction;
}

class _PlaquePainter extends CustomPainter {
  const _PlaquePainter(this.house, this.trim, this.direction);

  final HogwartsHouse? house;
  final Color trim;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final line = Paint()..color = trim.withValues(alpha: .11);
    switch (house) {
      case null:
        ThemeEngraving(preset: null, color: trim.withValues(alpha: .38)).paint(canvas, size);
      case HogwartsHouse.gryffindor:
        for (var x = 2.0; x < size.width; x += 4) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
        }
      case HogwartsHouse.slytherin:
        for (var y = 10.0; y < size.height; y += 13) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
        }
      case HogwartsHouse.ravenclaw:
        canvas.drawLine(Offset(10, size.height - 5), Offset(size.width - 10, size.height - 5), line);
      case HogwartsHouse.hufflepuff:
        line.style = PaintingStyle.stroke;
        for (var y = 7.0; y < size.height; y += 9) {
          canvas.drawPath(
            Path()
              ..moveTo(0, y)
              ..cubicTo(size.width * .3, y - 7, size.width * .62, y + 7, size.width, y),
            line,
          );
        }
    }
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = trim.withValues(alpha: .90)
      ..strokeWidth = house == HogwartsHouse.hufflepuff ? 3 : 2;
    canvas.drawPath(_plaqueOutline(house, rect.deflate(1.5), direction), rim);

    rim
      ..color = trim.withValues(alpha: .67)
      ..strokeWidth = 1;
    final edge = _plaqueOutline(house, rect.deflate(5.5), direction);
    final center = rect.center.dx;
    switch (house) {
      case null:
        // The engraved corners painted above form the inner brass fittings.
        break;
      case HogwartsHouse.gryffindor:
        // Broken gold thread along the hem follows the shape of the pennant.
        for (final metric in edge.computeMetrics()) {
          for (var d = 0.0; d < metric.length; d += 7) {
            canvas.drawPath(metric.extractPath(d, math.min(d + 3, metric.length)), rim);
          }
        }
      case HogwartsHouse.slytherin:
        canvas.drawPath(edge, rim);
        final x = direction == TextDirection.ltr ? rect.right - 9 : rect.left + 9;
        canvas.drawCircle(Offset(x, 19), 2, rim);
        canvas.drawCircle(Offset(x, rect.bottom - 19), 2, rim);
      case HogwartsHouse.ravenclaw:
        canvas.drawPath(edge, rim);
        for (final y in [10.0, rect.bottom - 10]) {
          canvas.drawPath(
            Path()..addPolygon([
              Offset(center, y - 4),
              Offset(center + 7, y),
              Offset(center, y + 4),
              Offset(center - 7, y),
            ], true),
            rim,
          );
          canvas.drawCircle(Offset(center - 13, y), 1.5, rim);
          canvas.drawCircle(Offset(center + 13, y), 1.5, rim);
        }
      case HogwartsHouse.hufflepuff:
        canvas.drawPath(edge, rim);
        // Two leaves carved into the bottom rail, below the XP readout.
        final y = rect.bottom - 11;
        for (final sign in [-1, 1]) {
          final tip = center + sign * 20;
          canvas.drawPath(
            Path()
              ..moveTo(center, y)
              ..quadraticBezierTo(center + sign * 8, y - 6, tip, y - 2)
              ..quadraticBezierTo(center + sign * 11, y + 4, center, y),
            rim,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_PlaquePainter oldDelegate) =>
      oldDelegate.house != house || oldDelegate.trim != trim || oldDelegate.direction != direction;
}
