import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';

class AlarmFormPage extends StatefulWidget {
  const AlarmFormPage({super.key, this.alarm});

  final Alarm? alarm;

  @override
  State<AlarmFormPage> createState() => _AlarmFormPageState();
}

class _AlarmFormPageState extends State<AlarmFormPage> {
  late final _label = TextEditingController(text: widget.alarm?.label);
  late int _minute = widget.alarm?.minute ?? 7 * 60;
  late Set<int> _days = {...?widget.alarm?.days};
  late String? _stationId = widget.alarm?.stationId;
  late int _fade = widget.alarm?.fadeSeconds ?? 30;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Alarm _draft(String stationId) => Alarm(
    id: widget.alarm?.id ?? newId(),
    minute: _minute,
    days: _days,
    stationId: stationId,
    label: _label.text.trim(),
    fadeSeconds: _fade,
  );

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minute ~/ 60, minute: _minute % 60),
    );
    if (time != null && mounted) {
      setState(() => _minute = time.hour * 60 + time.minute);
    }
  }

  void _save(String stationId) {
    final alarm = _draft(stationId);
    final cubit = context.read<CollectionCubit<Alarm>>();
    widget.alarm == null ? cubit.add(alarm) : cubit.update(alarm);
    final wait = alarm.nextRing(DateTime.now())!.difference(DateTime.now());
    context
      ..pop<void>()
      ..toast('Rings in ${wait.inHours} h ${wait.inMinutes % 60} min');
  }

  void _delete() {
    final cubit = context.read<CollectionCubit<Alarm>>();
    final alarm = widget.alarm!;
    cubit.remove(alarm.id);
    context
      ..undoable('Alarm deleted', () => cubit.add(alarm))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final stations = [...context.watchAir().stations]
      ..sort((a, b) => a.name.compareTo(b.name));
    final stationId = stations.any((s) => s.id == _stationId)
        ? _stationId
        : stations.firstOrNull?.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm == null ? 'New alarm' : 'Edit alarm'),
        actions: [
          if (widget.alarm != null)
            IconButton(
              tooltip: 'Delete alarm',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          AppCard(
            onTap: _pickTime,
            child: Column(
              children: [
                Text(
                  _draft('').time,
                  style: context.text.displayLarge?.copyWith(fontSize: 72),
                ),
                Text(
                  'Tap to change',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Repeat'),
          Row(
            spacing: 6,
            children: [
              for (final (i, day) in 'MTWTFSS'.split('').indexed)
                Expanded(
                  child: _DayToggle(
                    letter: day,
                    isOn: _days.contains(i + 1),
                    onTap: () => setState(
                      () => _days = _days.contains(i + 1)
                          ? ({..._days}..remove(i + 1))
                          : {..._days, i + 1},
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_draft('').repeatLabel, style: context.text.bodyMedium),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            initialValue: stationId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Wake up to'),
            items: [
              for (final s in stations)
                DropdownMenuItem(
                  value: s.id,
                  child: Text(
                    '${s.name}, ${s.genre}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) => setState(() => _stationId = id),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _label,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Label (optional)'),
          ),
          const SizedBox(height: 20),
          Text(
            'Volume rises over $_fade seconds',
            style: context.text.titleSmall,
          ),
          Slider(
            min: 0,
            max: 120,
            divisions: 8,
            value: _fade.toDouble(),
            onChanged: (v) => setState(() => _fade = v.round()),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: stationId == null ? null : () => _save(stationId),
            child: const Text('Save alarm'),
          ),
        ],
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.letter,
    required this.isOn,
    required this.onTap,
  });

  final String letter;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: isOn ? context.colors.primary : context.colors.surfaceContainerLow,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Center(
          child: Text(
            letter,
            style: context.text.titleMedium?.copyWith(
              color: isOn ? context.colors.onPrimary : null,
            ),
          ),
        ),
      ),
    ),
  );
}
