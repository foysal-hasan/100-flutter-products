import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/city.dart';
import '../../domain/clock_change.dart';
import '../../domain/person.dart';
import '../../domain/sun.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/analog_clock.dart';
import '../widgets/common.dart';
import '../widgets/daylight_arc.dart';
import '../widgets/person_tile.dart';
import '../widgets/ticking.dart';
import 'alarm_form_page.dart';
import 'converter_page.dart';
import 'person_form_page.dart';

class CityPage extends StatelessWidget {
  const CityPage({super.key, required this.cityId});

  final String cityId;

  Future<void> _editLabel(BuildContext context, City city) async {
    final cubit = context.read<CollectionCubit<City>>();
    final label = await context.sheet<String>(
      (_) => _LabelSheet(initial: city.label),
    );
    if (label != null) cubit.update(city.copyWith(label: label));
  }

  void _remove(BuildContext context, City city) {
    context
      ..removeWithUndo<City>(city, '${city.name} removed')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.select(
      (CollectionCubit<City> c) =>
          c.state.items.where((city) => city.id == cityId).firstOrNull,
    );
    final city = saved ?? catalogCity(cityId);
    final people = context
        .watch<CollectionCubit<Person>>()
        .items
        .where((person) => person.cityId == cityId)
        .toList();
    final alarms = context
        .watch<CollectionCubit<Alarm>>()
        .items
        .where((alarm) => alarm.cityId == cityId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(city.name),
        actions: saved == null
            ? [
                TextButton.icon(
                  onPressed: () =>
                      context.read<CollectionCubit<City>>().add(city),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Follow'),
                ),
              ]
            : [
                IconButton(
                  tooltip: city.pinned ? 'Unpin' : 'Pin to top',
                  onPressed: () => context.read<CollectionCubit<City>>().update(
                    city.copyWith(pinned: !city.pinned),
                  ),
                  icon: Icon(
                    city.pinned
                        ? Icons.push_pin_rounded
                        : Icons.push_pin_outlined,
                  ),
                ),
                IconButton(
                  tooltip: 'Edit label',
                  onPressed: () => _editLabel(context, city),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Remove city',
                  onPressed: () => _remove(context, city),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
      ),
      body: Ticking(
        builder: (context, utc) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _TimeHeader(city: city, utc: utc),
            const SizedBox(height: 20),
            DaylightCard(city: city, utc: utc),
            const SizedBox(height: 12),
            _ClockCard(city: city, utc: utc),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push<void>(ConverterPage(from: city)),
              icon: const Icon(Icons.swap_horiz_rounded),
              label: Text('Convert a ${city.name} time'),
            ),
            SectionHeader(
              'People here',
              actionLabel: 'Add',
              onAction: () => context.push<void>(PersonFormPage(city: city)),
            ),
            if (people.isEmpty)
              Text(
                'Nobody from your team is in ${city.name}.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              PeopleCard(people: people, utc: utc),
            SectionHeader(
              'Alarms on this clock',
              actionLabel: 'Add',
              onAction: () => context.push<void>(AlarmFormPage(city: city)),
            ),
            if (alarms.isEmpty)
              Text(
                'No alarms follow ${city.name} time.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final alarm in alarms)
                      ListTile(
                        leading: Icon(
                          alarm.isEnabled
                              ? Icons.alarm_on_rounded
                              : Icons.alarm_off_rounded,
                        ),
                        title: Text(alarm.label),
                        subtitle: Text(weekdaysLabel(alarm.weekdays)),
                        trailing: Text(
                          context.prefs.minuteOfDay(
                            alarm.hour * 60 + alarm.minute,
                          ),
                          style: context.text.titleMedium,
                        ),
                        onTap: () =>
                            context.push<void>(AlarmFormPage(alarm: alarm)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeHeader extends StatelessWidget {
  const _TimeHeader({required this.city, required this.utc});

  final City city;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final time = city.timeAt(utc);
    return Column(
      children: [
        AnalogClock(time: time, isDay: isDaylight(city, utc), size: 196),
        const SizedBox(height: 16),
        Text(
          prefs.clock(time, seconds: prefs.showSeconds),
          style: context.text.displaySmall?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          '${Fmt.weekday(time)}, ${city.country}',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (city.label.isNotEmpty) ...[
          const SizedBox(height: 8),
          Pill(city.label, icon: Icons.label_rounded),
        ],
      ],
    );
  }
}

class _ClockCard extends StatelessWidget {
  const _ClockCard({required this.city, required this.utc});

  final City city;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final home = prefs.home;
    final change = nextClockChange(city, utc);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          FactRow('Offset', offsetLabel(city.offsetAt(utc))),
          FactRow(
            'From ${home.name}',
            differenceLabel(city.offsetAt(utc) - home.offsetAt(utc)),
          ),
          FactRow(
            'Next clock change',
            change == null
                ? 'None'
                : '${Fmt.date(change.wallBefore)}, '
                      '${change.isForward ? 'forward' : 'back'} 1 h',
          ),
        ],
      ),
    );
  }
}

class _LabelSheet extends StatefulWidget {
  const _LabelSheet({required this.initial});

  final String initial;

  @override
  State<_LabelSheet> createState() => _LabelSheetState();
}

class _LabelSheetState extends State<_LabelSheet> {
  late final _label = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Text('City label', style: context.text.titleLarge),
      TextField(
        controller: _label,
        autofocus: true,
        maxLength: 24,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Head office, Family, Client site',
        ),
      ),
      FilledButton(
        onPressed: () => context.pop(_label.text.trim()),
        child: const Text('Save label'),
      ),
    ],
  );
}
