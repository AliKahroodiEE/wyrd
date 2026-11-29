import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wyrd/data/repositories/settings_repository.dart';
import 'package:wyrd/design/theme_style.dart';
import 'package:wyrd/features/settings/theme_library.dart';

import '../quests/quest_harness.dart';

void main() {
  testWidgets('a house palette and a custom palette can be selected and saved', (tester) async {
    final db = memoryDatabase();
    final repository = SettingsRepository(db);
    await pumpQuestPage(tester, db, const Scaffold(body: ThemeLibraryPicker()));

    await tapVisible(tester, find.text('Ravenclaw'));
    expect((await tester.runAsync(repository.themes))?.selected, HouseTheme.ravenclaw.name);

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
