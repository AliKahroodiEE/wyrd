import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:wyrd_engine/wyrd_engine.dart';

import '../tokens.dart';
import '../theme_design.dart';
import 'motion.dart';

/// Circular XP ring with an ember sweep, drawn around [child] (the portrait).
class XpRing extends StatelessWidget {
  const XpRing({super.key, required this.fraction, required this.child, this.size = 112, this.stroke = 7});

  final double fraction;
  final Widget child;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final f = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: f),
        duration: motion(context, AppMotion.reveal),
        curve: AppMotion.emphasizedDecelerate,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(v, stroke, context.palette),
          child: SizedBox.square(
            dimension: size,
            child: Padding(padding: EdgeInsets.all(stroke * 2), child: child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.stroke, this.palette);
  final double value;
  final double stroke;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    SealEngraving(palette.metal.withValues(alpha: .72)).paint(canvas, size);
    final rect = Offset.zero & size;
    final arc = rect.deflate(stroke / 2 + 11);
    canvas.drawArc(
      arc,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = palette.hairline,
    );
    if (value <= 0) return;
    final sweep = math.pi * 2 * value;
    // A wider translucent pass gives a soft halo without a blur filter.
    canvas.drawArc(
      arc,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke * 2.2
        ..color = palette.accent.withValues(alpha: 0.16),
    );
    canvas.drawArc(
      arc,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          colors: [palette.action, palette.accent, palette.flame, palette.action],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.palette != palette;
}

/// Hexagonal radar of the six attributes. Values are 0–1 shares of the
/// strongest attribute. Axes run clockwise in LTR and mirror in RTL.
class AttributeRadar extends StatelessWidget {
  const AttributeRadar({super.key, required this.values, required this.labels, this.size = 230});

  final Map<Attribute, double> values;
  final Map<Attribute, String> labels;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium!;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: [for (final a in Attribute.values) '${labels[a]} ${((values[a] ?? 0) * 100).round()}%'].join(', '),
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: motion(context, AppMotion.reveal),
          curve: AppMotion.emphasizedDecelerate,
          builder: (context, t, _) => CustomPaint(
            size: Size.square(size),
            painter: _RadarPainter(values, labels, style, rtl, t, Directionality.of(context), context.palette),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.values, this.labels, this.style, this.rtl, this.t, this.direction, this.palette);

  final Map<Attribute, double> values;
  final Map<Attribute, String> labels;
  final TextStyle style;
  final bool rtl;
  final double t;
  final TextDirection direction;
  final Palette palette;

  Offset _point(Offset c, double r, int i) {
    final angle = -math.pi / 2 + (rtl ? -1 : 1) * i * math.pi / 3;
    return c + Offset(math.cos(angle), math.sin(angle)) * r;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 40;
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = palette.hairline;
    for (final k in [1 / 3, 2 / 3, 1.0]) {
      final path = Path();
      for (var i = 0; i < 6; i++) {
        final p = _point(c, r * k, i);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), grid);
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(c, _point(c, r, i), grid);
    }

    final shape = Path();
    const attrs = Attribute.values;
    for (var i = 0; i < 6; i++) {
      final v = ((values[attrs[i]] ?? 0).clamp(0.12, 1.0)) * t;
      final p = _point(c, r * v, i);
      i == 0 ? shape.moveTo(p.dx, p.dy) : shape.lineTo(p.dx, p.dy);
    }
    shape.close();
    canvas.drawPath(
      shape,
      Paint()
        ..shader = RadialGradient(
          colors: [palette.arcane.withValues(alpha: 0.45), palette.accent.withValues(alpha: 0.35)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = palette.accent,
    );

    for (var i = 0; i < 6; i++) {
      final a = attrs[i];
      final v = ((values[a] ?? 0).clamp(0.12, 1.0)) * t;
      canvas.drawCircle(_point(c, r * v, i), 4.5, Paint()..color = palette.attribute(a));
      final tp = TextPainter(
        text: TextSpan(
          text: labels[a] ?? a.name,
          style: style.copyWith(color: palette.attribute(a)),
        ),
        textDirection: direction,
        maxLines: 1,
      )..layout(maxWidth: 90);
      // Anchor labels away from the shape: left-aligned on the right side,
      // right-aligned on the left side, centred at the top and bottom.
      final lp = _point(c, r + 12, i);
      final dx = lp.dx - c.dx;
      final x = dx > 8 ? lp.dx : (dx < -8 ? lp.dx - tp.width : lp.dx - tp.width / 2);
      final dy = lp.dy - c.dy;
      final y = dy < -r * 0.9 ? lp.dy - tp.height : (dy > r * 0.9 ? lp.dy : lp.dy - tp.height / 2);
      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.t != t || old.values != values || old.labels != labels || old.palette != palette;
}

/// A pressed-metal seal for the primary floating action.
class GlowFab extends StatelessWidget {
  const GlowFab({super.key, required this.onPressed, required this.tooltip, this.icon = Icons.add_rounded});

  final VoidCallback onPressed;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const shape = CircleBorder();
    return Tooltip(
      message: tooltip,
      child: Pressable(
        scale: .94,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            gradient: p.actionDiagonal,
            shape: shape,
            shadows: const [BoxShadow(blurRadius: 10, offset: Offset(0, 3), color: Color(0x66000000))],
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: shape,
              onTap: onPressed,
              child: CustomPaint(
                painter: SealEngraving(p.isDark ? p.metal.withValues(alpha: .82) : p.onAction.withValues(alpha: .58)),
                child: SizedBox.square(dimension: 58, child: Icon(icon, color: p.onAction, size: 26)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gradient primary button for hero calls to action.
class GlowButton extends StatelessWidget {
  const GlowButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final p = context.palette;
    final silhouette = ThemeDesign.of(p.preset).frame(BorderSide(color: p.metal.withValues(alpha: .68)), scale: .65);
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Pressable(
        enabled: enabled,
        scale: 0.97,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            gradient: p.actionGradient,
            shape: silhouette,
            shadows: enabled ? AppShadows.glow(p.accent, strength: 0.35, blur: 16) : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: silhouette,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: silhouette,
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.xl),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: context.palette.onAction, size: 20),
                        const SizedBox(width: AppSpace.sm),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.palette.onAction),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon for a quest category.
IconData categoryIcon(QuestCategory? c) => switch (c) {
  QuestCategory.study => Icons.school_outlined,
  QuestCategory.work => Icons.work_outline,
  QuestCategory.fitness => Icons.fitness_center,
  QuestCategory.health => Icons.favorite_outline,
  QuestCategory.creative => Icons.palette_outlined,
  QuestCategory.social => Icons.groups_outlined,
  QuestCategory.chores => Icons.home_outlined,
  QuestCategory.admin => Icons.receipt_long_outlined,
  QuestCategory.mindfulness => Icons.self_improvement,
  QuestCategory.reading => Icons.menu_book_outlined,
  QuestCategory.other || null => Icons.auto_awesome_outlined,
};
