import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wyrd/data/db/database.dart';
import 'package:wyrd/features/onboarding/onboarding_screen.dart';

import '../quests/quest_harness.dart';

/// The first quest is held to the same title limit as every other quest:
/// longer, the local database refuses it and onboarding cannot go on.
void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());

  final titleField = find.byType(TextField);
  final completeNow = find.text("I've done it — seal it now");
  final later = find.widgetWithText(OutlinedButton, "I'll do it later today");

  Future<List<QuestRow>> quests(WidgetTester tester) async =>
      (await tester.runAsync(() => db.select(db.quests).get()))!;

  /// Walks to the first-quest step: language, name, areas.
  Future<void> reachFirstQuest(WidgetTester tester) async {
    await pumpQuestPage(tester, db, const OnboardingScreen());
    await tester.tap(find.text('English'));
    await settle(tester);
    await tester.enterText(titleField, 'Arin');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await settle(tester);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text("I'll do it later today"), findsOneWidget);
  }

  testWidgets('dismissing effort keeps the draft and retry records only one quest and deed', (tester) async {
    await reachFirstQuest(tester);
    await tester.enterText(titleField, 'Study electronics');
    await tester.pump();

    await tapVisible(tester, completeNow);
    expect(find.text('Seal this deed'), findsOneWidget);
    expect(await quests(tester), isEmpty);

    Navigator.of(tester.element(find.text('Seal this deed'))).pop();
    await settle(tester);
    expect(find.text('How growth works'), findsNothing);
    expect(tester.widget<TextField>(titleField).controller!.text, 'Study electronics');
    expect(await quests(tester), isEmpty);
    expect(await tester.runAsync(() => db.select(db.completions).get()), isEmpty);

    await tapVisible(tester, completeNow);
    await tester.enterText(find.widgetWithText(TextField, 'How many minutes did it take?'), '15');
    await tapVisible(tester, find.text('Seal'));
    expect(find.text('Deed recorded'), findsOneWidget);
    final quest = (await quests(tester)).single;
    final completion = (await tester.runAsync(() => db.select(db.completions).get()))!.single;
    expect(quest.title, 'Study electronics');
    expect(completion.questId, quest.id);
    expect(completion.declaredMinutes, 15);
    await tapVisible(tester, find.text('Done'));
    expect(find.text('How growth works'), findsOneWidget);
    await closeDatabase(tester, db);
  });

  testWidgets('the first quest title stops at 200', (tester) async {
    await reachFirstQuest(tester);
    await tester.enterText(titleField, 'a' * 250);
    await tester.pump();
    expect(tester.widget<TextField>(titleField).controller!.text, 'a' * 200);
    expect(find.text('200/200'), findsOneWidget);

    await tapVisible(tester, later);
    expect(find.text('How growth works'), findsOneWidget);
    expect((await quests(tester)).single.title, 'a' * 200);
    await closeDatabase(tester, db);
  });

  testWidgets(
    'one still being composed past the limit says so and is not sworn',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await reachFirstQuest(tester);
      await tester.showKeyboard(titleField);
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: 'a' * 250,
          selection: const TextSelection.collapsed(offset: 250),
          composing: const TextRange(start: 0, end: 250),
        ),
      );
      await tester.pump();
      expect(find.text('Too long. Keep it to 200 characters.'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(later).onPressed, isNull);
      expect(await quests(tester), isEmpty);
      await closeDatabase(tester, db);
    },
  );
}
