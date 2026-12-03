import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme_style.dart';

enum HogwartsHouse {
  gryffindor(Color(0xFF561824), Color(0xFFF4E2D6), Color(0xFFE6B979), Color(0xFF856044)),
  slytherin(Color(0xFF192F29), Color(0xFFDAE9DF), Color(0xFFA9CCBA), Color(0xFF4D786A)),
  ravenclaw(Color(0xFF1A2846), Color(0xFFDEE8FA), Color(0xFFB9D1FD), Color(0xFF50668F)),
  hufflepuff(Color(0xFF4B321A), Color(0xFFF5DEAA), Color(0xFFF0CA84), Color(0xFF865C32));

  const HogwartsHouse(this.darkMaterial, this.lightMaterial, this.lightTrim, this.darkTrim);

  final Color darkMaterial;
  final Color lightMaterial;
  final Color lightTrim;
  final Color darkTrim;

  static HogwartsHouse? forPreset(ThemePreset? preset) => switch (preset) {
    ThemePreset.gryffindor => gryffindor,
    ThemePreset.slytherin => slytherin,
    ThemePreset.ravenclaw => ravenclaw,
    ThemePreset.hufflepuff => hufflepuff,
    _ => null,
  };

  String get crestAsset => 'assets/themes/hogwarts/$name-crest.webp';
  String label(AppLocalizations l10n) => switch (this) {
    gryffindor => l10n.themeGryffindor,
    slytherin => l10n.themeSlytherin,
    ravenclaw => l10n.themeRavenclaw,
    hufflepuff => l10n.themeHufflepuff,
  };
}

/// A decorative house crest. The selected theme or profile supplies its label.
class HogwartsCrest extends StatelessWidget {
  const HogwartsCrest({super.key, required this.house, required this.height});

  final HogwartsHouse house;
  final double height;

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: house != HogwartsHouse.hufflepuff,
    child: Image.asset(
      house.crestAsset,
      height: height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}
