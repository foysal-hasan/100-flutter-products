import 'package:podwave/core/core.dart';

import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../pages/player_page.dart';
import 'cover_art.dart';

/// Current episode above the navigation bar; hidden when nothing is loaded.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final episode = state.current;
      if (episode == null) return const SizedBox.shrink();
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: AppCard(
            color: Color.alphaBlend(
              context.colors.primary.withValues(alpha: .22),
              context.colors.surface,
            ),
            padding: EdgeInsets.zero,
            onTap: () => context.push<void>(const PlayerPage()),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 44,
                        child: ShowArt(context.showOf(episode), radius: 12),
                      ),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              episode.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              '${Fmt.clock(state.timeLeft)} left',
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: state.isPlaying ? 'Pause' : 'Play',
                        onPressed: context.player.toggle,
                        icon: Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Skip forward',
                        onPressed: () => context.player.jump(
                          context.prefsNow.forwardSeconds,
                        ),
                        icon: const Icon(Icons.fast_forward_rounded),
                      ),
                    ],
                  ),
                ),
                LinearProgressIndicator(value: state.progress, minHeight: 3),
              ],
            ),
          ),
        ),
      );
    },
  );
}
