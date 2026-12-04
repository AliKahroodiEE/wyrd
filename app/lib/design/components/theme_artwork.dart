import 'package:flutter/material.dart';

import '../plates/gryffindor.dart';
import '../plates/hufflepuff.dart';
import '../plates/original.dart';
import '../plates/ravenclaw.dart';
import '../plates/slytherin.dart';
import '../theme_design.dart';
import '../theme_style.dart';
import '../tokens.dart';
import 'hogwarts_artwork.dart';

/// The same illustration adapts to a theme swatch, a masthead or a full page.
class JournalPlate extends CustomPainter {
  const JournalPlate(this.preset, this.ink, this.dark, this.direction);
  final ThemePreset? preset;
  final Color ink;
  final bool dark;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (direction == TextDirection.rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final draw = switch (preset) {
      null => paintOriginal,
      ThemePreset.gryffindor => paintGryffindor,
      ThemePreset.slytherin => paintSlytherin,
      ThemePreset.ravenclaw => paintRavenclaw,
      ThemePreset.hufflepuff => paintHufflepuff,
    };
    draw(canvas, size, ink, dark);
    canvas.restore();
  }

  @override
  bool shouldRepaint(JournalPlate old) =>
      old.preset != preset || old.ink != ink || old.dark != dark || old.direction != direction;
}

class ThemeArtwork extends StatelessWidget {
  const ThemeArtwork({super.key, required this.preset, this.palette});
  final ThemePreset preset;
  final Palette? palette;
  @override
  Widget build(BuildContext context) {
    final p = palette ?? context.palette;
    return ExcludeSemantics(
      child: ClipRect(
        child: CustomPaint(
          painter: JournalPlate(preset, p.metal, p.isDark, Directionality.of(context)),
          child: Center(child: HogwartsCrest(house: HogwartsHouse.forPreset(preset)!, height: 54)),
        ),
      ),
    );
  }
}
