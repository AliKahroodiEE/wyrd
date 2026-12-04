import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wyrd_engine/wyrd_engine.dart';

import '../../app/providers.dart';
import '../../core/format/bidi.dart';
import '../../data/ai/ai_client.dart';
import '../../data/ai/ai_evaluator.dart';
import '../../data/models.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../data/repositories/progression_repository.dart';
import '../../design/components/motion.dart';
import '../../design/tokens.dart';
import '../../l10n/content.dart';
import '../rewards/reward_view.dart';
import '../settings/ai_provider_screen.dart' show aiErrorText;
import 'quest_limits.dart';
import 'quest_timer.dart';

/// Completes [quest]: asks for minutes (optional), runs the engine, then
/// reveals the reward. Returns the outcome, or null if cancelled.
Future<CompletionOutcome?> completeQuest(BuildContext context, WidgetRef ref, Quest quest) async {
  final tracked = ref.read(questTimerProvider.notifier).stop(quest.id);
  int? declared;
  if (tracked == null) {
    final input = await _askMinutes(context, title: quest.title, estimatedMinutes: quest.estimatedMinutes);
    if (input == null) return null;
    declared = input.minutes;
  }
  if (!context.mounted) return null;
  return _recordCompletion(
    context,
    ref,
    QuestDraft.fromQuest(quest),
    existing: quest,
    declared: declared,
    tracked: tracked,
  );
}

/// Creates and completes a new quest only after the effort sheet is confirmed.
/// Dismissing the sheet leaves the draft and database untouched.
Future<CompletionOutcome?> completeNewQuest(BuildContext context, WidgetRef ref, QuestDraft draft) async {
  final input = await _askMinutes(context, title: draft.title, estimatedMinutes: draft.estimatedMinutes);
  if (input == null || !context.mounted) return null;
  return _recordCompletion(context, ref, draft, declared: input.minutes, tracked: null);
}

Future<_MinutesInput?> _askMinutes(BuildContext context, {required String title, required int? estimatedMinutes}) =>
    showModalBottomSheet<_MinutesInput>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => _MinutesSheet(title: title, estimatedMinutes: estimatedMinutes),
    );

Future<CompletionOutcome?> _recordCompletion(
  BuildContext context,
  WidgetRef ref,
  QuestDraft draft, {
  Quest? existing,
  required int? declared,
  required int? tracked,
}) async {
  final profile = ref.read(profileProvider).value;
  final regional = ref.read(regionalProvider);
  final aiProposal = (profile?.aiEnabled ?? true) && context.mounted
      ? await _askOwnAi(context, ref, draft, declared: declared, tracked: tracked)
      : null;
  if (!context.mounted) return null;

  final progression = ref.read(progressionRepositoryProvider);
  final provisional = ref.read(provisionalCompletionsProvider);
  Future<CompletionOutcome?> record(Quest quest) => progression.complete(
    quest,
    declaredMinutes: declared,
    trackedMinutes: tracked,
    aiProposal: aiProposal,
    provisional: provisional,
    weeklyTarget: profile?.weeklyTarget ?? 4,
    firstWeekday: regional.firstWeekday,
  );

  // Keep the new quest, its completion and reward in one local commit.
  // AI and the receipt stay outside the transaction.
  final quests = ref.read(questRepositoryProvider);
  final outcome = existing != null
      ? await record(existing)
      : await ref.read(databaseProvider).transaction(() async => record(await quests.create(draft)));
  if (outcome == null || !context.mounted) return outcome;
  HapticFeedback.mediumImpact();
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => RewardSheet(outcome: outcome, questTitle: draft.title),
  );
  return outcome;
}

/// Offers to undo today's completion of a quest.
Future<void> confirmUndo(BuildContext context, WidgetRef ref, String completionId) async {
  final l10n = context.l10n;
  final ok = await ref.read(progressionRepositoryProvider).undo(completionId);
  if (!context.mounted || !ok) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.completionUndone)));
}

class _MinutesInput {
  const _MinutesInput(this.minutes);
  final int? minutes;
}

class _MinutesSheet extends ConsumerStatefulWidget {
  const _MinutesSheet({required this.title, required this.estimatedMinutes});
  final String title;
  final int? estimatedMinutes;

  @override
  ConsumerState<_MinutesSheet> createState() => _MinutesSheetState();
}

class _MinutesSheetState extends ConsumerState<_MinutesSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _minutes;

  @override
  void initState() {
    super.initState();
    // The plan, else a duration in the title; never one a completion cannot
    // hold (an estimate saved before estimates were checked, "30 hours").
    final guess = [
      widget.estimatedMinutes,
      HeuristicEvaluator.extractMinutes(HeuristicEvaluator.normaliseText(widget.title)),
    ].firstWhere(isEstimate, orElse: () => null);
    _minutes = TextEditingController(text: guess?.toString() ?? '');
  }

  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final minutes = parseMinutes(_minutes.text);
    // Zero, like no answer, leaves the plan to speak for the deed.
    Navigator.of(context).pop(_MinutesInput(minutes != null && minutes > 0 ? minutes : null));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = ref.fmt(context);
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: AppSpace.xl,
        end: AppSpace.xl,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpace.xl,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.completeSheetTitle, style: text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            UserText(widget.title, style: text.bodyMedium),
            const SizedBox(height: AppSpace.xl),
            TextFormField(
              controller: _minutes,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (v) => declaredMinutesError(v ?? '', l10n, f),
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.completeSheetMinutes,
                helperText: l10n.completeSheetMinutesHelp,
                helperMaxLines: 3,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            FilledButton(onPressed: _submit, child: Text(l10n.completeSheetConfirm)),
          ],
        ),
      ),
    );
  }
}

/// The reward reveal (ux-spec §3, "Completion and reward").
class RewardSheet extends ConsumerWidget {
  const RewardSheet({super.key, required this.outcome, required this.questTitle});

  final CompletionOutcome outcome;
  final String questTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final f = ref.fmt(context);
    final text = Theme.of(context).textTheme;
    final level = outcome.levelAfter;
    final banners = <String>[
      if (outcome.leveledUp) l10n.levelUp(f.number(level.step)),
      for (final e in outcome.rankUps.entries) l10n.rankUp(l10n.attributeName(e.key), f.number(e.value)),
      for (final a in outcome.newAchievements) l10n.achievementUnlocked(l10n.achievementName(a.id)),
      for (final a in outcome.newAchievements)
        if (a.titleId != null) l10n.titleUnlocked(l10n.titleName(a.titleId!)),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.xl, 0, AppSpace.xl, AppSpace.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rewardTitle, style: text.labelSmall),
            const SizedBox(height: AppSpace.xs),
            UserText(questTitle, style: text.titleMedium),
            const SizedBox(height: AppSpace.lg),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: outcome.result.totalXp.toDouble()),
              duration: motion(context, AppMotion.reveal),
              curve: AppMotion.emphasizedDecelerate,
              builder: (context, v, _) {
                final total = outcome.result.totalXp;
                final t = total <= 0 ? 1.0 : (v / total).clamp(0.0, 1.0);
                final p = context.palette;
                return Container(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.xl),
                  decoration: BoxDecoration(
                    // A radial burst that blooms with the count: celebratory, cheap.
                    gradient: RadialGradient(
                      radius: 0.5 + 0.4 * t,
                      colors: [
                        p.accent.withValues(alpha: p.isDark ? 0.34 : 0.2),
                        p.arcane.withValues(alpha: p.isDark ? 0.14 : 0.08),
                        p.arcane.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Transform.scale(
                    scale: 0.88 + 0.12 * t,
                    child: Text(
                      l10n.rewardTotal(f.number(v.round())),
                      style: text.displayLarge?.copyWith(color: p.ink, fontSize: 46),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpace.lg),
            Text(l10n.rewardWhy, style: text.titleSmall),
            const SizedBox(height: AppSpace.sm),
            RewardExplanation(
              result: outcome.result,
              proposal: outcome.proposal,
              provisional: outcome.provisional,
              showXpUnits: true,
            ),
            if (banners.isNotEmpty) const SizedBox(height: AppSpace.lg),
            for (final (i, b) in banners.indexed)
              Reveal(
                index: i + 2,
                child: Container(
                  margin: const EdgeInsetsDirectional.only(bottom: AppSpace.sm),
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm + 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.palette.gold.withValues(alpha: 0.22),
                        context.palette.arcane.withValues(alpha: 0.12),
                      ],
                    ),
                    borderRadius: AppRadius.softAll,
                    border: Border.all(color: context.palette.gold.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 18, color: context.palette.gold),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(child: Text(b, style: text.labelLarge)),
                    ],
                  ),
                ),
              ),
            if (banners.isNotEmpty) const SizedBox(height: AppSpace.md),
            const SizedBox(height: AppSpace.xl),
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpace.sm,
              children: [
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await confirmUndo(context, ref, outcome.completionId);
                  },
                  child: Text(l10n.actionUndo),
                ),
                FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.actionDone)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks the user's own AI provider (if configured) for a proposal, showing
/// a small progress dialog. Returns null when no provider is set or the
/// call fails; the built-in rules are then used and the user is told.
Future<EvaluationProposal?> _askOwnAi(
  BuildContext context,
  WidgetRef ref,
  QuestDraft draft, {
  required int? declared,
  required int? tracked,
}) async {
  final AiClient? client;
  try {
    client = await ref.read(aiSettingsRepositoryProvider).client();
  } on Object {
    return null; // secure storage unavailable on this platform/session
  }
  if (client == null || !context.mounted) return null;
  final l10n = context.l10n;
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: AppSpace.lg),
            Expanded(child: Text(l10n.aiInterpreting)),
          ],
        ),
      ),
    ),
  );
  try {
    final repo = ref.read(questRepositoryProvider);
    final parent = draft.parentId == null ? null : await repo.byId(draft.parentId!);
    final heuristicKey = HeuristicEvaluator.evaluate(HeuristicInput(title: draft.title, tier: draft.tier))
        .similarityKey;
    final similar = await ref
        .read(progressionRepositoryProvider)
        .similarCountSince(heuristicKey, DateTime.now().subtract(const Duration(days: 7)));
    final profile = ref.read(profileProvider).value;
    return await AiEvaluator(client).evaluate(
      AiEvaluationInput(
        title: draft.title,
        notes: draft.notes,
        tier: draft.tier,
        categoryHint: draft.category,
        declaredMinutes: declared,
        trackedMinutes: tracked,
        plannedMinutes: draft.estimatedMinutes,
        parentObjectiveTitle: parent?.title,
        similarCompletionsLast7Days: similar,
        outputLanguage: profile?.aiLocale ?? ref.read(regionalProvider).locale.languageCode,
      ),
    );
  } on AiException catch (e) {
    // Say why, so a refused key or a provider that doesn't serve the user's
    // country isn't mistaken for a passing hiccup. The provider's own words
    // stay in Settings, under Test connection.
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.aiFallbackUsedBecause(aiErrorText(l10n, e))), duration: const Duration(seconds: 8)),
    );
    return null;
  } on Object {
    messenger.showSnackBar(SnackBar(content: Text(l10n.aiFallbackUsed)));
    return null;
  } finally {
    navigator.pop();
  }
}
