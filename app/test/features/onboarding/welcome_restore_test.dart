import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;
import 'package:wyrd/app/app.dart';
import 'package:wyrd/app/providers.dart';
import 'package:wyrd/data/ai/ai_settings_repository.dart';
import 'package:wyrd/data/db/database.dart';
import 'package:wyrd/data/remote/backend.dart';
import 'package:wyrd/data/remote/remote_api.dart';
import 'package:wyrd/data/sync/sync_coordinator.dart';
import 'package:wyrd/features/onboarding/onboarding_screen.dart';
import 'package:wyrd/features/auth/auth_gateway.dart';

import '../auth/fake_auth_gateway.dart' show FakeAuthGateway;
import '../quests/quest_harness.dart' show closeDatabase, memoryDatabase, settle;

const _user = User(
  id: '00000000-0000-4000-8000-00000000000a',
  appMetadata: {},
  userMetadata: {},
  aud: 'authenticated',
  createdAt: '2026-11-04T00:00:00Z',
);

class _RestoreApi extends Fake implements RemoteApi {
  final pullResponse = Completer<Map<String, Object?>>();
  final pushed = <Map<String, Object?>>[];

  @override
  Future<Map<String, Object?>> pull(int cursor, {int? maxRows}) => pullResponse.future;

  @override
  Future<void> updateProfile(Map<String, Object?> fields) async {}

  @override
  Future<void> updateNotificationPrefs(Map<String, Object?> prefs) async {}

  @override
  Future<List<Map<String, Object?>>> push(List<Map<String, Object?>> changes) async {
    pushed.addAll(changes);
    return [];
  }
}

Future<void> _launch(WidgetTester tester, AppDatabase db, {User? user, _RestoreApi? api}) async {
  const timezone = MethodChannel('flutter_timezone');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(timezone, (_) async => 'UTC');
  addTearDown(() => messenger.setMockMethodCallHandler(timezone, null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        currentUserProvider.overrideWith((ref) => Stream.value(user)),
        authGatewayProvider.overrideWithValue(FakeAuthGateway()),
        aiSettingsRepositoryProvider.overrideWithValue(AiSettingsRepository(db, MemoryKeyStore())),
        syncApiProvider.overrideWithValue(api),
      ],
      child: const WyrdApp(),
    ),
  );
  await settle(tester);
}

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('first launch offers sign-in or guest before onboarding', (tester) async {
    final db = memoryDatabase();
    await _launch(tester, db);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.text('Your account'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.text('Continue as guest'));
    await settle(tester);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect((await tester.runAsync(() => db.select(db.quests).get()))!, isEmpty);
    await closeDatabase(tester, db);
  });

  for (final returning in [true, false]) {
    testWidgets('${returning ? 'existing' : 'new'} account waits for the first pull', (tester) async {
      final db = memoryDatabase();
      final api = _RestoreApi();
      await _launch(tester, db, user: _user, api: api);
      expect(find.text('Restoring your account'), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);

      api.pullResponse.complete({
        'cursor': 1,
        'has_more': false,
        'changes': {
          'quests': [
            if (returning) {'id': '11111111-1111-4111-8111-111111111111', 'title': 'My existing quest'},
          ],
        },
      });
      await settle(tester);
      expect(find.byType(OnboardingScreen), returning ? findsNothing : findsOneWidget);
      expect(find.text('Restoring your account'), findsNothing);
      final quests = (await tester.runAsync(() => db.select(db.quests).get()))!;
      expect(quests.map((quest) => quest.title), returning ? ['My existing quest'] : isEmpty);
      expect(api.pushed, isEmpty);
      await closeDatabase(tester, db);
    });
  }
}
