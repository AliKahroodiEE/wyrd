import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:wyrd/app/app.dart';
import 'package:wyrd/app/providers.dart';
import 'package:wyrd/app/router.dart';
import 'package:wyrd/core/locale/regional_settings.dart';
import 'package:wyrd/data/db/database.dart';
import 'package:wyrd/data/models.dart';
import 'package:wyrd/data/remote/backend.dart';
import 'package:wyrd/data/repositories/progression_repository.dart';
import 'package:wyrd/data/repositories/quest_repository.dart';
import 'package:wyrd/data/repositories/settings_repository.dart';
import 'package:wyrd/data/sync/sync_coordinator.dart';
import 'package:wyrd/design/components/hogwarts_artwork.dart';
import 'package:wyrd/design/components/progress.dart';
import 'package:wyrd/design/components/seal.dart';
import 'package:wyrd/design/theme_style.dart';
import 'package:wyrd/design/components/theme_artwork.dart';
import 'package:wyrd/design/sigils.dart';
import 'package:wyrd/features/character/profile_banner.dart';

import '../features/quests/quest_harness.dart' show settle;

/// [locale] pins the app language; null follows the (test) device.
Future<AppDatabase> _seeded(Locale? locale, {ThemePreference theme = ThemePreference.system}) async {
  final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
  final settings = SettingsRepository(db);
  await settings.saveProfile(UserProfile(characterName: 'Arin', onboardingComplete: true, theme: theme));
  if (locale != null) await settings.saveRegionalPrefs(RegionalPrefs(language: locale.languageCode));
  await QuestRepository(db).create(const QuestDraft(title: 'Study electronics 90m'));
  return db;
}

Future<void> _pump(WidgetTester tester, AppDatabase db, {Size size = const Size(400, 860)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db), initialOnboardedProvider.overrideWithValue(true)],
      child: const WyrdApp(),
    ),
  );
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('character sheet renders in English, left to right', (tester) async {
    final db = await tester.runAsync(() => _seeded(const Locale('en')));
    await _pump(tester, db!);
    expect(find.text('Arin'), findsOneWidget);
    expect(find.text('Strength'), findsOneWidget);
    expect(find.text('Study electronics 90m'), findsOneWidget);
    final dir = tester.widget<Directionality>(find.byType(Directionality).first);
    expect(dir.textDirection, TextDirection.ltr);
    await tester.runAsync(db.close);
  });

  testWidgets('character sheet renders in Persian, right to left', (tester) async {
    final db = await tester.runAsync(() => _seeded(const Locale('fa')));
    await _pump(tester, db!);
    expect(find.text('قدرت'), findsOneWidget);
    expect(find.text('شخصیت'), findsWidgets);
    final scaffold = find.byType(Scaffold).first;
    expect(Directionality.of(tester.element(scaffold)), TextDirection.rtl);
    await tester.runAsync(db.close);
  });

  testWidgets('Today identifies the next quest and distinguishes a completed quest', (tester) async {
    final db = (await tester.runAsync(() async {
      final db = await _seeded(const Locale('en'));
      final quest = await QuestRepository(db).create(const QuestDraft(title: 'Read ten pages'));
      await ProgressionRepository(db).complete(quest, declaredMinutes: 15);
      return db;
    }))!;
    await _pump(tester, db, size: const Size(320, 720));
    expect(find.text('To do'), findsOneWidget);
    expect(find.text('Tap the seal when you finish a quest.'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Study electronics 90m')).dy,
      lessThan(tester.getTopLeft(find.text('Read ten pages').first).dy),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('the receipt from Today covers the shell and its Done button can be tapped', (tester) async {
    final db = (await tester.runAsync(() => _seeded(const Locale('en'))))!;
    await _pump(tester, db);
    final seal = find.byType(SealCheckbox);
    await tester.ensureVisible(seal);
    await tester.tap(seal);
    await settle(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Seal'));
    await settle(tester);
    final done = find.widgetWithText(FilledButton, 'Done');
    final context = tester.element(done);
    expect(Navigator.of(context), same(Navigator.of(context, rootNavigator: true)));
    expect(done.hitTestable(), findsOneWidget);
    await tester.tap(done);
    await settle(tester);
    expect(find.text('Deed recorded'), findsNothing);
    expect(find.text('Completed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  for (final (locale, restore, language, characterName, shortcut) in [
    ('en', 'Restoring your account', 'English', 'Name your character', 'Go to my first quest'),
    ('fa', 'در حال بازیابی حساب', 'فارسی', 'نامی برای شخصیتت برگزین', 'رفتن به نخستین مأموریت'),
  ]) {
    testWidgets('fresh signed-in $locale still waits for restore and then shows character setup', (tester) async {
      final db = AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));
      await tester.runAsync(() => SettingsRepository(db).profile());
      tester.platformDispatcher.localesTestValue = [Locale(locale)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentUserProvider.overrideWith(
            (ref) => Stream.value(
              const User(
                id: 'fixture-user',
                appMetadata: {},
                userMetadata: {},
                aud: 'authenticated',
                createdAt: '2026-12-04T00:00:00Z',
              ),
            ),
          ),
        ],
      );
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const WyrdApp()));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(restore), findsOneWidget);
      expect(find.text(language), findsNothing);

      container.read(accountRestoreProvider.notifier).set(AccountRestore.ready);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final choice = find.text(language);
      await tester.ensureVisible(choice);
      await tester.tap(choice);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(characterName), findsOneWidget);
      expect(find.text(shortcut), findsNothing);
      await tester.pumpWidget(const SizedBox());
      container.dispose();
      await tester.runAsync(db.close);
    });
  }

  testWidgets('follows the device language when none was chosen', (tester) async {
    // German is unsupported, so the next preferred language wins.
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE'), Locale('fa', 'IR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final db = await tester.runAsync(() => _seeded(null));
    await _pump(tester, db!);
    expect(find.text('قدرت'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(Scaffold).first)), TextDirection.rtl);
    await tester.runAsync(db.close);
  });

  testWidgets('a chosen language wins over the device language', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fa', 'IR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final db = await tester.runAsync(() => _seeded(const Locale('en')));
    await _pump(tester, db!);
    expect(find.text('Strength'), findsOneWidget);
    await tester.runAsync(db.close);
  });

  testWidgets('light and dark themes follow the saved preference', (tester) async {
    for (final (pref, brightness) in [
      (ThemePreference.light, Brightness.light),
      (ThemePreference.dark, Brightness.dark),
    ]) {
      final db = await tester.runAsync(() => _seeded(const Locale('en'), theme: pref));
      await _pump(tester, db!);
      expect(Theme.of(tester.element(find.byType(Scaffold).first)).brightness, brightness);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(db.close);
    }
  });

  testWidgets('phone Settings opens outside the banner and changes appearance', (tester) async {
    final db = await tester.runAsync(() => _seeded(const Locale('en'), theme: ThemePreference.dark));
    await _pump(tester, db!);
    Brightness brightness() => Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
    expect(brightness(), Brightness.dark);
    final banner = find.byType(CharacterProfileBanner);
    expect(find.descendant(of: banner, matching: find.byType(IconButton)), findsNothing);
    expect(find.descendant(of: banner, matching: find.text('Settings')), findsNothing);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.byIcon(Icons.tune_rounded)), findsOneWidget);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('Light').last);
    await tester.tap(find.text('Light').last);
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(brightness(), Brightness.light);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('an installed theme retired from the library falls back to the original artwork', (tester) async {
    final db = (await tester.runAsync(() => _seeded(const Locale('en'))))!;
    final settings = SettingsRepository(db);
    await tester.runAsync(() => settings.updateThemes((_) => const ThemeLibrary(selected: 'rivendell')));
    await _pump(tester, db);

    expect(tester.widget<CharacterProfileBanner>(find.byType(CharacterProfileBanner)).house, isNull);
    expect(find.byType(HogwartsCrest), findsNothing);
    expect(tester.widget<PortraitSigil>(find.byType(PortraitSigil)).id, 'tower');
    final ornaments = tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((paint) => paint.painter);
    expect(ornaments.whereType<JournalPlate>().any((painter) => painter.preset == null), isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });

  testWidgets('expanded width shows the sidebar', (tester) async {
    final db = await tester.runAsync(() => _seeded(const Locale('en')));
    await _pump(tester, db!, size: const Size(1440, 900));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('New quest'), findsWidgets);
    await tester.runAsync(db.close);
  });

  testWidgets('all banners lead with their emblem and phone navigation stays inside its frame', (tester) async {
    final db = (await tester.runAsync(() => _seeded(const Locale('fa'), theme: ThemePreference.dark)))!;
    final settings = SettingsRepository(db);
    tester.platformDispatcher.textScaleFactorTestValue = 1.25;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, db, size: const Size(320, 720));
    final bannerOutlines = <String>{};
    for (final preset in <ThemePreset?>[null, ...ThemePreset.values]) {
      if (preset != null) {
        await tester.runAsync(() => settings.updateThemes((_) => ThemeLibrary(selected: preset.name)));
      }
      for (var frame = 0; frame < 8; frame++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      final house = HogwartsHouse.forPreset(preset);
      final banner = find.byType(CharacterProfileBanner);
      final symbol = house == null ? find.byType(PortraitSigil) : find.byType(HogwartsCrest);
      expect(tester.widget<CharacterProfileBanner>(banner).house, house);
      final name = tester.getRect(find.text('Arin'));
      final meter = find.descendant(of: banner, matching: find.byType(XpBar));
      final progress = tester.getRect(meter);
      final plaque = tester.element(meter).findAncestorWidgetOfExactType<ClipPath>()!;
      final outline = plaque.clipper!.getClip(const Size(280, 150));
      bannerOutlines.add(
        [
          for (var y = 2.0; y < 150; y += 4)
            for (var x = 2.0; x < 280; x += 4) outline.contains(Offset(x, y)) ? '1' : '0',
        ].join(),
      );
      // Persian places the start edge on the right, and keeps the emblem in
      // its own column both beside the name and beside the XP meter.
      expect(tester.getRect(symbol).left, greaterThan(name.right));
      expect(tester.getRect(symbol).left, greaterThan(progress.right));
      expect(tester.widget<PortraitSigil>(find.byType(PortraitSigil)).id, 'tower');
      expect(find.text('Study electronics 90m'), findsOneWidget);
      if (house != null) {
        expect(tester.widget<HogwartsCrest>(symbol).house, house);
        await tester.runAsync(() async {
          expect((await rootBundle.load(house.crestAsset)).lengthInBytes, greaterThan(1000));
        });
      }

      final navigation = find.byType(NavigationBar);
      final bar = tester.getRect(navigation);
      for (final item in tester.widgetList<NavigationDestination>(find.byType(NavigationDestination))) {
        final bounds = tester.getRect(find.byWidget(item));
        expect(bar.contains(bounds.center), isTrue);
        expect(bounds.width, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    }
    expect(bannerOutlines, hasLength(ThemePreset.values.length + 1));
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
