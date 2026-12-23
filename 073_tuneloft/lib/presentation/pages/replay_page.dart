import 'package:tuneloft/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/music.dart';
import '../music_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_form.dart';
import '../widgets/track_widgets.dart';
import 'artist_page.dart';
import 'history_page.dart';

/// Listening facts: minutes, top songs, top artists and favourite hours.
class ReplayPage extends StatefulWidget {
  const ReplayPage({super.key});

  @override
  State<ReplayPage> createState() => _ReplayPageState();
}

class _ReplayPageState extends State<ReplayPage> {
  ReplayRange _range = ReplayRange.month;

  @override
  Widget build(BuildContext context) {
    final replay = context.replay(_range);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Replay'),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => context.push<void>(const HistoryPage()),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<ReplayRange>(
            values: ReplayRange.values,
            selected: _range,
            labelOf: (r) => r.label,
            onSelected: (r) => setState(() => _range = r),
          ),
          const SizedBox(height: Gap.lg),
          if (replay.plays.isEmpty)
            const EmptyState(
              icon: Icons.graphic_eq_rounded,
              title: 'Nothing to replay yet',
              message: 'Play a few songs and come back.',
            )
          else ...[
            _Hero(replay),
            const SectionHeader('When you listen'),
            _DayRhythm(replay.byTimeOfDay),
            SectionHeader(
              'Top songs',
              actionLabel: 'Save as playlist',
              onAction: () => context.sheet<void>(
                (_) => PlaylistForm(
                  suggestedName: 'Replay, ${_range.label.toLowerCase()}',
                  initialTrackIds: [
                    for (final r in replay.topTracks.take(20)) r.item.id,
                  ],
                ),
              ),
            ),
            _TopSongs(replay.topTracks.take(5).toList()),
            const SectionHeader('Top artists'),
            for (final r in replay.topArtistIds.take(4))
              if (context.watch<CollectionCubit<Artist>>().byId(r.item)
                  case final artist?)
                ArtistTile(artist, trailing: '${r.plays} plays'),
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero(this.replay);

  final Replay replay;

  @override
  Widget build(BuildContext context) {
    final top = replay.topTracks.first.item;
    const ink = Color(0xFF07150D);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF6FE39A),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Fmt.number(replay.listened.inMinutes),
            style: context.text.displayLarge?.copyWith(color: ink, height: 1),
          ),
          Text(
            'minutes of music',
            style: context.text.titleLarge?.copyWith(color: ink),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            '${replay.plays.length} plays of ${replay.topTracks.length} songs. '
            'Mostly ${replay.topGenres.first.item.toLowerCase()}, and '
            '"${top.title}" more than anything.',
            style: context.text.bodyLarge?.copyWith(
              color: ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayRhythm extends StatelessWidget {
  const _DayRhythm(this.blocks);

  final List<int> blocks;

  @override
  Widget build(BuildContext context) {
    var peak = 0;
    for (var i = 1; i < blocks.length; i++) {
      if (blocks[i] > blocks[peak]) peak = i;
    }
    String hour(int block) => '${block * 3}'.padLeft(2, '0');
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Most often between ${hour(peak)}:00 and ${hour(peak + 1)}:00',
            style: context.text.titleSmall,
          ),
          const SizedBox(height: Gap.lg),
          BarChart(
            height: 110,
            highlight: peak,
            points: [
              for (final (i, count) in blocks.indexed)
                ChartPoint(hour(i), count.toDouble()),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopSongs extends StatelessWidget {
  const _TopSongs(this.ranked);

  final List<Ranked<Track>> ranked;

  @override
  Widget build(BuildContext context) {
    final tracks = [for (final r in ranked) r.item];
    return Column(
      children: [
        for (final (i, r) in ranked.indexed)
          Row(
            children: [
              SizedBox(
                width: 30,
                child: Text('${i + 1}', style: context.text.titleLarge),
              ),
              Expanded(
                child: TrackTile(
                  tracks: tracks,
                  index: i,
                  source: 'Replay',
                  subtitle: '${r.item.artist} · ${r.plays} plays',
                ),
              ),
            ],
          ),
      ],
    );
  }
}
