import 'package:plantora/core/core.dart';

import '../../domain/care_schedule.dart';
import '../../domain/garden.dart';
import '../garden_desk.dart';
import '../widgets/task_tile.dart';

/// Care statistics and the full log, for the garden or one plant.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key, this.plantId});

  final String? plantId;

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  CareKind? _kind;

  static const _weeks = 8;

  /// Events per week, oldest first; the last bar ends today.
  static List<int> _perWeek(List<CareEvent> events, DateTime now) {
    final counts = List.filled(_weeks, 0);
    for (final event in events) {
      final week = daysBetween(event.at, now) ~/ 7;
      if (week >= 0 && week < _weeks) counts[_weeks - 1 - week]++;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final schedule = watchSchedule(context);
    final garden = context.watch<CollectionCubit<GardenPlant>>();
    final plants = widget.plantId == null
        ? garden.items
        : [?garden.byId(widget.plantId!)];
    final ids = {for (final plant in plants) plant.id};
    final all =
        context
            .watch<CollectionCubit<CareEvent>>()
            .items
            .where((e) => ids.contains(e.plantId))
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final shown = _kind == null
        ? all
        : all.where((e) => e.kind == _kind).toList();
    final rate = schedule.onTimeRate(
      plants,
      now.subtract(const Duration(days: 90)),
    );
    final weeks = _perWeek(shown, now);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.plantId == null || plants.isEmpty
              ? 'Care log'
              : 'Care log, ${plants.first.nickname}',
        ),
      ),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.water_drop_outlined,
              title: 'Nothing logged yet',
              message: 'Every watering you tick off is kept here.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rate == null
                              ? 'Water twice to see your timing'
                              : '${Fmt.percent(rate)} of waterings on time',
                          style: context.text.titleLarge,
                        ),
                        Text(
                          'Last 90 days, within a day of the schedule',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: Gap.lg),
                        BarChart(
                          height: 120,
                          highlight: _weeks - 1,
                          format: (value) => value.toStringAsFixed(0),
                          points: [
                            for (final (i, count) in weeks.indexed)
                              ChartPoint(
                                i == _weeks - 1 ? 'Now' : '-${_weeks - 1 - i}w',
                                count.toDouble(),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                ChoiceChips<CareKind?>(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  values: const [null, ...CareKind.values],
                  selected: _kind,
                  labelOf: (kind) => kind?.done ?? 'Everything',
                  onSelected: (kind) => setState(() => _kind = kind),
                ),
                const SizedBox(height: Gap.sm),
                if (shown.isEmpty)
                  EmptyState(
                    icon: Icons.filter_list_off_rounded,
                    title: 'Nothing of this kind',
                    actionLabel: 'Show everything',
                    onAction: () => setState(() => _kind = null),
                  ),
                for (final event in shown.take(60))
                  ListTile(
                    contentPadding: const EdgeInsets.only(left: 20, right: 12),
                    leading: Icon(
                      careIcon(event.kind),
                      color: careColor(event.kind),
                    ),
                    title: Text(
                      '${event.kind.done} '
                      '${garden.byId(event.plantId)?.nickname ?? ''}',
                    ),
                    subtitle: Text(Fmt.weekday(event.at)),
                    trailing: IconButton(
                      tooltip: 'Remove entry',
                      onPressed: () =>
                          GardenDesk.of(context).removeEvent(event),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
              ],
            ),
    );
  }
}
