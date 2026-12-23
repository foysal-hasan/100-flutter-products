import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/draft.dart';
import '../../domain/fares.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../pages/results_page.dart';
import '../pages/watch_form_page.dart';

/// Current fare of a watched route, its last two weeks and the target.
class WatchCard extends StatelessWidget {
  const WatchCard(this.fareWatch, {super.key});

  final FareWatch fareWatch;

  static const _historyDays = 14;

  void _search(BuildContext context) {
    context.read<DraftCubit>().start(
      TripQuery(from: fareWatch.from, to: fareWatch.to, depart: fareWatch.date),
    );
    context.push<void>(const ResultsPage());
  }

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<WatchCubit>();
    final target = await context.sheet<int>(
      (_) => TargetSheet(initial: fareWatch.target),
    );
    if (target != null) await cubit.update(fareWatch.withTarget(target));
  }

  Future<void> _remove(BuildContext context) async {
    final cubit = context.read<WatchCubit>();
    context.undoable('Watch removed', () => cubit.add(fareWatch));
    await cubit.remove(fareWatch.id);
  }

  @override
  Widget build(BuildContext context) {
    final flights = context.watch<FlightCubit>().items;
    if (flights.isEmpty) return const SizedBox.shrink();
    final now = DateTime.now();
    int fare(DateTime today) =>
        cheapestOn(
          flights,
          from: fareWatch.from,
          to: fareWatch.to,
          date: fareWatch.date,
          today: today,
        ) ??
        0;
    final current = fare(now);
    final isHit = current <= fareWatch.target;
    // Fares around the travel date show whether another day is cheaper.
    final nearby = [
      for (var d = -_historyDays ~/ 2; d <= _historyDays ~/ 2; d++)
        ChartPoint(
          d == 0 ? Fmt.dayMonth(fareWatch.date).split(' ').first : '',
          (cheapestOn(
                    flights,
                    from: fareWatch.from,
                    to: fareWatch.to,
                    date: DateTime(
                      fareWatch.date.year,
                      fareWatch.date.month,
                      fareWatch.date.day + d,
                    ),
                    today: now,
                  ) ??
                  0)
              .toDouble(),
        ),
    ];
    final change = current - fareWatch.startPrice;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Airport.of(fareWatch.from).city} to '
                        '${Airport.of(fareWatch.to).city}',
                        style: context.text.titleMedium,
                      ),
                      Text(
                        Fmt.pattern('EEE, d MMM y', fareWatch.date),
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(dollars(current), style: context.text.headlineSmall),
                    Text(
                      change == 0
                          ? 'unchanged'
                          : change < 0
                          ? 'down ${dollars(-change)}'
                          : 'up ${dollars(change)}',
                      style: context.text.labelMedium?.copyWith(
                        color: change < 0
                            ? const Color(0xFF16A34A)
                            : change > 0
                            ? const Color(0xFFDC2626)
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            BarChart(points: nearby, height: 74, highlight: _historyDays ~/ 2),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ActionChip(
                      avatar: Icon(
                        isHit
                            ? Icons.check_circle_rounded
                            : Icons.flag_outlined,
                        size: 18,
                        color: isHit ? const Color(0xFF16A34A) : null,
                      ),
                      label: Text('Target ${dollars(fareWatch.target)}'),
                      onPressed: () => _edit(context),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove watch',
                  onPressed: () => _remove(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
                FilledButton.tonal(
                  onPressed: () => _search(context),
                  child: const Text('See flights'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
