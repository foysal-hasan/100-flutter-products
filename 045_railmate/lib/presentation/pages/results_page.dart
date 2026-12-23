import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../../domain/network.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/plan_form.dart';
import '../widgets/rail_bits.dart';
import 'journey_page.dart';

class ResultsPage extends StatefulWidget {
  const ResultsPage({super.key, required this.query});

  final PlanQuery query;

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  late int _after = widget.query.minutes;
  JourneySort _sort = JourneySort.departure;
  bool _directOnly = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.query;
    final stations = context.watchStations();
    final prefs = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${context.stationName(q.from)} to ${context.stationName(q.to)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium,
            ),
            Text(
              '${Fmt.weekday(q.date)}, after ${clockOf(_after)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: CollectionView<Train>(
        builder: (context, trains) {
          final all = planJourneys(
            trains,
            from: q.from,
            to: q.to,
            date: q.date,
            after: _after,
            minTransfer: prefs.pace.minutes,
          );
          final shown = arrangeJourneys(
            all,
            sort: _sort,
            directOnly: _directOnly,
          );
          final durations = shown.map((j) => j.duration).toList()..sort();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    FilterChip(
                      label: Text(
                        'Direct only',
                        style: TextStyle(
                          color: _directOnly
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: _directOnly,
                      onSelected: (v) => setState(() => _directOnly = v),
                    ),
                    ChoiceChips<JourneySort>(
                      values: JourneySort.values,
                      selected: _sort,
                      labelOf: (s) => switch (s) {
                        JourneySort.departure => 'Earliest',
                        JourneySort.fastest => 'Fastest',
                        JourneySort.fewestChanges => 'Fewest changes',
                      },
                      onSelected: (s) => setState(() => _sort = s),
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _after <= 0
                      ? null
                      : () => setState(
                          () => _after = (_after - 90).clamp(0, 1440),
                        ),
                  icon: const Icon(Icons.expand_less_rounded),
                  label: const Text('Earlier trains'),
                ),
              ),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.train_outlined,
                  title: _directOnly && all.isNotEmpty
                      ? 'No direct trains'
                      : 'No more trains that day',
                  message: _directOnly && all.isNotEmpty
                      ? '${plural(all.length, 'journey')} with a change.'
                      : 'Try an earlier time or the next morning.',
                  actionLabel: _directOnly && all.isNotEmpty
                      ? 'Show all'
                      : 'Start from 05:00',
                  onAction: () => setState(() {
                    if (_directOnly && all.isNotEmpty) {
                      _directOnly = false;
                    } else {
                      _after = 300;
                    }
                  }),
                ),
              for (final journey in shown)
                _JourneyCard(
                  journey: journey,
                  date: q.date,
                  // Only worth a badge when others take longer.
                  isQuickest:
                      journey.duration == durations.first &&
                      durations.first < durations.last,
                  cents: _lowestFare(journey, q, stations, prefs.card),
                  onTap: () => context.push<void>(
                    JourneyPage(journey: journey, query: q),
                  ),
                ),
              if (all.length == 8)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _after = all.last.departs + 1),
                    icon: const Icon(Icons.expand_more_rounded),
                    label: const Text('Later trains'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  int _lowestFare(
    Journey journey,
    PlanQuery q,
    Map<String, Station> stations,
    Railcard card,
  ) {
    final now = DateTime.now();
    final type = FareType.values.firstWhere(
      (t) => fareProblem(t, journey, q.date, now) == null,
    );
    return fareCents(
      km: journeyKm(journey, stations),
      type: type,
      adults: q.adults,
      children: q.children,
      card: card,
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard({
    required this.journey,
    required this.date,
    required this.isQuickest,
    required this.cents,
    required this.onTap,
  });

  final Journey journey;
  final DateTime date;
  final bool isQuickest;
  final int cents;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final live = LiveTrain.of(journey.legs.first.train, date, now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  clockOf(journey.departs),
                  style: context.text.headlineSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  clockOf(journey.arrives),
                  style: context.text.headlineSmall,
                ),
                const Spacer(),
                Text(price(cents), style: context.text.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            JourneyBar(journey),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${durationOf(journey.duration)}, '
                    '${changesLabel(journey.changes).toLowerCase()}, '
                    'platform ${journey.legs.first.stops.first.platform}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                const SizedBox(width: 8),
                if (date.isSameDay(now) && live.delay > 0)
                  DelayPill(live)
                else if (isQuickest)
                  const Pill('Fastest', color: onTimeColor)
                else
                  BusyLevel(live.busyness),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
