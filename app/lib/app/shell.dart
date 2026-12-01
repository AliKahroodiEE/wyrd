import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/components/background.dart';
import '../design/components/theme_artwork.dart';
import '../design/components/game.dart';
import '../design/tokens.dart';
import '../design/theme_design.dart';
import '../features/settings/theme_picker.dart';
import 'providers.dart';

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Adaptive navigation shell (ux-spec §2): bottom bar on compact widths,
/// a rail on medium widths and a full sidebar on expanded widths. The
/// start edge follows text direction, so everything mirrors in RTL.
/// The backdrop gradient is painted once here behind all destinations.
class AdaptiveShell extends ConsumerWidget {
  const AdaptiveShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

  void _newQuest(BuildContext context) => context.push('/quest/new');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final destinations = [
      _Destination(Icons.shield_outlined, Icons.shield_rounded, l10n.navCharacter),
      _Destination(Icons.flag_outlined, Icons.flag_rounded, l10n.navQuests),
      _Destination(Icons.groups_2_outlined, Icons.groups_2_rounded, l10n.navGuilds),
      _Destination(Icons.auto_stories_outlined, Icons.auto_stories_rounded, l10n.navChronicle),
    ];
    final widthClass = WidthClass.of(MediaQuery.sizeOf(context).width);

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyN): () => _newQuest(context),
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () => _go(0),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () => _go(1),
      const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () => _go(2),
      const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () => _go(3),
      const SingleActivator(LogicalKeyboardKey.comma, meta: true): () => context.push('/settings'),
      const SingleActivator(LogicalKeyboardKey.comma, control: true): () => context.push('/settings'),
    };

    final Widget body;
    switch (widthClass) {
      case WidthClass.compact:
        body = Scaffold(
          backgroundColor: Colors.transparent,
          body: shell,
          floatingActionButton: shell.currentIndex <= 1
              ? GlowFab(tooltip: l10n.quickAdd, onPressed: () => _newQuest(context))
              : null,
          bottomNavigationBar: _FloatingNavBar(destinations: destinations, selected: shell.currentIndex, onSelect: _go),
        );
      case WidthClass.medium:
        body = Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpace.md),
                  child: GlowFab(tooltip: l10n.quickAdd, onPressed: () => _newQuest(context)),
                ),
                trailing: Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: AppSpace.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ThemeMenuButton(iconSize: 22),
                          IconButton(
                            tooltip: l10n.navSettings,
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: () => context.push('/settings'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        );
      case WidthClass.expanded:
        body = Scaffold(
          backgroundColor: Colors.transparent,
          body: Row(
            children: [
              _Sidebar(
                destinations: destinations,
                selected: shell.currentIndex,
                onSelect: _go,
                onNewQuest: () => _newQuest(context),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        );
    }
    return CallbackShortcuts(
      bindings: shortcuts,
      child: Focus(
        autofocus: true,
        child: AppBackground(
          reducedEffects: ref.watch(profileProvider.select((p) => p.value?.reducedEffects ?? false)),
          child: body,
        ),
      ),
    );
  }
}

/// A framed navigation plate that keeps Material's semantics and focus.
class _FloatingNavBar extends StatelessWidget {
  const _FloatingNavBar({required this.destinations, required this.selected, required this.onSelect});

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = ThemeDesign.of(p.preset).frame(BorderSide(color: p.metal.withValues(alpha: .66)), scale: .8);
    return SafeArea(
      top: false,
      // Symmetric, so it needs no direction.
      minimum: const EdgeInsets.symmetric(horizontal: AppSpace.md).copyWith(bottom: AppSpace.md),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          gradient: p.surfaceGradient,
          shape: shape,
          shadows: p.isDark
              ? const [BoxShadow(color: Color(0x8C000000), blurRadius: 28, offset: Offset(0, 12), spreadRadius: -10)]
              : p.cardShadow,
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: shape, textDirection: Directionality.of(context)),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: ThemeEngraving(preset: p.preset, color: p.metal.withValues(alpha: .48)),
                  ),
                ),
              ),
              // Keep the indicator and labels inside the trim, including the
              // corner ornaments and the side engraving on Slytherin.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: NavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: onSelect,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The wordmark in Cinzel with an ember gradient.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 26});
  final double size;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: (r) => context.palette.actionDiagonal.createShader(r, textDirection: Directionality.of(context)),
    child: Text(
      context.l10n.appName,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size, color: Colors.white),
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.onNewQuest,
  });

  final List<_Destination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onNewQuest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final preset = p.preset;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: p.surfaceGradient,
        border: BorderDirectional(end: BorderSide(color: p.metal.withValues(alpha: .48))),
      ),
      child: SizedBox(
        width: 256,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(AppSpace.xl, AppSpace.xl, AppSpace.xl, AppSpace.lg),
                child: Wordmark(),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.lg),
                child: GlowButton(label: l10n.quickAdd, icon: Icons.add_rounded, onPressed: onNewQuest),
              ),
              const SizedBox(height: AppSpace.lg),
              for (var i = 0; i < destinations.length; i++)
                _SidebarItem(destination: destinations[i], selected: i == selected, onTap: () => onSelect(i)),
              Expanded(
                child: LayoutBuilder(
                  builder: (_, constraints) => constraints.maxHeight < 100
                      ? const SizedBox.shrink()
                      : Center(
                          child: preset == null
                              ? CustomPaint(
                                  painter: SealEngraving(p.metal.withValues(alpha: .52)),
                                  child: SizedBox.square(
                                    dimension: 90,
                                    child: Icon(Icons.auto_stories_outlined, color: p.metal, size: 30),
                                  ),
                                )
                              : SizedBox(width: 152, height: 91, child: ThemeArtwork(preset: preset)),
                        ),
                ),
              ),
              const Padding(
                padding: EdgeInsetsDirectional.fromSTEB(AppSpace.lg, 0, AppSpace.lg, AppSpace.md),
                child: ThemeSegments(),
              ),
              const Divider(),
              _SidebarItem(
                destination: _Destination(Icons.settings_outlined, Icons.settings, l10n.navSettings),
                selected: false,
                onTap: () => context.push('/settings'),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.destination, required this.selected, required this.onTap});

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.palette;
    final shape = ThemeDesign.of(p.preset)
        .frame(selected ? BorderSide(color: p.metal.withValues(alpha: .54)) : BorderSide.none, scale: .72);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.md, vertical: 2),
      child: Material(
        color: selected ? context.palette.selection : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Semantics(
            selected: selected,
            button: true,
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppMotion.base,
                  width: 3,
                  height: 22,
                  margin: const EdgeInsetsDirectional.only(start: 2),
                  color: selected ? p.metal : Colors.transparent,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.md, vertical: AppSpace.md),
                  child: Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    color: selected ? p.metal : p.inkMuted,
                    size: 21,
                  ),
                ),
                Text(
                  destination.label,
                  style: text.labelLarge?.copyWith(color: selected ? context.palette.ink : context.palette.inkSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
