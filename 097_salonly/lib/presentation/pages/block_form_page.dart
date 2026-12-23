import 'package:salonly/core/core.dart';

import '../../domain/slots.dart';
import '../../domain/visit.dart';
import '../salon.dart';

/// Takes an artist off the calendar for part of a day.
class BlockFormPage extends StatefulWidget {
  const BlockFormPage({super.key, required this.day});

  final DateTime day;

  @override
  State<BlockFormPage> createState() => _BlockFormPageState();
}

class _BlockFormPageState extends State<BlockFormPage> {
  final _reason = TextEditingController(text: 'Training');
  late String _artistId = Salon.read(context).artists.first.id;
  late DateTime _day = widget.day;
  RangeValues _hours = const RangeValues(14, 16);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  TimeBlock get _block => TimeBlock(
    id: newId(),
    artistId: _artistId,
    start: DateTime(_day.year, _day.month, _day.day, _hours.start.round()),
    end: DateTime(_day.year, _day.month, _day.day, _hours.end.round()),
    reason: _reason.text.trim().isEmpty ? 'Blocked' : _reason.text.trim(),
  );

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _day = picked);
  }

  void _save() {
    context.read<CollectionCubit<TimeBlock>>().add(_block);
    context
      ..pop<void>()
      ..toast('Time blocked');
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final artist = salon.artist(_artistId);
    final off = artist != null && !artist.worksOn(_day);
    final conflicts = blockConflicts(_block, salon.visits);
    return Scaffold(
      appBar: AppBar(title: const Text('Block time')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _artistId,
            decoration: const InputDecoration(labelText: 'Artist'),
            items: [
              for (final a in salon.artists)
                DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => _artistId = v!),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(Fmt.weekday(_day)),
              trailing: const Text('Change'),
              onTap: _pickDay,
            ),
          ),
          SectionHeader(
            '${_hours.start.round()}:00 to ${_hours.end.round()}:00',
          ),
          RangeSlider(
            values: _hours,
            min: 9,
            max: 19,
            divisions: 10,
            labels: RangeLabels(
              '${_hours.start.round()}:00',
              '${_hours.end.round()}:00',
            ),
            onChanged: (v) {
              if (v.end - v.start >= 1) setState(() => _hours = v);
            },
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _reason,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Reason'),
          ),
          if (off)
            Text(
              '${artist.name} does not work that day.',
              style: TextStyle(color: context.colors.error),
            )
          else if (conflicts.isNotEmpty)
            AppCard(
              color: context.colors.errorContainer,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'Move these visits first',
                    style: context.text.titleMedium,
                  ),
                  for (final v in conflicts)
                    Text(
                      '${Fmt.time(v.start)} ${v.title}, '
                      '${salon.clientName(v.clientId)}',
                    ),
                ],
              ),
            ),
          const SizedBox(height: Gap.lg),
          FilledButton(
            onPressed: off || conflicts.isNotEmpty ? null : _save,
            child: const Text('Block this time'),
          ),
        ],
      ),
    );
  }
}
