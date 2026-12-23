import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/city.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/city_picker.dart';
import '../widgets/common.dart';

/// Creates an alarm, or edits [alarm] when given.
class AlarmFormPage extends StatefulWidget {
  const AlarmFormPage({super.key, this.alarm, this.city});

  final Alarm? alarm;

  /// Preselected clock for a new alarm.
  final City? city;

  @override
  State<AlarmFormPage> createState() => _AlarmFormPageState();
}

class _AlarmFormPageState extends State<AlarmFormPage> {
  late final _label = TextEditingController(text: widget.alarm?.label);
  late int _minute = widget.alarm == null
      ? 7 * 60
      : widget.alarm!.hour * 60 + widget.alarm!.minute;
  late City _city =
      widget.city ??
      (widget.alarm == null
          ? context.read<PrefsCubit>().state.home
          : catalogCity(widget.alarm!.cityId));
  late List<int> _days = widget.alarm?.weekdays ?? const [];

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Alarm get _draft => Alarm(
    id: widget.alarm?.id ?? newId(),
    label: _label.text.trim().isEmpty ? 'Alarm' : _label.text.trim(),
    hour: _minute ~/ 60,
    minute: _minute % 60,
    cityId: _city.id,
    weekdays: _days,
  );

  Future<void> _pickTime() async {
    final minute = await pickMinute(context, _minute);
    if (minute != null && mounted) setState(() => _minute = minute);
  }

  Future<void> _pickCity() async {
    final city = await pickCity(context, title: 'Alarm clock');
    if (city != null && mounted) setState(() => _city = city);
  }

  void _save() {
    final alarm = _draft;
    final cubit = context.read<CollectionCubit<Alarm>>();
    widget.alarm == null ? cubit.add(alarm) : cubit.update(alarm);
    final now = DateTime.now().toUtc();
    context
      ..pop<void>()
      ..toast('Rings ${untilLabel(now, alarm.nextRing(_city, now))}');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now().toUtc();
    final ring = _draft.nextRing(_city, now);
    final home = prefs.home;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm == null ? 'New alarm' : 'Edit alarm'),
        actions: [
          if (widget.alarm case final alarm?)
            IconButton(
              tooltip: 'Delete alarm',
              onPressed: () => context
                ..removeWithUndo<Alarm>(alarm, '${alarm.label} deleted')
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          AppCard(
            onTap: _pickTime,
            padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
            child: Column(
              children: [
                FittedBox(
                  child: Text(
                    prefs.minuteOfDay(_minute),
                    style: context.text.displayLarge,
                  ),
                ),
                Text(
                  'Tap to change',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PickerField(
            label: 'On the clock in',
            value: '${_city.name}, ${offsetLabel(_city.offsetAt(now))}',
            onTap: _pickCity,
            icon: Icons.public_rounded,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _label,
            maxLength: 30,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Label'),
          ),
          SectionHeader(
            weekdaysLabel(_days),
            padding: const EdgeInsets.only(top: 4, bottom: 12),
          ),
          WeekdayPicker(
            selected: _days,
            onChanged: (days) => setState(() => _days = days),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Weekdays'),
                onPressed: () => setState(() => _days = const [1, 2, 3, 4, 5]),
              ),
              ActionChip(
                label: const Text('Weekends'),
                onPressed: () => setState(() => _days = const [6, 7]),
              ),
              if (_days.isNotEmpty)
                ActionChip(
                  label: const Text('Once'),
                  onPressed: () => setState(() => _days = const []),
                ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                FactRow('Next ring', untilLabel(now, ring)),
                FactRow(
                  'In ${_city.name}',
                  '${Fmt.weekday(_city.timeAt(ring))}, '
                      '${prefs.clock(_city.timeAt(ring))}',
                ),
                if (_city.id != home.id)
                  FactRow(
                    'In ${home.name}',
                    '${Fmt.weekday(home.timeAt(ring))}, '
                        '${prefs.clock(home.timeAt(ring))}',
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save alarm')),
      ),
    );
  }
}
