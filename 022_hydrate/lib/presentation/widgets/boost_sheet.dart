import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';

/// Raises one day's goal for exercise, heat or illness.
class BoostSheet extends StatefulWidget {
  const BoostSheet({super.key, required this.boost});

  final DayBoost boost;

  @override
  State<BoostSheet> createState() => _BoostSheetState();
}

class _BoostSheetState extends State<BoostSheet> {
  late DayBoost _value = widget.boost;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Adjust this day', style: context.text.titleLarge),
      const SizedBox(height: Gap.xs),
      Text(
        Fmt.weekday(_value.day),
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: Gap.lg),
      Text(
        _value.activeMinutes == 0
            ? 'No exercise'
            : '${_value.activeMinutes} minutes of exercise',
        style: context.text.titleSmall,
      ),
      Slider(
        value: _value.activeMinutes.toDouble(),
        max: 180,
        divisions: 12,
        label: '${_value.activeMinutes} min',
        onChanged: (v) =>
            setState(() => _value = _value.copyWith(activeMinutes: v.round())),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.wb_sunny_outlined),
        title: const Text('Hot or humid'),
        value: _value.hot,
        onChanged: (v) => setState(() => _value = _value.copyWith(hot: v)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: const Icon(Icons.thermostat_rounded),
        title: const Text('Feeling unwell'),
        value: _value.unwell,
        onChanged: (v) => setState(() => _value = _value.copyWith(unwell: v)),
      ),
      const SizedBox(height: Gap.lg),
      Text(
        _value.extra == 0
            ? 'Your usual goal applies'
            : '+${context.unit.format(_value.extra)} on top of your usual goal',
        textAlign: TextAlign.center,
        style: context.text.titleMedium?.copyWith(
          color: _value.extra == 0 ? null : context.colors.tertiary,
        ),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: () {
          context
            ..saveBoost(_value)
            ..pop<void>();
        },
        child: const Text('Apply'),
      ),
    ],
  );
}
