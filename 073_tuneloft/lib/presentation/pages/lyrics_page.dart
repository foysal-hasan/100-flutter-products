import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../music_context.dart';

/// Full lyrics that follow the song; tapping a line jumps to it.
class LyricsPage extends StatelessWidget {
  const LyricsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final track = state.current;
      return Scaffold(
        backgroundColor: track == null
            ? null
            : HSLColor.fromColor(
                Color(track.colorValue),
              ).withLightness(.24).toColor(),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          titleTextStyle: context.text.titleLarge?.copyWith(
            color: Colors.white,
          ),
          title: Text(track?.title ?? 'Lyrics'),
          actions: [
            IconButton(
              tooltip: state.isPlaying ? 'Pause' : 'Resume',
              onPressed: context.player.toggle,
              icon: Icon(
                state.isPlaying
                    ? Icons.pause_circle_rounded
                    : Icons.play_circle_rounded,
                size: 32,
              ),
            ),
          ],
        ),
        body: track == null || track.lyrics.isEmpty
            ? Center(
                child: Text(
                  'No words in this one. Enjoy the music.',
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              )
            : _Lines(
                key: ValueKey(track.id),
                track: track,
                active: track.lyricAt(state.position),
              ),
      );
    },
  );
}

class _Lines extends StatefulWidget {
  const _Lines({super.key, required this.track, required this.active});

  final Track track;
  final int active;

  @override
  State<_Lines> createState() => _LinesState();
}

class _LinesState extends State<_Lines> {
  late final _keys = [for (final _ in widget.track.lyrics) GlobalKey()];

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_Lines old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _follow();
  }

  void _follow() {
    if (widget.active < 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final line = _keys[widget.active].currentContext;
      if (line == null || !line.mounted) return;
      Scrollable.ensureVisible(
        line,
        alignment: .35,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 80),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, line) in widget.track.lyrics.indexed)
          GestureDetector(
            key: _keys[i],
            behavior: HitTestBehavior.opaque,
            onTap: () => context.player.seek(line.at),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: context.text.headlineSmall!.copyWith(
                  height: 1.25,
                  color: i == widget.active
                      ? Colors.white
                      : Colors.white.withValues(
                          alpha: i < widget.active ? .38 : .58,
                        ),
                ),
                child: Text(line.text),
              ),
            ),
          ),
        const SizedBox(height: Gap.xl),
        Text(
          'Words by ${widget.track.artist}',
          style: context.text.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ],
    ),
  );
}
