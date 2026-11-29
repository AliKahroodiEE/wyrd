import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wyrd/data/repositories/settings_repository.dart';
import 'package:wyrd/design/theme_style.dart';
import 'package:wyrd/design/tokens.dart';
import 'package:wyrd/features/settings/theme_library.dart';

import '../quests/quest_harness.dart';

void main() {
  double contrast(Color a, Color b) {
    final x = a.computeLuminance();
    final y = b.computeLuminance();
    return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
  }

  test('presets keep text and accent contrast in both brightness modes', () {
    for (final preset in ThemePreset.values) {
      for (final base in [Palette.light, Palette.dark]) {
        final palette = base.styled(preset.style);
        final reason = '${preset.name} in ${base.brightness.name} mode';
        for (final surface in [palette.canvas, palette.sunken, palette.surface, palette.surfaceHigh]) {
          for (final text in [palette.ink, palette.inkSoft, palette.inkMuted, palette.accent]) {
            expect(contrast(text, surface), greaterThanOrEqualTo(4.5), reason: reason);
          }
        }
        for (var step = 0; step <= 10; step++) {
          final fill = Color.lerp(palette.action, palette.actionEnd, step / 10)!;
          expect(contrast(palette.onAction, fill), greaterThanOrEqualTo(4.5), reason: reason);
        }
      }
    }
  });

  testWidgets('the new packs open and apply on a narrow screen', (tester) async {
    final db = memoryDatabase();
    final repository = SettingsRepository(db);
    await pumpQuestPage(
      tester,
      db,
      const Scaffold(body: SingleChildScrollView(child: ThemeLibraryPicker())),
      size: const Size(320, 700),
    );
    for (final (pack, label, preset) in [
      ('Avatar: The Last Airbender', 'Earth Kingdom', ThemePreset.earthKingdom),
      ('The Lord of the Rings', 'Rivendell', ThemePreset.rivendell),
      ('Star Wars', 'Tatooine', ThemePreset.tatooine),
    ]) {
      await tapVisible(tester, find.text(pack));
      await tapVisible(tester, find.text(label));
      expect((await tester.runAsync(repository.themes))?.active?.accent, preset.style.accent);
      expect(tester.takeException(), isNull);
      await tapVisible(tester, find.text(pack));
    }
    await closeDatabase(tester, db);
  });

  testWidgets('a house palette and a custom palette can be selected and saved', (tester) async {
    final db = memoryDatabase();
    final repository = SettingsRepository(db);
    await pumpQuestPage(tester, db, const Scaffold(body: ThemeLibraryPicker()));

    await tapVisible(tester, find.text('Hogwarts'));
    await tapVisible(tester, find.text('Ravenclaw'));
    expect((await tester.runAsync(repository.themes))?.selected, ThemePreset.ravenclaw.name);

    await tapVisible(tester, find.text('Create a theme'));
    await tester.enterText(find.widgetWithText(TextField, 'Theme name'), 'Midnight Garden');
    await tester.enterText(find.widgetWithText(TextField, 'Accent color'), '#46764D');
    await tester.pump();
    expect(find.text('Preview'), findsOneWidget);
    await tapVisible(tester, find.text('Save'));

    final library = (await tester.runAsync(repository.themes))!;
    expect(library.custom.single.name, 'Midnight Garden');
    expect(library.selected, library.custom.single.id);
    expect(library.active?.accent, const Color(0xFF46764D));
    await closeDatabase(tester, db);
  });
}
