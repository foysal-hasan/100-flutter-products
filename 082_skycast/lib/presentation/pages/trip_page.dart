import 'package:skycast/core/core.dart';

import '../../domain/trip.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/active_city.dart';
import '../widgets/looks.dart';
import 'trip_form.dart';
import 'week_page.dart';

/// Forecast for a trip and a packing list built from it.
class TripPage extends StatefulWidget {
  const TripPage({super.key, required this.id});

  final String id;

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  final _extra = TextEditingController();

  @override
  void dispose() {
    _extra.dispose();
    super.dispose();
  }

  void _addExtra(Trip trip) {
    final name = _extra.text.trim();
    if (name.isEmpty) return;
    final isDuplicate = trip.extras.any(
      (e) => e.toLowerCase() == name.toLowerCase(),
    );
    if (isDuplicate) {
      context.toast('$name is already on the list');
      return;
    }
    context.read<CollectionCubit<Trip>>().update(
      trip.copyWith(extras: [...trip.extras, name]),
    );
    _extra.clear();
  }

  void _removeExtra(Trip trip, String name) {
    final cubit = context.read<CollectionCubit<Trip>>()
      ..update(
        trip.copyWith(
          extras: trip.extras.where((e) => e != name).toList(),
          packed: {...trip.packed}..remove(name),
        ),
      );
    context.showUndo('$name removed', () => cubit.update(trip));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Trip>>();
    final trip = cubit.byId(widget.id);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.luggage_outlined,
          title: 'Trip removed',
        ),
      );
    }
    final units = context.select((SettingsCubit c) => c.state.units);
    final weather = watchWeather(context, trip.cityId);
    final days = trip.covered(weather?.forecast);
    final suggestions = packingList(days);
    final names = [...suggestions.map((s) => s.name), ...trip.extras];
    final packed = names.where(trip.packed.contains).length;

    void toggle(String name, {required bool isPacked}) => cubit.update(
      trip.copyWith(
        packed: isPacked
            ? {...trip.packed, name}
            : ({...trip.packed}..remove(name)),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            onPressed: () => context.push<void>(TripFormPage(trip: trip)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(
            weather?.city.name ?? 'Unknown place',
            style: context.text.headlineMedium,
          ),
          Text(
            '${Fmt.weekday(trip.start)} to ${Fmt.weekday(trip.end)}, '
            '${trip.nights} ${trip.nights == 1 ? 'night' : 'nights'}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (weather != null && days.isNotEmpty) ...[
            DayList(weather: weather, units: units, days: days),
            if (days.length <= trip.nights)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'The forecast covers ${days.length} of ${trip.nights + 1} '
                  'days so far.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ] else
            _NoForecast(trip: trip),
          SectionHeader(
            names.isEmpty
                ? 'Packing list'
                : 'Packed $packed of ${names.length}',
          ),
          if (names.isNotEmpty) ...[
            LinearProgressIndicator(
              value: packed / names.length,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  for (final item in suggestions)
                    CheckboxListTile(
                      title: Text(item.name),
                      subtitle: Text(item.reason),
                      value: trip.packed.contains(item.name),
                      onChanged: (v) => toggle(item.name, isPacked: v!),
                    ),
                  for (final name in trip.extras)
                    ListTile(
                      title: Text(name),
                      contentPadding: const EdgeInsets.only(
                        left: 16,
                        right: 12,
                      ),
                      onTap: () =>
                          toggle(name, isPacked: !trip.packed.contains(name)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remove $name',
                            onPressed: () => _removeExtra(trip, name),
                            icon: const Icon(Icons.close_rounded, size: 20),
                          ),
                          Checkbox(
                            value: trip.packed.contains(name),
                            onChanged: (v) => toggle(name, isPacked: v!),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _extra,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _addExtra(trip),
            decoration: InputDecoration(
              labelText: 'Add your own item',
              suffixIcon: IconButton(
                tooltip: 'Add item',
                onPressed: () => _addExtra(trip),
                icon: const Icon(Icons.add_circle_rounded),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoForecast extends StatelessWidget {
  const _NoForecast({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final opens = DateTime(
      trip.start.year,
      trip.start.month,
      trip.start.day - 9,
    );
    return AppCard(
      child: Row(
        children: [
          const IconBadge(Icons.event_rounded),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              trip.isPast(today)
                  ? 'This trip is over.'
                  : 'The forecast and packing tips appear on '
                        '${Fmt.weekday(opens)}, ten days ahead.',
              style: context.text.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
