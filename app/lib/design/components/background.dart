import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme_design.dart';
import '../tokens.dart';
import 'theme_artwork.dart';

/// Page-wide illumination, visible through the gutters between opaque panels.
class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.child, this.reducedEffects = false, this.masthead = false});

  final Widget child;
  final bool reducedEffects;
  final bool masthead;

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> with SingleTickerProviderStateMixin {
  late final _drift = AnimationController(vsync: this, duration: const Duration(seconds: 28));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(AppBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncMotion();
  }

  void _syncMotion() {
    if (widget.reducedEffects || MediaQuery.disableAnimationsOf(context) || !TickerMode.valuesOf(context).enabled) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final painting = CustomPaint(painter: JournalPlate(p.preset, p.metal, p.isDark, Directionality.of(context)));
    // A shallow, edge-to-edge crop leaves the mobile title and the primary
    // quest controls clear while keeping the subject in the first viewport.
    final illustration = widget.masthead
        ? Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              height: 170,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, .76, 1],
                ).createShader(rect),
                child: painting,
              ),
            ),
          )
        : painting;
    return ColoredBox(
      color: p.canvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!widget.reducedEffects)
            IgnorePointer(
              child: ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: p.backdrop),
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: p.backdropLow),
                    child: ClipRect(
                      child: AnimatedBuilder(
                        animation: _drift,
                        child: RepaintBoundary(child: illustration),
                        builder: (_, art) {
                          final angle = _drift.value * 2 * math.pi;
                          return Transform.scale(
                            scale: 1.025,
                            child: Transform.translate(
                              offset: Offset(3 * math.sin(angle), 4 * math.cos(angle)),
                              child: art,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}
