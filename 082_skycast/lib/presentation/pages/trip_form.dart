import 'package:skycast/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/weather.dart';
import '../widgets/looks.dart';

class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, this.trip});

  final Trip? trip;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  late final _name = TextEditingController(text: widget.trip?.name);
  late String? _cityId = widget.trip?.cityId;
  late DateTime _start =
      widget.trip?.start ?? DateTime.now().add(const Duration(days: 2));
  late DateTime _end =
      widget.trip?.end ?? DateTime.now().add(const Duration(days: 5));
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: _start.dateOnly,
        end: _end.dateOnly,
      ),
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (range == null || !mounted) return;
    setState(() {
      _start = range.start;
      _end = range.end;
    });
  }

  void _save() {
    final error =
        tripError(_name.text, _start, _end) ??
        (_cityId == null ? 'Choose a destination' : null);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final existing = widget.trip;
    final trip = Trip(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      cityId: _cityId!,
      start: _start.dateOnly,
      end: _end.dateOnly,
      packed: existing?.packed ?? const {},
      extras: existing?.extras ?? const [],
    );
    final cubit = context.read<CollectionCubit<Trip>>();
    existing == null ? cubit.add(trip) : cubit.update(trip);
    context
      ..pop<void>()
      ..toast('${trip.name} saved');
  }

  void _delete(Trip trip) {
    final cubit = context.read<CollectionCubit<Trip>>()..remove(trip.id);
    context.showUndo('${trip.name} deleted', () => cubit.add(trip));
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final cities = [...context.watch<CollectionCubit<City>>().items]
      ..sort((a, b) => a.name.compareTo(b.name));
    final trip = widget.trip;
    return Scaffold(
      appBar: AppBar(
        title: Text(trip == null ? 'New trip' : 'Edit trip'),
        actions: [
          if (trip != null)
            IconButton(
              tooltip: 'Delete trip',
              onPressed: () => _delete(trip),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save trip')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'Autumn city break',
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: cities.any((c) => c.id == _cityId) ? _cityId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Destination'),
            items: [
              for (final city in cities)
                DropdownMenuItem(
                  value: city.id,
                  child: Text('${city.name}, ${city.country}'),
                ),
            ],
            onChanged: (id) => setState(() => _cityId = id),
          ),
          const SizedBox(height: 16),
          AppCard(
            onTap: _pickDates,
            child: Row(
              children: [
                const IconBadge(Icons.date_range_rounded),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '${Fmt.weekday(_start)} to ${Fmt.weekday(_end)}',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _error!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
