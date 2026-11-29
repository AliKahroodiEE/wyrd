import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../design/theme.dart';
import '../../design/theme_style.dart';
import '../../design/tokens.dart';
import '../../l10n/generated/app_localizations.dart';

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

  String _houseLabel(AppLocalizations l10n, HouseTheme house) => switch (house) {
    HouseTheme.gryffindor => l10n.themeGryffindor,
    HouseTheme.slytherin => l10n.themeSlytherin,
    HouseTheme.ravenclaw => l10n.themeRavenclaw,
    HouseTheme.hufflepuff => l10n.themeHufflepuff,
  };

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
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.xs,
          children: [
            ChoiceChip(
              label: Text(l10n.themeOriginal),
              selected: library.active == null,
              onSelected: (_) => select(null),
            ),
            for (final house in HouseTheme.values)
              ChoiceChip(
                avatar: _Swatch(house.style.accent),
                label: Text(_houseLabel(l10n, house)),
                selected: library.selected == house.name,
                onSelected: (_) => select(house.name),
              ),
          ],
        ),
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
