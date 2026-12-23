import 'package:nutrilog/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/macro_style.dart';
import 'targets_page.dart';

/// Estimates targets from body, activity and pace.
class GoalWizardPage extends StatefulWidget {
  const GoalWizardPage({super.key});

  @override
  State<GoalWizardPage> createState() => _GoalWizardPageState();
}

class _GoalWizardPageState extends State<GoalWizardPage> {
  late BodyProfile _p = context.read<PrefsCubit>().state.profile;

  void _set(BodyProfile profile) => setState(() => _p = profile);

  void _apply() {
    final prefs = context.read<PrefsCubit>();
    prefs.save(prefs.state.copyWith(profile: _p));
    TargetsPage.save(context, _p.targets);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final targets = _p.targets;
    return Scaffold(
      appBar: AppBar(title: const Text('Work out targets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<Sex>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: Sex.female, label: Text('Female')),
                ButtonSegment(value: Sex.male, label: Text('Male')),
              ],
              selected: {_p.sex},
              onSelectionChanged: (v) => _set(_p.copyWith(sex: v.first)),
            ),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Measure(
                  '${_p.age} years',
                  value: _p.age.toDouble(),
                  min: 18,
                  max: 90,
                  onChanged: (v) => _set(_p.copyWith(age: v.round())),
                ),
                _Measure(
                  '${_p.heightCm} cm tall',
                  value: _p.heightCm.toDouble(),
                  min: 130,
                  max: 215,
                  onChanged: (v) => _set(_p.copyWith(heightCm: v.round())),
                ),
                _Measure(
                  context.massUnit.format(_p.weightKg),
                  value: _p.weightKg,
                  min: 35,
                  max: 200,
                  onChanged: (v) =>
                      _set(_p.copyWith(weightKg: (v * 2).round() / 2)),
                ),
              ],
            ),
          ),
          const SectionHeader('A normal day'),
          _Options<ActivityLevel>(
            values: ActivityLevel.values,
            selected: _p.activity,
            labelOf: (a) => a.label,
            onSelected: (a) => _set(_p.copyWith(activity: a)),
          ),
          const SectionHeader('Your pace'),
          _Options<Pace>(
            values: Pace.values,
            selected: _p.pace,
            labelOf: (p) => p.label,
            onSelected: (p) => _set(_p.copyWith(pace: p)),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            color: context.colors.primary.withValues(alpha: 0.10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.energy(targets.calories)} a day',
                  style: context.text.headlineSmall,
                ),
                const SizedBox(height: Gap.xs),
                Text(macroLine(targets), style: context.text.titleSmall),
                const SizedBox(height: Gap.md),
                MacroBar(targets),
                const SizedBox(height: Gap.md),
                Text(
                  _p.limited
                      ? 'Held at ${context.energy(_p.floor)}. Going lower is best discussed with a doctor.'
                      : 'You use about ${context.energy(_p.maintenance)} a day.',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'An estimate using the Mifflin-St Jeor equation. Not medical advice.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _apply,
          child: const Text('Use these targets'),
        ),
      ),
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure(
    this.label, {
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.text.titleSmall),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        onChanged: onChanged,
      ),
    ],
  );
}

class _Options<T> extends StatelessWidget {
  const _Options({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        for (final value in values)
          ListTile(
            dense: true,
            title: Text(labelOf(value), style: context.text.bodyLarge),
            trailing: Icon(
              value == selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: value == selected ? context.colors.primary : null,
            ),
            onTap: () => onSelected(value),
          ),
      ],
    ),
  );
}
