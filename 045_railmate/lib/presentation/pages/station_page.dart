import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/departure_row.dart';
import '../widgets/plan_form.dart';
import 'results_page.dart';

class StationPage extends StatelessWidget {
  const StationPage({super.key, required this.stationId});

  final String stationId;

  void _travelHere(BuildContext context, String home) {
    final now = DateTime.now();
    context.push<void>(
      ResultsPage(
        query: PlanQuery(
          from: home,
          to: stationId,
          date: now.dateOnly,
          minutes: now.hour * 60 + now.minute,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final station = context.select((StationCubit c) => c.byId(stationId));
    if (station == null) return const Scaffold();
    final home = context.watch<PreferencesCubit>().state.home;
    final lines = context
        .watch<LineCubit>()
        .items
        .where((l) => l.stationIds.contains(stationId))
        .toList();
    final now = DateTime.now();
    final trains = context.watch<TrainCubit>().items;
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final today = departuresFrom(
      trains,
      stationId,
      date: now,
      now: now,
      limit: 5,
    );
    final board = today.isNotEmpty
        ? today
        : departuresFrom(trains, stationId, date: tomorrow, now: now, limit: 5);
    final isHome = stationId == home;
    return Scaffold(
      appBar: AppBar(
        title: Text(station.name),
        actions: [
          IconButton(
            tooltip: isHome ? 'This is your home station' : 'Set as home',
            onPressed: isHome
                ? null
                : () {
                    context.read<PreferencesCubit>().setHome(stationId);
                    context.toast('${station.name} is your home station');
                  },
            icon: Icon(isHome ? Icons.home_rounded : Icons.home_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Color(line.color),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(line.name, style: context.text.titleSmall),
                  ),
                ],
              ),
            ),
          if (station.facilities.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in station.facilities)
                  Chip(
                    avatar: Icon(switch (f) {
                      'Lifts' => Icons.elevator_outlined,
                      'Lounge' => Icons.weekend_outlined,
                      'Bike parking' => Icons.pedal_bike_rounded,
                      'Cafe' => Icons.local_cafe_outlined,
                      'Shops' => Icons.storefront_outlined,
                      'Left luggage' => Icons.luggage_outlined,
                      _ => Icons.directions_bus_outlined,
                    }, size: 18),
                    label: Text(f),
                  ),
              ],
            ),
          ],
          if (!isHome) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _travelHere(context, home),
              icon: const Icon(Icons.route_rounded),
              label: Text('Go here from ${context.stationName(home)}'),
            ),
          ],
          SectionHeader(
            today.isEmpty ? 'First trains tomorrow' : 'Next trains',
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF17181C),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final d in board)
                  DepartureRow(
                    departure: d,
                    date: today.isNotEmpty ? now.dateOnly : tomorrow,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
