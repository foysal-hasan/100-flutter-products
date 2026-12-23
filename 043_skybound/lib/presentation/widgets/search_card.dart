import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/draft.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import 'rows.dart';

class SearchCard extends StatelessWidget {
  const SearchCard({
    super.key,
    required this.query,
    required this.onAirport,
    required this.onDate,
    required this.onParty,
    required this.onSwap,
    required this.onTripType,
    required this.onSearch,
  });

  final TripQuery query;
  final void Function({required bool isFrom}) onAirport;
  final void Function({required bool isReturn}) onDate;
  final VoidCallback onParty;
  final VoidCallback onSwap;
  final ValueChanged<bool> onTripType;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final from = Airport.of(query.from);
    final to = Airport.of(query.to);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Round trip')),
              ButtonSegment(value: false, label: Text('One way')),
            ],
            selected: {query.isRoundTrip},
            onSelectionChanged: (v) => onTripType(v.first),
          ),
          Stack(
            alignment: Alignment.centerRight,
            children: [
              Column(
                spacing: 8,
                children: [
                  PickerTile(
                    icon: Icons.flight_takeoff_rounded,
                    label: 'From',
                    value: '${from.city} (${from.code})',
                    onTap: () => onAirport(isFrom: true),
                  ),
                  PickerTile(
                    icon: Icons.flight_land_rounded,
                    label: 'To',
                    value: '${to.city} (${to.code})',
                    onTap: () => onAirport(isFrom: false),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: IconButton.filled(
                  tooltip: 'Swap cities',
                  onPressed: onSwap,
                  icon: const Icon(Icons.swap_vert_rounded),
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: PickerTile(
                  icon: Icons.calendar_today_rounded,
                  label: 'Depart',
                  value: Fmt.weekday(query.depart),
                  onTap: () => onDate(isReturn: false),
                ),
              ),
              if (query.isRoundTrip)
                Expanded(
                  child: PickerTile(
                    icon: Icons.event_repeat_rounded,
                    label: 'Return',
                    value: Fmt.weekday(query.back!),
                    onTap: () => onDate(isReturn: true),
                  ),
                ),
            ],
          ),
          PickerTile(
            icon: Icons.group_outlined,
            label: 'Travellers and cabin',
            value:
                '${plural(query.travellers, 'traveller')}, '
                '${query.cabin.label}',
            onTap: onParty,
          ),
          FilledButton(
            onPressed: onSearch,
            child: const Text('Search flights'),
          ),
        ],
      ),
    );
  }
}

class RecentRoutes extends StatelessWidget {
  const RecentRoutes({super.key, required this.onSelected});

  final void Function(String from, String to) onSelected;

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<PreferencesCubit>().state.recent;
    if (recent.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            for (final route in recent)
              ActionChip(
                avatar: const Icon(Icons.history_rounded, size: 18),
                label: Text(route.replaceAll('-', ' to ')),
                onPressed: () {
                  final [from, to] = route.split('-');
                  onSelected(from, to);
                },
              ),
          ],
        ),
      ),
    );
  }
}
