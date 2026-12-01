import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:wyrd_engine/wyrd_engine.dart';

import '../l10n/generated/app_localizations.dart';
import 'tokens.dart';

/// Hand-drawn geometric sigils for the six attributes, so attribute
/// identity never depends on colour alone (design-system §2).
class AttributeSigil extends StatelessWidget {
  const AttributeSigil(this.attribute, {super.key, this.size = 20, this.color});

  final Attribute attribute;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SigilPainter(attribute, color ?? context.palette.attribute(attribute)),
    ),
  );
}

class _SigilPainter extends CustomPainter {
  _SigilPainter(this.attribute, this.color);

  final Attribute attribute;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, s / 12)
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final c = Offset(s / 2, s / 2);
    switch (attribute) {
      case Attribute.strength:
        // Upward chevron over a bar.
        canvas.drawPath(
          Path()
            ..moveTo(s * .2, s * .55)
            ..lineTo(s * .5, s * .22)
            ..lineTo(s * .8, s * .55),
          p,
        );
        canvas.drawLine(Offset(s * .2, s * .78), Offset(s * .8, s * .78), p);
      case Attribute.intelligence:
        // Open eye inside a diamond.
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, s * .08)
            ..lineTo(s * .92, c.dy)
            ..lineTo(c.dx, s * .92)
            ..lineTo(s * .08, c.dy)
            ..close(),
          p,
        );
        canvas.drawPath(
          Path()
            ..moveTo(s * .28, c.dy)
            ..quadraticBezierTo(c.dx, s * .3, s * .72, c.dy)
            ..quadraticBezierTo(c.dx, s * .7, s * .28, c.dy),
          p,
        );
        canvas.drawCircle(c, s * .06, p..style = PaintingStyle.fill);
      case Attribute.discipline:
        // A blade between two rails.
        canvas.drawLine(Offset(s * .22, s * .12), Offset(s * .22, s * .88), p);
        canvas.drawLine(Offset(s * .78, s * .12), Offset(s * .78, s * .88), p);
        canvas.drawPath(
          Path()
            ..moveTo(c.dx, s * .1)
            ..lineTo(s * .6, s * .62)
            ..lineTo(c.dx, s * .9)
            ..lineTo(s * .4, s * .62)
            ..close(),
          p,
        );
      case Attribute.creativity:
        // A spiral quill.
        final path = Path();
        for (var i = 0; i <= 48; i++) {
          final t = i / 48 * math.pi * 3;
          final r = s * .04 + s * .11 * t / math.pi;
          final pt = Offset(c.dx + r * math.cos(t), c.dy + r * math.sin(t));
          i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(path, p);
        canvas.drawLine(Offset(s * .55, s * .55), Offset(s * .9, s * .9), p);
      case Attribute.vitality:
        // A leaf within a circle.
        canvas.drawCircle(c, s * .42, p);
        canvas.drawPath(
          Path()
            ..moveTo(s * .32, s * .7)
            ..quadraticBezierTo(s * .3, s * .3, s * .7, s * .3)
            ..quadraticBezierTo(s * .7, s * .7, s * .32, s * .7)
            ..moveTo(s * .32, s * .7)
            ..lineTo(s * .58, s * .44),
          p,
        );
      case Attribute.social:
        // Three linked rings.
        final r = s * .2;
        canvas.drawCircle(Offset(c.dx, s * .32), r, p);
        canvas.drawCircle(Offset(s * .32, s * .64), r, p);
        canvas.drawCircle(Offset(s * .68, s * .64), r, p);
    }
  }

  @override
  bool shouldRepaint(_SigilPainter old) => old.attribute != attribute || old.color != color;
}

/// IDs are persisted in profiles. Keep them stable when artwork changes.
const portraitIds = [
  'crown',
  'tower',
  'moon',
  'blade',
  'eye',
  'star',
  'wolf',
  'sun',
  'shield',
  'mountain',
  'leaf',
  'feather',
  'hourglass',
  'bolt',
  'compass',
  'book',
  'key',
  'gem',
];

/// Draws the chosen sigil directly, independent of the platform's icon fonts.
class PortraitSigil extends StatelessWidget {
  const PortraitSigil(this.id, {super.key, this.size = 24, this.color});

  final String id;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _PortraitPainter(id, color ?? context.palette.ink)),
  );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.id, this.color);

  final String id;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void draw(Path shape) => canvas.drawPath(shape, stroke);
    void line(double x1, double y1, double x2, double y2) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke);
    void circle(double x, double y, double r) => canvas.drawCircle(Offset(x, y), r, stroke);
    void polygon(List<Offset> points, {bool closed = true}) => draw(Path()..addPolygon(points, closed));

    switch (id) {
      case 'crown':
        draw(
          Path()
            ..moveTo(12, 21)
            ..cubicTo(5, 21, 4, 15, 8, 11)
            ..quadraticBezierTo(8, 15, 11, 13)
            ..quadraticBezierTo(13, 10, 12, 3)
            ..cubicTo(19, 8, 22, 19, 15, 20)
            ..close(),
        );
        draw(
          Path()
            ..moveTo(10, 20)
            ..quadraticBezierTo(9, 17, 14, 14)
            ..quadraticBezierTo(17, 19, 14, 21),
        );
      case 'moon':
        draw(
          Path()
            ..moveTo(12, 3)
            ..cubicTo(4, 3, 1, 13, 7, 18)
            ..quadraticBezierTo(14, 24, 21, 16)
            ..cubicTo(13, 18, 7, 11, 12, 3)
            ..close(),
        );
        line(17, 5, 17, 10);
        line(14.5, 7.5, 19.5, 7.5);
      case 'blade':
        polygon(const [Offset(8, 14), Offset(15, 5), Offset(21, 3), Offset(19, 9), Offset(10, 16)]);
        line(6, 12, 12, 18);
        line(9, 15, 4, 20);
        line(3, 19, 5, 21);
      case 'eye':
        draw(
          Path()
            ..moveTo(2.5, 12)
            ..quadraticBezierTo(12, 1, 21.5, 12)
            ..quadraticBezierTo(12, 23, 2.5, 12),
        );
        circle(12, 12, 3);
      case 'star':
        polygon(const [
          Offset(12, 2.5),
          Offset(14.6, 9.4),
          Offset(21.5, 12),
          Offset(14.6, 14.6),
          Offset(12, 21.5),
          Offset(9.4, 14.6),
          Offset(2.5, 12),
          Offset(9.4, 9.4),
        ]);
      case 'wolf':
        for (final point in const [Offset(5, 9.5), Offset(9.5, 5.5), Offset(14.5, 5.5), Offset(19, 9.5)]) {
          circle(point.dx, point.dy, 1.7);
        }
        draw(
          Path()
            ..moveTo(7, 17)
            ..quadraticBezierTo(8, 12, 12, 12)
            ..quadraticBezierTo(16, 12, 17, 17)
            ..quadraticBezierTo(18, 22, 12, 19)
            ..quadraticBezierTo(6, 22, 7, 17)
            ..close(),
        );
      case 'sun':
        circle(12, 12, 5);
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          line(
            12 + 8 * math.cos(angle),
            12 + 8 * math.sin(angle),
            12 + 10 * math.cos(angle),
            12 + 10 * math.sin(angle),
          );
        }
      case 'shield':
        draw(
          Path()
            ..moveTo(4.5, 6)
            ..lineTo(12, 3)
            ..lineTo(19.5, 6)
            ..lineTo(19.5, 12)
            ..quadraticBezierTo(19, 17.5, 12, 21)
            ..quadraticBezierTo(5, 17.5, 4.5, 12)
            ..close(),
        );
        line(12, 6, 12, 17);
      case 'mountain':
        polygon(const [Offset(2.5, 19.5), Offset(10, 5), Offset(15, 13), Offset(17, 9), Offset(22, 19.5)]);
        polygon(const [Offset(7.5, 10), Offset(10, 12), Offset(12.5, 10)], closed: false);
      case 'leaf':
        draw(
          Path()
            ..moveTo(5, 19)
            ..quadraticBezierTo(0, 5, 20, 4)
            ..quadraticBezierTo(20, 21, 5, 19)
            ..close(),
        );
        line(3, 21, 16, 8);
      case 'feather':
        draw(
          Path()
            ..moveTo(5, 18)
            ..cubicTo(4, 9, 12, 3, 21, 3)
            ..quadraticBezierTo(19, 16, 5, 18),
        );
        line(3, 21, 17, 7);
        line(10, 14, 10, 9);
        line(13, 11, 17, 12);
      case 'hourglass':
        draw(
          Path()
            ..moveTo(6, 3.5)
            ..lineTo(18, 3.5)
            ..quadraticBezierTo(18, 9, 13, 12)
            ..quadraticBezierTo(18, 15, 18, 20.5)
            ..lineTo(6, 20.5)
            ..quadraticBezierTo(6, 15, 11, 12)
            ..quadraticBezierTo(6, 9, 6, 3.5)
            ..close(),
        );
        line(8, 17, 16, 17);
      case 'bolt':
        polygon(const [
          Offset(13.5, 2.5),
          Offset(5, 13.5),
          Offset(11, 13.5),
          Offset(10.5, 21.5),
          Offset(19, 10.5),
          Offset(13, 10.5),
        ]);
      case 'compass':
        circle(12, 12, 9);
        polygon(const [Offset(16.5, 7.5), Offset(13.5, 13.5), Offset(7.5, 16.5), Offset(10.5, 10.5)]);
      case 'book':
        draw(
          Path()
            ..moveTo(12, 6)
            ..quadraticBezierTo(7, 3, 3, 5)
            ..lineTo(3, 18)
            ..quadraticBezierTo(8, 16, 12, 20)
            ..quadraticBezierTo(16, 16, 21, 18)
            ..lineTo(21, 5)
            ..quadraticBezierTo(17, 3, 12, 6)
            ..lineTo(12, 20),
        );
        line(6, 9, 9, 9.5);
        line(15, 9.5, 18, 9);
      case 'key':
        circle(8, 8, 4.5);
        line(11, 11, 20, 20);
        line(15, 15, 17.5, 12.5);
        line(17.5, 17.5, 20, 15);
      case 'gem':
        polygon(const [Offset(3, 9), Offset(7, 4.5), Offset(17, 4.5), Offset(21, 9), Offset(12, 20.5)]);
        line(3, 9, 21, 9);
        polygon(const [Offset(9, 4.5), Offset(8, 9), Offset(12, 20.5), Offset(16, 9), Offset(15, 4.5)], closed: false);
      case 'tower':
      default:
        polygon(const [
          Offset(4, 20),
          Offset(4, 7),
          Offset(7, 7),
          Offset(7, 10),
          Offset(10.5, 10),
          Offset(10.5, 7),
          Offset(13.5, 7),
          Offset(13.5, 10),
          Offset(17, 10),
          Offset(17, 7),
          Offset(20, 7),
          Offset(20, 20),
        ]);
        draw(
          Path()
            ..moveTo(9, 20)
            ..lineTo(9, 16)
            ..quadraticBezierTo(12, 12, 15, 16)
            ..lineTo(15, 20),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PortraitPainter old) => old.id != id || old.color != color;
}

String portraitLabel(AppLocalizations l10n, String id) => switch (id) {
  'crown' => l10n.sigilFlame,
  'moon' => l10n.sigilMoon,
  'blade' => l10n.sigilBlade,
  'eye' => l10n.sigilEye,
  'star' => l10n.sigilStar,
  'wolf' => l10n.sigilWolf,
  'sun' => l10n.sigilSun,
  'shield' => l10n.sigilShield,
  'mountain' => l10n.sigilMountain,
  'leaf' => l10n.sigilLeaf,
  'feather' => l10n.sigilFeather,
  'hourglass' => l10n.sigilHourglass,
  'bolt' => l10n.sigilBolt,
  'compass' => l10n.sigilCompass,
  'book' => l10n.sigilBook,
  'key' => l10n.sigilKey,
  'gem' => l10n.sigilGem,
  _ => l10n.sigilTower,
};

class PortraitPicker extends StatelessWidget {
  const PortraitPicker({super.key, required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final id in portraitIds)
          Semantics(
            selected: selected == id,
            child: IconButton(
              tooltip: portraitLabel(l10n, id),
              isSelected: selected == id,
              onPressed: () => onSelected(id),
              style: IconButton.styleFrom(
                minimumSize: const Size.square(52),
                foregroundColor: palette.ink,
                backgroundColor: selected == id ? palette.accentContainer : palette.sunken,
                side: BorderSide(color: selected == id ? palette.accent : palette.hairline),
              ),
              icon: PortraitSigil(id),
            ),
          ),
      ],
    );
  }
}
