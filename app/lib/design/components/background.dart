import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme_design.dart';
import '../tokens.dart';
import 'theme_artwork.dart';

/// Page-wide illumination, visible through the gutters between opaque panels.
class AppBackground extends StatefulWidget {
  const AppBackground({super.key, required this.child, this.reducedEffects = false});

  final Widget child;
  final bool reducedEffects;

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
    return ColoredBox(
      color: p.canvas,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!widget.reducedEffects)
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: p.backdrop),
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: p.backdropLow),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final extent = box.biggest.shortestSide.clamp(180.0, 640.0);
                          Widget margin(double size, double strength, double direction) => AnimatedBuilder(
                            animation: _drift,
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: Size.square(size),
                                painter: MarginIllustration(
                                  preset: p.preset,
                                  ink: p.metal.withValues(alpha: strength),
                                ),
                              ),
                            ),
                            builder: (_, art) {
                              final phase = _drift.value * math.pi * 2;
                              return Transform.translate(
                                offset: Offset(9 * math.cos(phase) * direction, 14 * math.sin(phase) * direction),
                                child: Transform.rotate(angle: direction * (.08 * math.sin(phase) + .15), child: art),
                              );
                            },
                          );
                          return Stack(
                            clipBehavior: Clip.hardEdge,
                            children: [
                              PositionedDirectional(
                                top: -extent * .30,
                                end: -extent * .13,
                                child: margin(extent * .83, .29, 1),
                              ),
                              PositionedDirectional(
                                bottom: -extent * .32,
                                start: -extent * .42,
                                child: margin(extent * 1.26, .21, -1),
                              ),
                            ],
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
