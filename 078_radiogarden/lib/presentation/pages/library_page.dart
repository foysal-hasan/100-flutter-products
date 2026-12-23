import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../widgets/now_playing_bar.dart';
import '../widgets/song_tile.dart';
import '../widgets/station_tile.dart';
import 'listening_page.dart';
import 'presets_page.dart';
import 'recordings_page.dart';
import 'songs_page.dart';
import 'station_form_page.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Library')),
    bottomNavigationBar: const NowPlayingBar(),
    body: CollectionView<Station>(
      builder: (context, stations) {
        final air = context.watchAir();
        final now = DateTime.now();
        final custom = stations.where((s) => s.isCustom).toList();
        final week = ListeningStats(air.sessions, stations, days: 7, now: now);
        final ready = air.recordings
            .where((r) => r.statusAt(now) == RecordingStatus.ready)
            .length;
        final songs = [...air.songs]
          ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _WeekCard(stats: week),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _Entry(
                    icon: Icons.fiber_manual_record_rounded,
                    title: 'Recordings',
                    detail:
                        '$ready ready, ${air.recordings.length - ready} set',
                    page: const RecordingsPage(),
                  ),
                  const Divider(indent: 56),
                  _Entry(
                    icon: Icons.star_rounded,
                    title: 'Presets',
                    detail:
                        '${Presets.of(stations).length} of ${Presets.limit}',
                    page: const PresetsPage(),
                  ),
                ],
              ),
            ),
            SectionHeader(
              'Saved songs',
              actionLabel: songs.length > 4 ? 'All ${songs.length}' : null,
              onAction: () => context.push<void>(const SongsPage()),
            ),
            if (songs.isEmpty)
              const Text('Tap the heart on a song to keep it here.'),
            for (final song in songs.take(4))
              if (air.station(song.stationId) case final station?)
                SongTile(
                  track: song.track,
                  station: station,
                  isSaved: true,
                  detail: station.name,
                ),
            SectionHeader(
              'Your own stations',
              actionLabel: 'Add',
              onAction: () => context.push<void>(const StationFormPage()),
            ),
            if (custom.isEmpty)
              const Text('Know a stream we do not? Add it to your dial.'),
            for (final station in custom) StationTile(station: station),
          ],
        );
      },
    ),
  );
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({required this.stats});

  final ListeningStats stats;

  @override
  Widget build(BuildContext context) {
    final perDay = stats.perDay;
    return AppCard(
      onTap: () => context.push<void>(const ListeningPage()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  describeSeconds(stats.totalSeconds),
                  style: context.text.headlineMedium,
                ),
                Text(
                  'listened in the last 7 days',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 108,
            child: BarChart(
              height: 64,
              color: context.colors.tertiary,
              highlight: 6,
              points: [
                for (final (i, seconds) in perDay.indexed)
                  ChartPoint(
                    Fmt.pattern(
                      'E',
                      stats.now.subtract(Duration(days: 6 - i)),
                    )[0],
                    seconds.toDouble(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.icon,
    required this.title,
    required this.detail,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.tertiary),
    title: Text(title, style: context.text.titleMedium),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(detail, style: context.text.bodyMedium),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
    onTap: () => context.push<void>(page),
  );
}
