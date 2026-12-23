import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../pages/results_page.dart';
import '../pages/route_form_page.dart';
import '../rail_context.dart';
import 'plan_form.dart';
import 'rail_bits.dart';

/// Saved route with its next three trains.
class RouteCard extends StatelessWidget {
  const RouteCard(this.route, {super.key});

  final SavedRoute route;

  @override
  Widget build(BuildContext context) {
    final trains = context.watch<TrainCubit>().items;
    final now = DateTime.now();
    final minute = now.hour * 60 + now.minute;
    List<Journey> plan(DateTime date, int after) => planJourneys(
      trains,
      from: route.from,
      to: route.to,
      date: date,
      after: after,
      minTransfer: context.minTransfer,
      limit: 3,
    );
    var date = now.dateOnly;
    var after = minute;
    var next = plan(date, after);
    if (next.isEmpty) {
      date = DateTime(now.year, now.month, now.day + 1);
      after = route.minutes;
      next = plan(date, after);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 6, 14),
        onTap: () => context.push<void>(
          ResultsPage(
            query: PlanQuery(
              from: route.from,
              to: route.to,
              date: date,
              minutes: after,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(route.name, style: context.text.titleMedium),
                      Text(
                        '${context.stationName(route.from)} to '
                        '${context.stationName(route.to)}'
                        '${date.isSameDay(now) ? '' : ', tomorrow'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit ${route.name}',
                  onPressed: () =>
                      context.push<void>(RouteFormPage(route: route)),
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final journey in next)
                  Expanded(
                    child: _NextTrain(
                      journey: journey,
                      delay: LiveTrain.delayOf(journey.legs.first.train, date),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextTrain extends StatelessWidget {
  const _NextTrain({required this.journey, required this.delay});

  final Journey journey;
  final int delay;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(clockOf(journey.departs), style: context.text.titleLarge),
      Text(
        delay == 0 ? 'On time' : '+$delay min',
        style: context.text.labelMedium?.copyWith(
          color: delayColor(context, delay),
        ),
      ),
    ],
  );
}
