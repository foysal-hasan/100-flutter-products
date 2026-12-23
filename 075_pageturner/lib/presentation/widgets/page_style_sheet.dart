import 'package:pageturner/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../library_context.dart';

class PageStyleSheet extends StatelessWidget {
  const PageStyleSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final cubit = context.read<SettingsCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Page style', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        Row(
          spacing: Gap.sm,
          children: [
            for (final theme in PageTheme.values)
              Expanded(
                child: _ThemeSwatch(
                  theme: theme,
                  isSelected: settings.theme == theme,
                  onTap: () => cubit.save(settings.copyWith(theme: theme)),
                ),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<PageFont>(
            showSelectedIcon: false,
            segments: [
              for (final font in PageFont.values)
                ButtonSegment(
                  value: font,
                  label: Text(
                    font.label,
                    style: TextStyle(fontFamily: font.family),
                  ),
                ),
            ],
            selected: {settings.font},
            onSelectionChanged: (s) =>
                cubit.save(settings.copyWith(font: s.first)),
          ),
        ),
        const SizedBox(height: Gap.md),
        _LabelledSlider(
          label: 'Text size',
          value: settings.fontSize,
          min: 14,
          max: 30,
          divisions: 8,
          onChanged: (v) => cubit.save(settings.copyWith(fontSize: v)),
        ),
        _LabelledSlider(
          label: 'Line spacing',
          value: settings.lineHeight,
          min: 1.3,
          max: 2,
          divisions: 7,
          onChanged: (v) => cubit.save(settings.copyWith(lineHeight: v)),
        ),
        _LabelledSlider(
          label: 'Margins',
          value: settings.margin,
          min: 14,
          max: 50,
          divisions: 6,
          onChanged: (v) => cubit.save(settings.copyWith(margin: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Night page after nine'),
          value: settings.nightAfterNine,
          onChanged: (v) => cubit.save(settings.copyWith(nightAfterNine: v)),
        ),
      ],
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.theme,
    required this.isSelected,
    required this.onTap,
  });

  final PageTheme theme;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Container(
      height: 74,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: isSelected ? 2.5 : 1,
          color: isSelected
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Aa',
            style: TextStyle(
              fontFamily: PageFont.serif.family,
              fontSize: 22,
              color: theme.ink,
            ),
          ),
          Text(
            theme.label,
            style: context.text.labelSmall?.copyWith(color: theme.ink),
          ),
        ],
      ),
    ),
  );
}

class _LabelledSlider extends StatelessWidget {
  const _LabelledSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 96, child: Text(label)),
      Expanded(
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    ],
  );
}
