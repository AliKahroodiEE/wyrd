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

  Future<void> expectNoReward(WidgetTester tester) async {
    expect(await tester.runAsync(() => db.select(db.completions).get()), isEmpty);
    expect(await tester.runAsync(() => db.select(db.evaluations).get()), isEmpty);
    expect(await tester.runAsync(() => db.select(db.ledgerEntries).get()), isEmpty);
  }

  Future<void> expectOneReward(WidgetTester tester) async {
    final quest = (await quests(tester)).single;
    final completion = (await tester.runAsync(() => db.select(db.completions).get()))!.single;
    final evaluation = (await tester.runAsync(() => db.select(db.evaluations).get()))!.single;
    final ledger = (await tester.runAsync(() => db.select(db.ledgerEntries).get()))!;
    expect(quest.status, 'completed');
    expect(completion.questId, quest.id);
    expect(completion.declaredMinutes, 15);
    expect(evaluation.completionId, completion.id);
    expect(ledger, isNotEmpty);
    expect(ledger.map((row) => row.completionId).toSet(), {completion.id});
    expect(ledger.map((row) => row.attribute).toSet(), hasLength(ledger.length));
    expect(ledger.fold(0, (xp, row) => xp + row.amount), evaluation.totalXp);
  }

  Future<void> confirmEffort(WidgetTester tester) async {
    await tester.enterText(find.widgetWithText(TextField, 'How many minutes did it take?'), '15');
    await tapVisible(tester, find.text('Seal'));
  }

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
    await expectNoReward(tester);

    await tapVisible(tester, completeNow);
    await confirmEffort(tester);
    expect(find.text('Deed recorded'), findsOneWidget);
    expect((await quests(tester)).single.title, 'Study electronics');
    await expectOneReward(tester);
    await tapVisible(tester, find.text('Done'));
    expect(find.text('How growth works'), findsOneWidget);
    await closeDatabase(tester, db);
  });

  testWidgets('interruption after inserting the first quest rolls back and retry rewards once', (tester) async {
    await reachFirstQuest(tester);
    await tester.enterText(titleField, 'Study electronics');
    await tester.pump();
    await tester.runAsync(
      () => db.customStatement('''
      CREATE TRIGGER interrupt_completion BEFORE INSERT ON completions
      WHEN EXISTS (SELECT 1 FROM quests WHERE id = NEW.quest_id)
      BEGIN SELECT RAISE(ABORT, 'interrupted after quest insert'); END
    '''),
    );

    await tapVisible(tester, completeNow);
    await confirmEffort(tester);
    expect(find.text('Deed recorded'), findsNothing);
    expect(tester.widget<TextField>(titleField).controller!.text, 'Study electronics');
    expect(await quests(tester), isEmpty);
    await expectNoReward(tester);
    expect(await tester.runAsync(() => db.select(db.outboxEntries).get()), isEmpty);

    await tester.runAsync(() => db.customStatement('DROP TRIGGER interrupt_completion'));
    await tapVisible(tester, completeNow);
    await confirmEffort(tester);
    expect(find.text('Deed recorded'), findsOneWidget);
    await expectOneReward(tester);
    final outbox = (await tester.runAsync(() => db.select(db.outboxEntries).get()))!;
    expect(outbox.map((row) => row.entity), ['quest', 'completion', 'quest']);
    await closeDatabase(tester, db);
  });

  testWidgets('a guest can reach the first quest directly and go back to setup', (tester) async {
    await pumpQuestPage(tester, db, const OnboardingScreen());
    await tapVisible(tester, find.text('English'));
    await tapVisible(tester, find.text('Go to my first quest'));
    expect(find.text('Swear your first quest'), findsOneWidget);
    await tapVisible(tester, find.byTooltip('Back'));
    expect(find.text('Name your character'), findsOneWidget);
    expect(await quests(tester), isEmpty);
    await closeDatabase(tester, db);
  });

  testWidgets('the Persian effort and receipt remain operable with larger text', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fa', 'IR')];
    tester.platformDispatcher.textScaleFactorTestValue = 1.7;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpQuestPage(tester, db, const OnboardingScreen(), locale: const Locale('fa'), size: const Size(320, 640));
    await tapVisible(tester, find.text('فارسی'));
    final skip = find.text('رفتن به نخستین مأموریت');
    final skipTarget = tester.getSize(find.ancestor(of: skip, matching: find.byType(TextButton)));
    expect(skipTarget.height, greaterThanOrEqualTo(48));
    await tapVisible(tester, skip);
    const title = 'مطالعه Flutter — ۳۰ دقیقه';
    await tester.enterText(titleField, title);
    await tester.pump();
    await tapVisible(tester, find.text('انجامش داده‌ام — همین حالا مُهرش کن'));

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.pump();
    final seal = find.widgetWithText(FilledButton, 'مُهر کن');
    await tester.ensureVisible(seal);
    await tester.pump();
    expect(tester.getRect(seal).bottom, lessThanOrEqualTo(640 - 260));
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pump();
    await tapVisible(tester, seal);
    final receipt = find.text('کردار ثبت شد');
    expect(receipt, findsOneWidget);
    expect(Directionality.of(tester.element(receipt)), TextDirection.rtl);
    expect(find.text('چرا این پاداش؟'), findsOneWidget);
    expect(find.text(title), findsWidgets);
    expect(tester.takeException(), isNull);
    await tapVisible(tester, find.text('تمام'));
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
    final quest = (await quests(tester)).single;
    expect(quest.title, 'a' * 200);
    expect(quest.status, 'active');
    await expectNoReward(tester);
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
