import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../../domain/network.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';
import '../widgets/stops_timeline.dart';
import 'station_page.dart';

/// One train on one day with its position between the stops.
class TrainPage extends StatelessWidget {
  const TrainPage({super.key, required this.trainId, required this.date});

  final String trainId;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final train = context.select((TrainCubit c) => c.byId(trainId));
    if (train == null) return const Scaffold();
    final now = DateTime.now();
    final live = LiveTrain.of(train, date, now);
    final showLive = !date.dateOnly.isAfter(now.dateOnly);
    final next = live.position.floor() + 1;
    final line = context.select((LineCubit c) => c.byId(train.lineId)?.name);
    return Scaffold(
      appBar: AppBar(title: Text(train.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            '$trainId, ${line ?? ''}, ${Fmt.weekday(date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Row(
              children: [
                Icon(
                  Icons.train_rounded,
                  size: 40,
                  color: context.lineColor(train.lineId),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        !showLive
                            ? 'Scheduled'
                            : live.hasFinished
                            ? 'Arrived'
                            : live.isRunning
                            ? 'Next stop '
                                  '${context.stationName(train.stops[next].stationId)}'
                            : 'Not left yet',
                        style: context.text.titleMedium,
                      ),
                      Text(
                        showLive && live.reason.isNotEmpty
                            ? live.reason
                            : 'From ${context.stationName(train.stops.first.stationId)} '
                                  'at ${clockOf(train.stops.first.minutes)}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (showLive) DelayPill(live),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Usually on this train',
                    style: context.text.bodyLarge,
                  ),
                ),
                BusyLevel(live.busyness),
              ],
            ),
          ),
          const SectionHeader('Stops'),
          AppCard(
            child: StopsTimeline(
              stops: train.stops,
              color: context.lineColor(train.lineId),
              delay: showLive ? live.delay : 0,
              position: showLive && live.isRunning ? live.position : null,
              onSelected: (id) =>
                  context.push<void>(StationPage(stationId: id)),
            ),
          ),
          if (train.weekdaysOnly)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Runs from Monday to Friday.'),
            ),
        ],
      ),
    );
  }
}
