import 'package:tuneloft/core/core.dart';

import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/playlist_form.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key});

  void _change(BuildContext context, String message, VoidCallback action) {
    final player = context.player;
    final before = player.state;
    action();
    context.undoable(message, () => player.restoreQueue(before));
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final track = state.current;
      final next = state.upNext;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Queue'),
          actions: [
            IconButton(
              tooltip: 'Save queue as playlist',
              onPressed: track == null
                  ? null
                  : () => context.sheet<void>(
                      (_) => PlaylistForm(
                        initialTrackIds: {
                          for (final t in state.queue) t.id,
                        }.toList(),
                      ),
                    ),
              icon: const Icon(Icons.library_add_outlined),
            ),
            IconButton(
              tooltip: 'Clear up next',
              onPressed: next.isEmpty
                  ? null
                  : () => _change(
                      context,
                      'Queue cleared',
                      context.player.clearUpNext,
                    ),
              icon: const Icon(Icons.clear_all_rounded),
            ),
          ],
        ),
        body: track == null
            ? const EmptyState(
                icon: Icons.queue_music_rounded,
                title: 'Nothing queued',
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                buildDefaultDragHandles: false,
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      'Now playing',
                      padding: EdgeInsets.only(bottom: 4),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SizedBox.square(
                        dimension: 52,
                        child: Cover(track),
                      ),
                      title: Text(
                        track.title,
                        style: TextStyle(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(track.artist),
                      trailing: Text(Fmt.clock(track.duration)),
                    ),
                    SectionHeader(
                      next.isEmpty
                          ? 'Nothing after this'
                          : 'Next from ${state.source}',
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                    ),
                    Text(
                      next.isEmpty
                          ? context.prefs.autoplay
                                ? 'Similar songs will keep playing.'
                                : 'Music stops here.'
                          : songCount(next),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                itemCount: next.length,
                onReorderItem: context.player.moveUpNext,
                itemBuilder: (context, i) {
                  final item = next[i];
                  final at = state.index + 1 + i;
                  return ListTile(
                    key: ValueKey('$at-${item.id}'),
                    contentPadding: EdgeInsets.zero,
                    onTap: () => context.player.jumpTo(at),
                    leading: SizedBox.square(dimension: 46, child: Cover(item)),
                    title: Text(item.title),
                    subtitle: Text(item.artist),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Remove from queue',
                          onPressed: () => _change(
                            context,
                            'Removed from queue',
                            () => context.player.removeAt(at),
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(Gap.sm),
                            child: Icon(Icons.drag_handle_rounded),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      );
    },
  );
}
