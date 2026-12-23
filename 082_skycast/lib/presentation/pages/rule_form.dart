import 'package:skycast/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';

/// Creates or edits a watch, with a live preview of the next match.
class RuleFormPage extends StatefulWidget {
  const RuleFormPage({super.key, this.rule});

  final WatchRule? rule;

  @override
  State<RuleFormPage> createState() => _RuleFormPageState();
}

class _RuleFormPageState extends State<RuleFormPage> {
  late String? _cityId =
      widget.rule?.cityId ??
      activeCity(
        context.read<CollectionCubit<City>>().items,
        context.read<SettingsCubit>().state.cityId,
      )?.id;
  late Metric _metric = widget.rule?.metric ?? Metric.temperature;
  late bool _isAbove = widget.rule?.isAbove ?? false;
  late double _threshold = widget.rule?.threshold ?? 0;

  static double _defaultFor(Metric metric) => switch (metric) {
    Metric.temperature || Metric.feelsLike => 0,
    Metric.rainChance => 60,
    Metric.rain => 2,
    Metric.wind => 40,
    Metric.humidity => 80,
    Metric.uv => 6,
  };

  WatchRule _build(String cityId) => WatchRule(
    id: widget.rule?.id ?? newId(),
    cityId: cityId,
    metric: _metric,
    isAbove: _isAbove,
    threshold: _threshold,
    isPaused: widget.rule?.isPaused ?? false,
  );

  void _save(String cityId) {
    final cubit = context.read<CollectionCubit<WatchRule>>();
    final rule = _build(cityId);
    widget.rule == null ? cubit.add(rule) : cubit.update(rule);
    context
      ..pop<void>()
      ..toast('Watch saved');
  }

  void _delete(WatchRule rule) {
    final cubit = context.read<CollectionCubit<WatchRule>>()..remove(rule.id);
    context
      ..showUndo('Watch deleted', () => cubit.add(rule))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final cities = savedCities(context.watch<CollectionCubit<City>>().items);
    final units = context.select((SettingsCubit c) => c.state.units);
    final cityId = _cityId;
    final weather = cityId == null ? null : watchWeather(context, cityId);
    final match = weather == null
        ? null
        : _build(cityId!)
              .copyWith(isPaused: false)
              .nextMatch(weather.forecast, weather.local);
    final rule = widget.rule;
    return Scaffold(
      appBar: AppBar(
        title: Text(rule == null ? 'New watch' : 'Edit watch'),
        actions: [
          if (rule != null)
            IconButton(
              tooltip: 'Delete watch',
              onPressed: () => _delete(rule),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: cityId == null ? null : () => _save(cityId),
          child: const Text('Save watch'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DropdownButtonFormField<String>(
            initialValue: weather == null ? null : cityId,
            decoration: const InputDecoration(labelText: 'Place'),
            items: [
              for (final city in cities)
                DropdownMenuItem(value: city.id, child: Text(city.name)),
              // An edited watch may point at a place that is no longer saved.
              if (weather != null && !cities.any((c) => c.id == cityId))
                DropdownMenuItem(value: cityId, child: Text(weather.city.name)),
            ],
            onChanged: (id) => setState(() => _cityId = id),
          ),
          const SectionHeader('Watch for'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final metric in Metric.values)
                ChoiceChip(
                  avatar: Icon(
                    metricIcon(metric),
                    size: 18,
                    color: metric == _metric
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                  label: Text(
                    metric.label,
                    style: TextStyle(
                      color: metric == _metric
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: metric == _metric,
                  onSelected: (_) => setState(() {
                    _metric = metric;
                    _threshold = _defaultFor(metric);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 24),
          AppCard(
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('Above')),
                      ButtonSegment(value: false, label: Text('Below')),
                    ],
                    selected: {_isAbove},
                    onSelectionChanged: (v) =>
                        setState(() => _isAbove = v.first),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  formatMetric(_threshold, _metric, units),
                  style: context.text.displaySmall,
                ),
                Slider(
                  value: _threshold.clamp(
                    _metric.min.toDouble(),
                    _metric.max.toDouble(),
                  ),
                  min: _metric.min.toDouble(),
                  max: _metric.max.toDouble(),
                  divisions: _metric.max - _metric.min,
                  onChanged: (v) => setState(() => _threshold = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (weather != null)
            Row(
              children: [
                IconBadge(
                  match == null
                      ? Icons.search_off_rounded
                      : Icons.event_available_rounded,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    match == null
                        ? 'Not expected in ${weather.city.name} within 10 days.'
                        : 'Next expected on ${Fmt.weekday(match.time)} at '
                              '${units.time(match.time)}.',
                    style: context.text.bodyLarge,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
