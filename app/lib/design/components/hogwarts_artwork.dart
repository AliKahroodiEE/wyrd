import 'package:flutter/material.dart';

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
  String get roomAsset => 'assets/themes/hogwarts/$name-room.webp';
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

class HogwartsRoom extends StatelessWidget {
  const HogwartsRoom({super.key, required this.house});

  final HogwartsHouse house;

  @override
  Widget build(BuildContext context) =>
      Image.asset(house.roomAsset, fit: BoxFit.cover, alignment: Alignment.topCenter, excludeFromSemantics: true);
}
