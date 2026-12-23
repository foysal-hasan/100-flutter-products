import 'package:skycast/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/looks.dart';

class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({super.key, this.activity});

  final Activity? activity;

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  late final _name = TextEditingController(text: widget.activity?.name);
  late ActivityIcon _icon = widget.activity?.icon ?? ActivityIcon.hike;
  late RangeValues _temperature = RangeValues(
    (widget.activity?.minCelsius ?? 8).toDouble(),
    (widget.activity?.maxCelsius ?? 26).toDouble(),
  );
  late double _wind = (widget.activity?.maxWindKmh ?? 25).toDouble();
  late double _rain = (widget.activity?.maxRainChance ?? 20).toDouble();
  late int _hours = widget.activity?.hours ?? 2;
  late Light _light = widget.activity?.light ?? Light.day;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final activity = Activity(
      id: widget.activity?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      minCelsius: _temperature.start.round(),
      maxCelsius: _temperature.end.round(),
      maxWindKmh: _wind.round(),
      maxRainChance: _rain.round(),
      hours: _hours,
      light: _light,
    );
    final error = activityError(activity);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final cubit = context.read<CollectionCubit<Activity>>();
    widget.activity == null ? cubit.add(activity) : cubit.update(activity);
    context
      ..pop<void>()
      ..toast('${activity.name} saved');
  }

  void _delete(Activity activity) {
    final cubit = context.read<CollectionCubit<Activity>>()
      ..remove(activity.id);
    context.showUndo('${activity.name} deleted', () => cubit.add(activity));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final units = context.select((SettingsCubit c) => c.state.units);
    final activity = widget.activity;
    return Scaffold(
      appBar: AppBar(
        title: Text(activity == null ? 'New activity' : 'Edit activity'),
        actions: [
          if (activity != null)
            IconButton(
              tooltip: 'Delete activity',
              onPressed: () => _delete(activity),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: const Text('Save activity'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(labelText: 'Name', errorText: _error),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final icon in ActivityIcon.values)
                IconButton(
                  tooltip: icon.name,
                  isSelected: icon == _icon,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(50),
                    backgroundColor: icon == _icon
                        ? context.colors.primary
                        : context.colors.primary.withValues(alpha: 0.10),
                    foregroundColor: icon == _icon
                        ? context.colors.onPrimary
                        : context.colors.primary,
                  ),
                  onPressed: () => setState(() => _icon = icon),
                  icon: Icon(activityIcon(icon)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _Limit(
            label: 'Comfortable temperature',
            value:
                '${units.temperature(_temperature.start)} to '
                '${units.temperature(_temperature.end)}',
            child: RangeSlider(
              values: _temperature,
              min: -20,
              max: 45,
              divisions: 65,
              onChanged: (v) => setState(() => _temperature = v),
            ),
          ),
          _Limit(
            label: 'Most wind',
            value: units.speed(_wind),
            child: Slider(
              value: _wind,
              min: 5,
              max: 80,
              onChanged: (v) => setState(() => _wind = v),
            ),
          ),
          _Limit(
            label: 'Highest chance of rain',
            value: '${_rain.round()}%',
            child: Slider(
              value: _rain,
              max: 100,
              divisions: 20,
              onChanged: (v) => setState(() => _rain = v),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text('Hours needed', style: context.text.titleSmall),
              ),
              QuantityStepper(
                value: _hours,
                max: 8,
                onChanged: (v) => setState(() => _hours = v),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ChoiceChips<Light>(
            values: Light.values,
            selected: _light,
            labelOf: (l) => l.label,
            onSelected: (l) => setState(() => _light = l),
          ),
        ],
      ),
    );
  }
}

class _Limit extends StatelessWidget {
  const _Limit({required this.label, required this.value, required this.child});

  final String label;
  final String value;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.titleSmall)),
            Text(
              value,
              style: context.text.titleSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
        ),
        child,
      ],
    ),
  );
}
