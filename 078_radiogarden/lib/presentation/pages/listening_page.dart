import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';
import '../widgets/station_logo.dart';
import 'station_page.dart';

/// Listening insights and history.
class ListeningPage extends StatefulWidget {
  const ListeningPage({super.key});

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final now = DateTime.now();
    final kbps = context.watch<RadioPrefsCubit>().state.kbps;
    final stats = ListeningStats(
      air.sessions,
      air.stations,
      days: _days,
      now: now,
    );
    final top = stats.topStations;
    final history = [...stats.sessions]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Your listening')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 7, label: Text('7 days')),
              ButtonSegment(value: 14, label: Text('14 days')),
            ],
            selected: {_days},
            onSelectionChanged: (v) => setState(() => _days = v.first),
          ),
          const SizedBox(height: 20),
          Text(
            describeSeconds(stats.totalSeconds),
            style: context.text.displaySmall,
          ),
          Text(
            'About ${stats.megabytes(kbps).round()} MB of data at $kbps kbps',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          BarChart(
            height: 160,
            color: context.colors.primary,
            format: _days == 7
                ? (v) => v == 0 ? '' : '${(v / 60).round()}m'
                : null,
            points: [
              for (final (i, seconds) in stats.perDay.indexed)
                ChartPoint(
                  Fmt.pattern(
                    _days == 7 ? 'E' : 'd',
                    DateTime(now.year, now.month, now.day - _days + 1 + i),
                  ),
                  seconds.toDouble(),
                ),
            ],
          ),
          if (top.isNotEmpty) ...[
            const SectionHeader('Most played'),
            for (final entry in top.take(5))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: InkWell(
                  onTap: () =>
                      context.push<void>(StationPage(id: entry.station.id)),
                  child: Row(
                    children: [
                      StationLogo(station: entry.station, size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.station.name,
                              style: context.text.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: entry.seconds / top.first.seconds,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(6),
                              color: context.colors.tertiary,
                              backgroundColor: Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        describeSeconds(entry.seconds),
                        style: context.text.labelLarge,
                      ),
                    ],
                  ),
                ),
              ),
            const SectionHeader('Genres'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final genre in stats.genres)
                  Pill('${genre.key} ${describeSeconds(genre.value)}'),
              ],
            ),
            const SectionHeader('History'),
            for (final session in history)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(air.station(session.stationId)?.name ?? 'Removed'),
                subtitle: Text(
                  '${Fmt.weekday(session.startedAt)} at '
                  '${Fmt.time(session.startedAt)}',
                ),
                trailing: Text(describeSeconds(session.seconds)),
              ),
          ] else
            const EmptyState(
              icon: Icons.headphones_rounded,
              title: 'Quiet so far',
              message: 'Listen for at least 30 seconds and it counts.',
            ),
        ],
      ),
    );
  }
}
