import 'package:flutter/material.dart';

import '../tokens.dart';
import '../theme_design.dart';

/// A solid reading surface above the illustrated page.
/// [accent] colors the section heading and its glyph.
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
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: palette.metal.withValues(alpha: palette.isDark ? .20 : .24)),
    );
    return Material(
      color: Color.lerp(palette.surface, palette.canvas, .27),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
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
        ?.copyWith(color: color ?? context.palette.ink, fontSize: 19, height: 1.25);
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
