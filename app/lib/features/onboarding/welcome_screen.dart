import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../data/remote/backend.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../design/components/background.dart';
import '../../design/components/game.dart';
import '../../design/tokens.dart';
import '../auth/auth_errors.dart';
import '../auth/auth_gateway.dart';
import '../auth/sign_out.dart';
import '../settings/theme_picker.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canSignIn = ref.watch(authGatewayProvider) != null;
    final loading = ref.watch(currentUserProvider).isLoading;
    return _EntryScreen(
      icon: Icons.castle_outlined,
      title: l10n.appName,
      body: l10n.welcomeChoiceBody,
      actions: [
        if (canSignIn)
          GlowButton(
            label: l10n.welcomeSignIn,
            icon: Icons.login_rounded,
            onPressed: loading ? null : () => context.push('/auth'),
          ),
        OutlinedButton(
          onPressed: loading ? null : () => context.go('/onboarding?guest=1'),
          child: Text(l10n.welcomeGuest),
        ),
      ],
    );
  }
}

class RestoreAccountScreen extends ConsumerWidget {
  const RestoreAccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final gateway = ref.watch(authGatewayProvider);
    final failed = ref.watch(accountRestoreProvider) == AccountRestore.failed;
    return _EntryScreen(
      icon: Icons.sync_rounded,
      title: l10n.restoreAccountTitle,
      body: failed ? l10n.restoreAccountFailed : l10n.restoreAccountBody,
      actions: [
        if (failed)
          FilledButton(
            onPressed: () {
              ref.read(accountRestoreProvider.notifier).set(AccountRestore.waiting);
              ref.invalidate(syncCoordinatorProvider);
            },
            child: Text(l10n.actionRetry),
          )
        else
          const LinearProgressIndicator(),
        if (gateway != null)
          TextButton(
            onPressed: () async {
              try {
                await signOutDevice(ref, gateway);
              } on Object catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(authErrorMessage(l10n, error))));
              }
            },
            child: Text(l10n.signOut),
          ),
      ],
    );
  }
}

class _EntryScreen extends StatelessWidget {
  const _EntryScreen({required this.icon, required this.title, required this.body, required this.actions});

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(AppSpace.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(alignment: AlignmentDirectional.centerEnd, child: ThemeMenuButton()),
                    const SizedBox(height: AppSpace.xxl),
                    Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.sunken,
                          border: Border.all(color: palette.accent),
                          boxShadow: AppShadows.glow(palette.accent),
                        ),
                        child: SizedBox.square(dimension: 100, child: Icon(icon, size: 48, color: palette.accent)),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    Text(title, textAlign: TextAlign.center, style: text.displaySmall),
                    const SizedBox(height: AppSpace.md),
                    Text(body, textAlign: TextAlign.center, style: text.bodyLarge),
                    const SizedBox(height: AppSpace.xxl),
                    for (final action in actions) ...[action, const SizedBox(height: AppSpace.md)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
