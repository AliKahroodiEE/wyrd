import 'package:flutter/material.dart';

import '../tokens.dart';
import '../theme_design.dart';

/// Card surface: stone-lit gradient, hairline border, generous radius.
/// [accent] adds a thin glowing rule along the top edge for featured cards.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.icon,
    this.accent,
    this.padding = const EdgeInsetsDirectional.all(AppSpace.lg),
    this.onTap,
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final IconData? icon;
  final Color? accent;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            SectionHeader(title!, trailing: trailing, icon: icon, color: accent),
            const SizedBox(height: AppSpace.md),
          ],
          child,
        ],
      ),
    );
    final palette = context.palette;
    final frame = ThemeDesign.of(palette.preset).frame(BorderSide(color: palette.metal.withValues(alpha: .58)));
    return DecoratedBox(
      decoration: ShapeDecoration(gradient: palette.surfaceGradient, shape: frame),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: frame, textDirection: Directionality.of(context)),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: ThemeEngraving(preset: palette.preset, color: palette.metal.withValues(alpha: .43)),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: onTap == null ? content : InkWell(onTap: onTap, child: content),
            ),
          ],
        ),
      ),
    );
  }
}

/// An inscribed section title with an optional glyph and trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key, this.trailing, this.icon, this.color});

  final String text;
  final Widget? trailing;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: color ?? context.palette.ink, fontSize: 14, height: 1.35);
    return Semantics(
      header: true,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: color ?? context.palette.accent),
            const SizedBox(width: AppSpace.sm),
          ],
          Expanded(
            child: Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.sm),
            // Natural width, capped so long labels at large text sizes can't crowd out the title.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              // Header actions are compact so the header stays one line tall.
              child: TextButtonTheme(
                data: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    foregroundColor: context.palette.metal,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                child: trailing!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact rounded label, tinted with [color].
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.color = AppColors.ember, this.icon, this.filled = false});

  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.labelMedium;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.sm + 2, vertical: 3),
      decoration: ShapeDecoration(
        color: filled ? color : color.withValues(alpha: .12),
        shape: ThemeDesign.of(context.palette.preset)
            .frame(BorderSide(color: color.withValues(alpha: .42)), scale: .42),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: filled ? AppColors.onAccent : color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text?.copyWith(
                color: filled ? AppColors.onAccent : color,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
