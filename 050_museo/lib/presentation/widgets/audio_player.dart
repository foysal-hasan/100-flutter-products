import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../cubits/audio_cubit.dart';
import '../pages/listen_page.dart';
import 'painting.dart';

String _clock(num seconds) => Fmt.clock(Duration(seconds: seconds.round()));

/// Narration controls of one work.
class AudioPlayer extends StatelessWidget {
  const AudioPlayer({super.key, required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) => BlocBuilder<AudioCubit, AudioState>(
    builder: (context, state) {
      final cubit = context.read<AudioCubit>();
      final active = state.artwork?.id == artwork.id;
      final position = active ? state.position : 0.0;
      final playing = active && state.playing;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton.filled(
                tooltip: playing ? 'Pause guide' : 'Play guide',
                iconSize: 32,
                style: IconButton.styleFrom(fixedSize: const Size.square(58)),
                onPressed: () => cubit.toggle(artwork),
                icon: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Slider(
                        value: position,
                        max: artwork.audioSeconds.toDouble(),
                        onChanged: active ? cubit.seek : null,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_clock(position), style: context.text.labelMedium),
                        Text(
                          _clock(artwork.audioSeconds),
                          style: context.text.labelMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: cubit.nextSpeed,
                child: Text(
                  '${state.speed.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}x',
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// Compact now-playing bar; hidden when nothing is loaded.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AudioCubit, AudioState>(
    builder: (context, state) {
      final artwork = state.artwork;
      if (artwork == null) return const SizedBox.shrink();
      final cubit = context.read<AudioCubit>();
      return Material(
        color: context.colors.surfaceContainerLowest,
        child: InkWell(
          onTap: () => context.push<void>(ListenPage(artwork: artwork)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: state.position / artwork.audioSeconds,
                minHeight: 2.5,
                color: context.colors.primary,
                backgroundColor: context.colors.outlineVariant,
              ),
              Row(
                children: [
                  SizedBox(width: 58, height: 58, child: Painting(artwork)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artwork.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall,
                        ),
                        Text(
                          artwork.artist,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: state.playing ? 'Pause' : 'Play',
                    onPressed: () => cubit.toggle(artwork),
                    icon: Icon(
                      state.playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Stop',
                    onPressed: cubit.stop,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
