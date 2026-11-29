import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../design/theme.dart';
import '../../design/theme_style.dart';
import '../../design/tokens.dart';

class ThemeLibraryPicker extends ConsumerWidget {
  const ThemeLibraryPicker({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, ThemeLibrary library, [CustomTheme? theme]) async {
    final repository = ref.read(settingsRepositoryProvider);
    final saved = await showDialog<CustomTheme>(
      context: context,
      builder: (_) => _ThemeEditor(theme: theme, startingStyle: library.active),
    );
    if (saved == null) return;
    await repository.updateThemes(
      (current) => ThemeLibrary(
        selected: saved.id,
        custom: [
          for (final item in current.custom) item.id == saved.id ? saved : item,
          if (!current.custom.any((item) => item.id == saved.id)) saved,
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CustomTheme theme) async {
    final l10n = context.l10n;
    final repository = ref.read(settingsRepositoryProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.themeDeleteTitle),
        content: Text(theme.name),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.actionDelete)),
        ],
      ),
    );
    if (confirmed != true) return;
    await repository.updateThemes(
      (library) => ThemeLibrary(
        selected: library.selected == theme.id ? null : library.selected,
        custom: [
          for (final item in library.custom)
            if (item.id != theme.id) item,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final library = ref.watch(themeLibraryProvider).value ?? const ThemeLibrary();
    final repository = ref.read(settingsRepositoryProvider);
    final text = Theme.of(context).textTheme;
    Future<void> select(String? id) =>
        repository.updateThemes((current) => ThemeLibrary(selected: id, custom: current.custom));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.themePresets, style: text.labelMedium),
        const SizedBox(height: AppSpace.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ChoiceChip(
            label: Text(l10n.themeOriginal),
            selected: library.active == null,
            onSelected: (_) => select(null),
          ),
        ),
        for (final pack in ThemePack.values)
          _PresetPack(key: PageStorageKey(pack), pack: pack, selected: library.selected, onSelected: select),
        const SizedBox(height: AppSpace.lg),
        Text(l10n.themeCustomHeading, style: text.labelMedium),
        for (final theme in library.custom)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            leading: _Swatch(theme.style.accent, size: 30),
            title: Text(theme.name, maxLines: 2, overflow: TextOverflow.ellipsis),
            selected: library.selected == theme.id,
            selectedColor: context.palette.accent,
            onTap: () => select(theme.id),
            trailing: Wrap(
              spacing: AppSpace.xs,
              children: [
                IconButton(
                  tooltip: l10n.actionEdit,
                  onPressed: () => _edit(context, ref, library, theme),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.actionDelete,
                  onPressed: () => _delete(context, ref, theme),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpace.sm),
        OutlinedButton.icon(
          onPressed: () => _edit(context, ref, library),
          icon: const Icon(Icons.palette_outlined),
          label: Text(l10n.themeCreate),
        ),
      ],
    );
  }
}

class _PresetPack extends StatelessWidget {
  const _PresetPack({super.key, required this.pack, required this.selected, required this.onSelected});

  final ThemePack pack;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final presets = ThemePreset.values.where((preset) => preset.pack == pack);
    final (title, icon) = switch (pack) {
      ThemePack.hogwarts => (l10n.themePackHogwarts, Icons.auto_fix_high_rounded),
      ThemePack.avatar => (l10n.themePackAvatar, Icons.air_rounded),
      ThemePack.middleEarth => (l10n.themePackMiddleEarth, Icons.landscape_outlined),
      ThemePack.starWars => (l10n.themePackStarWars, Icons.auto_awesome_outlined),
    };
    return ExpansionTile(
      tilePadding: EdgeInsetsDirectional.zero,
      childrenPadding: const EdgeInsetsDirectional.only(bottom: AppSpace.md),
      initiallyExpanded: presets.any((preset) => preset.name == selected),
      leading: Icon(icon, color: context.palette.accent),
      title: Text(title),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final minimumWidth = MediaQuery.textScalerOf(context).scale(145);
            final available = ((constraints.maxWidth + AppSpace.sm) / (minimumWidth + AppSpace.sm)).floor();
            final columns = available >= presets.length
                ? presets.length
                : available >= 2
                ? 2
                : 1;
            final width = (constraints.maxWidth - (columns - 1) * AppSpace.sm) / columns;
            return SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final preset in presets)
                    SizedBox(
                      width: width,
                      child: _PresetCard(
                        preset: preset,
                        selected: selected == preset.name,
                        onTap: () => onSelected(preset.name),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _PresetCard extends StatelessWidget {
  const _PresetCard({required this.preset, required this.selected, required this.onTap});

  final ThemePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final (label, icon) = switch (preset) {
      ThemePreset.gryffindor => (l10n.themeGryffindor, Icons.shield_outlined),
      ThemePreset.slytherin => (l10n.themeSlytherin, Icons.bolt_outlined),
      ThemePreset.ravenclaw => (l10n.themeRavenclaw, Icons.auto_stories_outlined),
      ThemePreset.hufflepuff => (l10n.themeHufflepuff, Icons.grass_rounded),
      ThemePreset.waterTribe => (l10n.themeWaterTribe, Icons.water_drop_outlined),
      ThemePreset.earthKingdom => (l10n.themeEarthKingdom, Icons.terrain_rounded),
      ThemePreset.fireNation => (l10n.themeFireNation, Icons.local_fire_department_outlined),
      ThemePreset.airNomads => (l10n.themeAirNomads, Icons.air_rounded),
      ThemePreset.shire => (l10n.themeShire, Icons.eco_outlined),
      ThemePreset.rivendell => (l10n.themeRivendell, Icons.forest_outlined),
      ThemePreset.mordor => (l10n.themeMordor, Icons.volcano_outlined),
      ThemePreset.jedi => (l10n.themeJedi, Icons.light_mode_outlined),
      ThemePreset.sith => (l10n.themeSith, Icons.dark_mode_outlined),
      ThemePreset.tatooine => (l10n.themeTatooine, Icons.wb_sunny_outlined),
    };
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? palette.accentContainer : palette.sunken,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.softAll,
          side: BorderSide(color: selected ? palette.accent : palette.hairline, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  height: 52,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final base in [Palette.light, Palette.dark])
                        Expanded(
                          child: _PaletteSample(palette: base.styled(preset.style), icon: icon),
                        ),
                    ],
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
                  child: Row(
                    children: [
                      Expanded(child: Text(label, style: Theme.of(context).textTheme.labelLarge)),
                      if (selected) ...[
                        const SizedBox(width: AppSpace.xs),
                        Icon(Icons.check_rounded, size: 18, color: palette.accent),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteSample extends StatelessWidget {
  const _PaletteSample({required this.palette, required this.icon});

  final Palette palette;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: palette.canvas,
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backdrop),
      child: Center(
        child: Container(
          padding: const EdgeInsetsDirectional.all(AppSpace.xs),
          decoration: BoxDecoration(
            gradient: palette.surfaceGradient,
            borderRadius: AppRadius.sharpAll,
            border: Border.all(color: palette.hairline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: palette.accent, size: 15),
              const SizedBox(width: AppSpace.xs),
              DecoratedBox(
                decoration: BoxDecoration(gradient: palette.actionGradient, borderRadius: AppRadius.pillAll),
                child: const SizedBox(width: 16, height: 4),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, {this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(color: context.palette.inkMuted),
    ),
    child: SizedBox.square(dimension: size),
  );
}

class _ThemeEditor extends StatefulWidget {
  const _ThemeEditor({this.theme, this.startingStyle});

  final CustomTheme? theme;
  final ThemeStyle? startingStyle;

  @override
  State<_ThemeEditor> createState() => _ThemeEditorState();
}

class _ThemeEditorState extends State<_ThemeEditor> {
  late final _name = TextEditingController(text: widget.theme?.name);
  static const _original = ThemeStyle(
    accent: AppColors.crimson,
    highlight: AppColors.emberGlow,
    tint: Color(0xFF343150),
  );
  late final _startingStyle = widget.theme?.style ?? widget.startingStyle ?? _original;
  late final _accent = TextEditingController(text: _hex(_startingStyle.accent));
  late final _highlight = TextEditingController(text: _hex(_startingStyle.highlight));
  late final _tint = TextEditingController(text: _hex(_startingStyle.tint));
  Brightness? _previewBrightness;

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color? _parse(String value) {
    final hex = value.trim().replaceFirst(RegExp('^#'), '');
    if (!RegExp(r'^[a-fA-F0-9]{6}$').hasMatch(hex)) return null;
    return Color(0xFF000000 | int.parse(hex, radix: 16));
  }

  @override
  void dispose() {
    _name.dispose();
    _accent.dispose();
    _highlight.dispose();
    _tint.dispose();
    super.dispose();
  }

  Future<void> _chooseColor(String label, TextEditingController controller, Color initial) async {
    final l10n = context.l10n;
    var color = HSLColor.fromColor(initial);
    final selected = await showDialog<Color>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          Widget slider(String label, double value, ValueChanged<double> change, {double max = 1}) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label),
              Slider(
                value: value,
                max: max,
                semanticFormatterCallback: (value) => '$label ${(100 * value / max).round()}%',
                onChanged: change,
              ),
            ],
          );
          return AlertDialog(
            scrollable: true,
            title: Text(label),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: _Swatch(color.toColor(), size: 44)),
                const SizedBox(height: AppSpace.md),
                slider(l10n.themeHue, color.hue, (v) => update(() => color = color.withHue(v)), max: 360),
                slider(l10n.themeSaturation, color.saturation, (v) => update(() => color = color.withSaturation(v))),
                slider(l10n.themeLightness, color.lightness, (v) => update(() => color = color.withLightness(v))),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
              FilledButton(onPressed: () => Navigator.pop(context, color.toColor()), child: Text(l10n.actionContinue)),
            ],
          );
        },
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => controller.text = _hex(selected));
  }

  Widget _colorField(String label, TextEditingController controller, Color? color) => TextField(
    controller: controller,
    textDirection: TextDirection.ltr,
    autocorrect: false,
    enableSuggestions: false,
    decoration: InputDecoration(
      labelText: label,
      hintText: '#9C2738',
      errorText: color == null ? context.l10n.themeHexError : null,
      suffixIcon: IconButton(
        tooltip: label,
        onPressed: () => _chooseColor(label, controller, color ?? AppColors.crimson),
        icon: _Swatch(color ?? Colors.transparent),
      ),
    ),
    onChanged: (_) => setState(() {}),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = _parse(_accent.text);
    final highlight = _parse(_highlight.text);
    final tint = _parse(_tint.text);
    final style = accent == null || highlight == null || tint == null
        ? null
        : ThemeStyle(accent: accent, highlight: highlight, tint: tint);
    final brightness = _previewBrightness ?? Theme.of(context).brightness;
    final preview = (brightness == Brightness.dark ? Palette.dark : Palette.light).styled(style);
    final localTheme = buildAppTheme(Localizations.localeOf(context), preview);
    return AlertDialog(
      scrollable: true,
      constraints: const BoxConstraints(maxWidth: 460),
      title: Text(widget.theme == null ? l10n.themeCreate : l10n.themeEdit),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              maxLength: 40,
              decoration: InputDecoration(labelText: l10n.themeName),
              onChanged: (_) => setState(() {}),
            ),
            _colorField(l10n.themeAccent, _accent, accent),
            const SizedBox(height: AppSpace.md),
            _colorField(l10n.themeHighlight, _highlight, highlight),
            const SizedBox(height: AppSpace.md),
            _colorField(l10n.themeTint, _tint, tint),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                Expanded(child: Text(l10n.themePreview)),
                IconButton(
                  isSelected: brightness == Brightness.light,
                  tooltip: l10n.themeLight,
                  icon: const Icon(Icons.light_mode_outlined),
                  onPressed: () => setState(() => _previewBrightness = Brightness.light),
                ),
                IconButton(
                  isSelected: brightness == Brightness.dark,
                  tooltip: l10n.themeDark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  onPressed: () => setState(() => _previewBrightness = Brightness.dark),
                ),
              ],
            ),
            Theme(
              data: localTheme,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: preview.surfaceGradient,
                  borderRadius: AppRadius.softAll,
                  border: Border.all(color: preview.hairline),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpace.lg),
                  child: Wrap(
                    spacing: AppSpace.md,
                    runSpacing: AppSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Swatch(preview.flame),
                      Text(l10n.appName, style: localTheme.textTheme.titleLarge),
                      DecoratedBox(
                        decoration: BoxDecoration(gradient: preview.actionGradient, borderRadius: AppRadius.pillAll),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpace.md,
                            vertical: AppSpace.sm,
                          ),
                          child: Text(
                            l10n.themeSampleAction,
                            style: localTheme.textTheme.labelLarge?.copyWith(color: preview.onAction),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.actionCancel)),
        FilledButton(
          onPressed: style == null || _name.text.trim().isEmpty
              ? null
              : () => Navigator.pop(
                  context,
                  CustomTheme(
                    id: widget.theme?.id ?? 'custom:${const Uuid().v4()}',
                    name: _name.text.trim(),
                    style: style,
                  ),
                ),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
