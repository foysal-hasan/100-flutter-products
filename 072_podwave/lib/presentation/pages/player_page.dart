import 'package:podwave/core/core.dart';

import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../widgets/bookmark_widgets.dart';
import '../widgets/chapter_list.dart';
import '../widgets/cover_art.dart';
import '../widgets/player_sheets.dart';
import '../widgets/waveform.dart';
import 'episode_page.dart';

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final episode = state.current;
      if (episode == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('Now playing')),
          body: const EmptyState(
            icon: Icons.headphones_rounded,
            title: 'Nothing playing',
          ),
        );
      }
      final show = context.showOf(episode);
      final chapter = episode.chapterAt(state.position);
      final tint = show == null
          ? context.colors.primary
          : Color(show.colorValue);
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Now playing'),
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: const Alignment(0, .5),
              colors: [tint.withValues(alpha: .5), tint.withValues(alpha: 0)],
            ),
          ),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Center(
                  child: SizedBox.square(
                    dimension: 248,
                    child: ShowArt(show, radius: 36),
                  ),
                ),
                const SizedBox(height: Gap.xl),
                Text(episode.title, style: context.text.headlineSmall),
                const SizedBox(height: 2),
                Text(
                  chapter < 0
                      ? show?.title ?? ''
                      : '${show?.title} · ${episode.chapters[chapter].title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.lg),
                Waveform(
                  seed: episode.number * 31 + episode.duration.inSeconds,
                  progress: state.progress,
                  marks: [
                    for (final c in episode.chapters)
                      c.start.inSeconds / episode.duration.inSeconds,
                  ],
                  onSeek: context.player.seekTo,
                ),
                const SizedBox(height: Gap.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(Fmt.clock(state.position)),
                    Text('-${Fmt.clock(state.timeLeft)}'),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                _Controls(state),
                const SizedBox(height: Gap.lg),
                _Tools(state),
                if (episode.chapters.isNotEmpty) ...[
                  const SectionHeader('Chapters'),
                  ChapterList(episode),
                ],
                const SizedBox(height: Gap.lg),
                OutlinedButton(
                  onPressed: () =>
                      context.push<void>(EpisodePage(episodeId: episode.id)),
                  child: const Text('Show notes and bookmarks'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Controls extends StatelessWidget {
  const _Controls(this.state);

  final Playback state;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final hasChapters = state.current!.chapters.isNotEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: 'Previous chapter',
          iconSize: 30,
          onPressed: hasChapters ? () => context.player.jumpChapter(-1) : null,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        _JumpButton(seconds: -prefs.backSeconds),
        IconButton.filled(
          tooltip: state.isPlaying ? 'Pause' : 'Play',
          iconSize: 44,
          padding: const EdgeInsets.all(14),
          onPressed: context.player.toggle,
          icon: Icon(
            state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        _JumpButton(seconds: prefs.forwardSeconds),
        IconButton(
          tooltip: 'Next chapter',
          iconSize: 30,
          onPressed: hasChapters ? () => context.player.jumpChapter(1) : null,
          icon: const Icon(Icons.skip_next_rounded),
        ),
      ],
    );
  }
}

class _JumpButton extends StatelessWidget {
  const _JumpButton({required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: seconds < 0
        ? 'Back ${-seconds} seconds'
        : 'Forward $seconds seconds',
    child: InkResponse(
      radius: 30,
      onTap: () => context.player.jump(seconds),
      child: SizedBox.square(
        dimension: 52,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.flip(
              flipX: seconds > 0,
              child: const Icon(Icons.replay_rounded, size: 42),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${seconds.abs()}',
                style: context.text.labelSmall?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Tools extends StatelessWidget {
  const _Tools(this.state);

  final Playback state;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TextButton.icon(
        onPressed: () => context.sheet<void>((_) => const SpeedSheet()),
        icon: const Icon(Icons.speed_rounded),
        label: Text('${state.speed}x'),
      ),
      TextButton.icon(
        onPressed: () => context.sheet<void>((_) => const SleepSheet()),
        icon: const Icon(Icons.bedtime_outlined),
        label: Text(
          state.sleepsAtEnd
              ? 'At end'
              : state.sleepLeft != null
              ? Fmt.clock(state.sleepLeft!)
              : 'Sleep',
        ),
      ),
      TextButton.icon(
        onPressed: () => context.sheet<void>(
          (_) =>
              BookmarkSheet(episode: state.current!, position: state.position),
        ),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('Bookmark'),
      ),
    ],
  );
}
