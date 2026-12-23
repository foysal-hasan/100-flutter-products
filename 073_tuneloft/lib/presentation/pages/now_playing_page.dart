import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/lyrics_card.dart';
import '../widgets/sleep_sheet.dart';
import '../widgets/track_menu.dart';
import '../widgets/track_widgets.dart';
import 'artist_page.dart';
import 'equalizer_page.dart';
import 'queue_page.dart';

class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final track = state.current;
      if (track == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Now playing')),
          body: const EmptyState(
            icon: Icons.music_note_rounded,
            title: 'Nothing playing',
          ),
        );
      }
      final tint = Color(track.colorValue);
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Now playing'),
          actions: [
            IconButton(
              tooltip: 'Song options',
              onPressed: () => context.sheet<void>((_) => TrackMenu(track)),
              icon: const Icon(Icons.more_vert_rounded),
            ),
          ],
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tint.withValues(alpha: .62),
                tint.withValues(alpha: .04),
              ],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Cover(track, radius: 10),
                    ),
                  ),
                ),
                const SizedBox(height: Gap.xl),
                _Title(track: track, source: state.source),
                const SizedBox(height: Gap.sm),
                Slider(
                  value: state.progress,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onChanged: context.player.seekTo,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(Fmt.clock(state.position)),
                    Text(Fmt.clock(track.duration)),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                _Controls(state),
                const SizedBox(height: Gap.lg),
                _Tools(state),
                if (track.lyrics.isNotEmpty && context.prefs.lyricsInPlayer)
                  LyricsCard(track: track, position: state.position),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.track, required this.source});

  final Track track;
  final String source;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.headlineSmall,
            ),
            InkWell(
              onTap: () =>
                  context.push<void>(ArtistPage(artistId: track.artistId)),
              child: Text(track.artist, style: context.text.bodyLarge),
            ),
            if (source.isNotEmpty)
              Text(
                'From $source',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      LikeButton(track.id),
    ],
  );
}

class _Controls extends StatelessWidget {
  const _Controls(this.state);

  final Playback state;

  @override
  Widget build(BuildContext context) {
    final player = context.player;
    final active = context.colors.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: state.isShuffled ? 'Shuffle on' : 'Shuffle off',
          onPressed: player.toggleShuffle,
          icon: Icon(
            Icons.shuffle_rounded,
            color: state.isShuffled ? active : null,
          ),
        ),
        IconButton(
          tooltip: 'Previous',
          iconSize: 40,
          onPressed: player.previous,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        IconButton(
          tooltip: state.isPlaying ? 'Pause' : 'Resume',
          iconSize: 44,
          padding: const EdgeInsets.all(14),
          style: IconButton.styleFrom(
            backgroundColor: context.colors.onSurface,
            foregroundColor: context.colors.surface,
          ),
          onPressed: player.toggle,
          icon: Icon(
            state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        IconButton(
          tooltip: 'Next',
          iconSize: 40,
          onPressed: player.next,
          icon: const Icon(Icons.skip_next_rounded),
        ),
        IconButton(
          tooltip: switch (state.repeat) {
            QueueRepeat.off => 'Repeat off',
            QueueRepeat.all => 'Repeat all',
            QueueRepeat.one => 'Repeat this song',
          },
          onPressed: player.cycleRepeat,
          icon: Icon(
            state.repeat == QueueRepeat.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            color: state.repeat == QueueRepeat.off ? null : active,
          ),
        ),
      ],
    );
  }
}

class _Tools extends StatelessWidget {
  const _Tools(this.state);

  final Playback state;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      IconButton(
        tooltip: 'Equalizer',
        onPressed: () => context.push<void>(const EqualizerPage()),
        icon: Icon(
          Icons.tune_rounded,
          color: context.prefs.equalizer.isOn ? context.colors.primary : null,
        ),
      ),
      IconButton(
        tooltip: state.sleepLeft == null
            ? 'Sleep timer'
            : 'Sleeping in ${Fmt.clock(state.sleepLeft!)}',
        onPressed: () => context.sheet<void>((_) => const SleepSheet()),
        icon: Icon(
          Icons.bedtime_outlined,
          color: state.sleepLeft == null ? null : context.colors.primary,
        ),
      ),
      IconButton(
        tooltip: 'Start radio',
        onPressed: () {
          context.player.startRadio(state.current!);
          context.toast('Playing similar songs');
        },
        icon: const Icon(Icons.sensors_rounded),
      ),
      IconButton(
        tooltip: 'Queue',
        onPressed: () => context.push<void>(const QueuePage()),
        icon: const Icon(Icons.queue_music_rounded),
      ),
    ],
  );
}
