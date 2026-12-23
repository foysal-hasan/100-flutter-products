import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../listener_context.dart';
import '../widgets/podcast_widgets.dart';

/// Triage of new episodes: swipe right to queue, left to dismiss.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _setArchived(BuildContext context, List<Episode> list, bool archived) {
    for (final episode in list) {
      context.changeEpisode(
        episode.id,
        (s) => s.copyWith(isArchived: archived),
      );
    }
  }

  void _archive(BuildContext context, List<Episode> list) {
    _setArchived(context, list, true);
    context.undoable(
      list.length == 1 ? 'Episode dismissed' : '${list.length} dismissed',
      () => _setArchived(context, list, false),
    );
  }

  bool _queue(BuildContext context, Episode episode) {
    final player = context.player;
    if (!player.state.queue.contains(episode)) player.toggleQueued(episode);
    context.toast('Added to queue');
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.library.inbox;
    final total = inbox.fold(Duration.zero, (sum, e) => sum + e.duration);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New episodes'),
        actions: [
          IconButton(
            tooltip: 'Dismiss all',
            onPressed: inbox.isEmpty ? null : () => _archive(context, inbox),
            icon: const Icon(Icons.done_all_rounded),
          ),
        ],
      ),
      body: inbox.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_rounded,
              title: 'Inbox zero',
              message: 'New episodes of shows you follow land here.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, Gap.md),
                  child: Text(
                    '${longDuration(total)} in total. Swipe right to queue, '
                    'left to dismiss.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final episode in inbox)
                  Dismissible(
                    key: ValueKey(episode.id),
                    background: _SwipeHint(
                      icon: Icons.playlist_add_rounded,
                      alignment: Alignment.centerLeft,
                      color: context.colors.primary,
                    ),
                    secondaryBackground: _SwipeHint(
                      icon: Icons.archive_outlined,
                      alignment: Alignment.centerRight,
                      color: context.colors.tertiary,
                    ),
                    confirmDismiss: (direction) async =>
                        direction == DismissDirection.endToStart ||
                        _queue(context, episode),
                    onDismissed: (_) => _archive(context, [episode]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: EpisodeTile(episode),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SwipeHint extends StatelessWidget {
  const _SwipeHint({
    required this.icon,
    required this.alignment,
    required this.color,
  });

  final IconData icon;
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    color: color.withValues(alpha: .24),
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 28),
    child: Icon(icon, color: color),
  );
}
