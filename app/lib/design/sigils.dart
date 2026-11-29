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

/// Character portrait sigils chosen during onboarding.
const portraitGlyphs = <String, IconData>{
  'crown': Icons.local_fire_department_outlined,
  'tower': Icons.castle_outlined,
  'moon': Icons.dark_mode_outlined,
  'blade': Icons.hardware_outlined,
  'eye': Icons.visibility_outlined,
  'star': Icons.auto_awesome_outlined,
  'wolf': Icons.pets_outlined,
  'sun': Icons.wb_sunny_outlined,
  'shield': Icons.shield_outlined,
  'mountain': Icons.terrain_outlined,
  'leaf': Icons.eco_outlined,
  'feather': Icons.history_edu_outlined,
  'hourglass': Icons.hourglass_bottom_rounded,
  'bolt': Icons.bolt_outlined,
  'compass': Icons.explore_outlined,
  'book': Icons.auto_stories_outlined,
  'key': Icons.key_outlined,
  'gem': Icons.diamond_outlined,
};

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
        for (final id in portraitGlyphs.keys)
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
              icon: Icon(portraitGlyphs[id]!),
            ),
          ),
      ],
    );
  }
}
