import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/download_cubit.dart';
import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  void _setDownloaded(BuildContext context, List<Episode> list, bool value) {
    for (final episode in list) {
      context.changeEpisode(episode.id, (s) => s.copyWith(isDownloaded: value));
    }
  }

  void _remove(BuildContext context, List<Episode> list) {
    _setDownloaded(context, list, false);
    context.undoable(
      list.length == 1 ? 'Download removed' : '${list.length} removed',
      () => _setDownloaded(context, list, true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    final downloads = library.downloads;
    final running = context.watch<DownloadCubit>().state;
    final removable = library.removableDownloads;
    final limit = context.prefs.storageLimit;
    final used = library.downloadedMegabytes;
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${used.round()} of $limit MB',
                  style: context.text.titleLarge,
                ),
                const SizedBox(height: Gap.md),
                LinearProgressIndicator(
                  value: (used / limit).clamp(0, 1),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: used > limit * .9 ? context.colors.error : null,
                ),
                const SizedBox(height: Gap.md),
                Text(
                  removable.isEmpty
                      ? 'Nothing to clean up. Change the limit in settings.'
                      : '${removable.length} already played, taking '
                            '${removable.fold<double>(0, (s, e) => s + e.megabytes).round()} MB',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (removable.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Gap.md),
                    child: OutlinedButton.icon(
                      onPressed: () => _remove(context, removable),
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Remove played'),
                    ),
                  ),
              ],
            ),
          ),
          if (running.isNotEmpty) ...[
            const SectionHeader('In progress'),
            for (final MapEntry(key: episode, value: progress)
                in running.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(episode.title),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: LinearProgressIndicator(
                    value: progress == 0 ? null : progress,
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'Cancel download',
                  onPressed: () =>
                      context.read<DownloadCubit>().cancel(episode),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
          ],
          if (downloads.isEmpty && running.isEmpty)
            const EmptyState(
              icon: Icons.download_rounded,
              title: 'Nothing downloaded',
              message: 'Save episodes for the tunnel and the plane.',
            ),
          if (downloads.isNotEmpty) const SectionHeader('On this device'),
          for (final episode in downloads)
            EpisodeTile(
              episode,
              trailing: IconButton(
                tooltip: 'Remove download',
                onPressed: () => _remove(context, [episode]),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ),
        ],
      ),
    );
  }
}
