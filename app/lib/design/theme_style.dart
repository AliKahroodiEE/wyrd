import 'package:flutter/material.dart';

/// A named palette's three input colors. Surface and text shades are derived
/// for light and dark mode from the same colors.
@immutable
class ThemeStyle {
  const ThemeStyle({
    required this.accent,
    required this.highlight,
    required this.tint,
    this.lightCanvas,
    this.darkCanvas,
  });

  final Color accent;
  final Color highlight;
  final Color tint;

  // Presets can specify backgrounds independently for the two modes.
  final Color? lightCanvas;
  final Color? darkCanvas;

  Map<String, Object> toJson() => {
    'accent': accent.toARGB32(),
    'highlight': highlight.toARGB32(),
    'tint': tint.toARGB32(),
  };

  static ThemeStyle? fromJson(Object? json) {
    if (json case {'accent': final int a, 'highlight': final int h, 'tint': final int t}) {
      if ([a, h, t].every((color) => color >= 0xFF000000 && color <= 0xFFFFFFFF)) {
        return ThemeStyle(accent: Color(a), highlight: Color(h), tint: Color(t));
      }
    }
    return null;
  }
}

enum ThemePack { hogwarts, avatar, middleEarth, starWars }

enum ThemePreset {
  gryffindor(
    ThemePack.hogwarts,
    ThemeStyle(accent: Color(0xFF9C2738), highlight: Color(0xFFF4C65D), tint: Color(0xFF6A2937)),
  ),
  slytherin(
    ThemePack.hogwarts,
    ThemeStyle(accent: Color(0xFF247357), highlight: Color(0xFFC2CED1), tint: Color(0xFF173E35)),
  ),
  ravenclaw(
    ThemePack.hogwarts,
    ThemeStyle(accent: Color(0xFF254F97), highlight: Color(0xFFC1CDE2), tint: Color(0xFF252F61)),
  ),
  hufflepuff(
    ThemePack.hogwarts,
    ThemeStyle(accent: Color(0xFFE3AE26), highlight: Color(0xFF242128), tint: Color(0xFF6B542A)),
  ),
  waterTribe(
    ThemePack.avatar,
    ThemeStyle(
      accent: Color(0xFF17648A),
      highlight: Color(0xFF85D9E7),
      tint: Color(0xFF245A79),
      lightCanvas: Color(0xFFE7F2F5),
      darkCanvas: Color(0xFF071923),
    ),
  ),
  earthKingdom(
    ThemePack.avatar,
    ThemeStyle(
      accent: Color(0xFF286243),
      highlight: Color(0xFFC7AC63),
      tint: Color(0xFF28492F),
      lightCanvas: Color(0xFFE4EFE7),
      darkCanvas: Color(0xFF112018),
    ),
  ),
  fireNation(
    ThemePack.avatar,
    ThemeStyle(
      accent: Color(0xFFA03527),
      highlight: Color(0xFFDE8751),
      tint: Color(0xFF702B22),
      lightCanvas: Color(0xFFF6ECE6),
      darkCanvas: Color(0xFF21100E),
    ),
  ),
  airNomads(
    ThemePack.avatar,
    ThemeStyle(
      accent: Color(0xFF8A540D),
      highlight: Color(0xFFE5BC65),
      tint: Color(0xFF8F753D),
      lightCanvas: Color(0xFFF7F2DE),
      darkCanvas: Color(0xFF21190E),
    ),
  ),
  shire(
    ThemePack.middleEarth,
    ThemeStyle(
      accent: Color(0xFF627A2B),
      highlight: Color(0xFFDAC691),
      tint: Color(0xFF5A7040),
      lightCanvas: Color(0xFFEDF0DC),
      darkCanvas: Color(0xFF131C10),
    ),
  ),
  rivendell(
    ThemePack.middleEarth,
    ThemeStyle(
      accent: Color(0xFF456770),
      highlight: Color(0xFFBCCCCC),
      tint: Color(0xFF566D70),
      lightCanvas: Color(0xFFEDF2F0),
      darkCanvas: Color(0xFF121B21),
    ),
  ),
  mordor(
    ThemePack.middleEarth,
    ThemeStyle(
      accent: Color(0xFFA33423),
      highlight: Color(0xFFEA7138),
      tint: Color(0xFF4A2728),
      lightCanvas: Color(0xFFECE6E4),
      darkCanvas: Color(0xFF170C10),
    ),
  ),
  jedi(
    ThemePack.starWars,
    ThemeStyle(
      accent: Color(0xFF315DB3),
      highlight: Color(0xFFE4DDBD),
      tint: Color(0xFF4A649F),
      lightCanvas: Color(0xFFEBEFF8),
      darkCanvas: Color(0xFF10192A),
    ),
  ),
  sith(
    ThemePack.starWars,
    ThemeStyle(
      accent: Color(0xFFA82440),
      highlight: Color(0xFFE36670),
      tint: Color(0xFF3E1B32),
      lightCanvas: Color(0xFFF0E8EE),
      darkCanvas: Color(0xFF150C18),
    ),
  ),
  tatooine(
    ThemePack.starWars,
    ThemeStyle(
      accent: Color(0xFF9A5A37),
      highlight: Color(0xFFD6AF70),
      tint: Color(0xFF8A6551),
      lightCanvas: Color(0xFFF5EBDD),
      darkCanvas: Color(0xFF231712),
    ),
  );

  const ThemePreset(this.pack, this.style);

  final ThemePack pack;
  final ThemeStyle style;
}

@immutable
class CustomTheme {
  const CustomTheme({required this.id, required this.name, required this.style});

  final String id;
  final String name;
  final ThemeStyle style;

  Map<String, Object> toJson() => {'id': id, 'name': name, 'style': style.toJson()};

  static CustomTheme? fromJson(Object? json) {
    if (json case {'id': final String id, 'name': final String name, 'style': final Object colors}) {
      final style = ThemeStyle.fromJson(colors);
      if (id.startsWith('custom:') && name.trim().isNotEmpty && style != null) {
        return CustomTheme(id: id, name: name, style: style);
      }
    }
    return null;
  }
}

@immutable
class ThemeLibrary {
  const ThemeLibrary({this.selected, this.custom = const []});

  final String? selected;
  final List<CustomTheme> custom;

  ThemePreset? get preset {
    for (final preset in ThemePreset.values) {
      if (preset.name == selected) return preset;
    }
    return null;
  }

  ThemeStyle? get active {
    final builtIn = preset;
    if (builtIn != null) return builtIn.style;
    for (final theme in custom) {
      if (theme.id == selected) return theme.style;
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'selected': selected,
    'custom': [for (final theme in custom) theme.toJson()],
  };

  static ThemeLibrary fromJson(Map<String, Object?> json) => ThemeLibrary(
    selected: json['selected'] is String ? json['selected'] as String : null,
    custom: [
      if (json['custom'] case final List<Object?> entries)
        for (final entry in entries) ?CustomTheme.fromJson(entry),
    ],
  );
}
