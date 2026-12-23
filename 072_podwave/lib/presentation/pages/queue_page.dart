import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key});

  void _clear(BuildContext context, List<Episode> queue) {
    final player = context.player..clearQueue();
    context.undoable('Queue cleared', () => player.restoreQueue(queue));
  }

  @override
  Widget build(BuildContext context) {
    final queue = context.select<PlayerCubit, List<Episode>>(
      (c) => c.state.queue,
    );
    final minutes = context.select<PlayerCubit, int>(
      (c) => c.state.queueTime.inMinutes,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Up next'),
        actions: [
          if (queue.isNotEmpty)
            IconButton(
              tooltip: 'Clear queue',
              onPressed: () => _clear(context, queue),
              icon: const Icon(Icons.clear_all_rounded),
            ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: queue.isEmpty
          ? EmptyState(
              icon: Icons.queue_music_rounded,
              title: 'Queue is empty',
              message: 'Add episodes and they play one after another.',
              actionLabel: 'Find episodes',
              onAction: () => AppShell.goTo(context, 0),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              buildDefaultDragHandles: false,
              header: Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Text(
                  '${queue.length} queued · '
                  '${longDuration(Duration(minutes: minutes))} of listening · '
                  'done by ${Fmt.time(DateTime.now().add(Duration(minutes: minutes)))}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              itemCount: queue.length,
              onReorderItem: context.player.reorder,
              itemBuilder: (context, i) => Dismissible(
                key: ValueKey(queue[i].id),
                onDismissed: (_) {
                  final player = context.player;
                  final before = player.state.queue;
                  player.toggleQueued(queue[i]);
                  context.undoable(
                    'Removed from queue',
                    () => player.restoreQueue(before),
                  );
                },
                child: EpisodeTile(
                  queue[i],
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(Gap.md),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
