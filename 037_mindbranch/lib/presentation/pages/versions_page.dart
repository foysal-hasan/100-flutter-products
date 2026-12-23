import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import '../widgets/link_painter.dart';
import '../widgets/text_prompt.dart';

/// Saved snapshots of a map. Restoring keeps the current state as a version.
class VersionsPage extends StatelessWidget {
  const VersionsPage({super.key, required this.mapId});

  final String mapId;

  MapVersion _snapshot(MindMap map, String label) =>
      MapVersion(id: newId(), label: label, savedAt: DateTime.now(), map: map);

  Future<void> _save(BuildContext context, MindMap map) async {
    final label = await promptText(
      context,
      title: 'Name this version',
      action: 'Save version',
    );
    if (label != null && context.mounted) {
      await context.read<CollectionCubit<MapVersion>>().add(
        _snapshot(map, label),
      );
    }
  }

  Future<void> _restore(
    BuildContext context,
    MindMap map,
    MapVersion version,
  ) async {
    final ok = await context.confirm(
      title: 'Restore "${version.label}"?',
      message: 'Your current map is kept as a version.',
      action: 'Restore',
    );
    if (!ok || !context.mounted) return;
    context.history.commit(
      map.copyWith(
        title: version.map.title,
        nodes: version.map.nodes,
        links: version.map.links,
        layout: version.map.layout,
      ),
    );
    context.toast('Restored "${version.label}"');
    await context.read<CollectionCubit<MapVersion>>().add(
      _snapshot(map, 'Before restoring ${version.label}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(mapId);
    if (map == null) return Scaffold(appBar: AppBar());
    return Scaffold(
      appBar: AppBar(title: const Text('Versions')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'save_version',
        onPressed: () => _save(context, map),
        icon: const Icon(Icons.bookmark_add_outlined),
        label: const Text('Save version'),
      ),
      body: CollectionView<MapVersion>(
        builder: (context, all) {
          final versions = all.where((v) => v.map.id == mapId).toList()
            ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
          if (versions.isEmpty) {
            return const EmptyState(
              icon: Icons.history_rounded,
              title: 'No versions yet',
              message:
                  'Save one before a big change and return to it any time.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            itemCount: versions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _VersionCard(
              version: versions[i],
              difference: map.nodes.length - versions[i].map.nodes.length,
              onRestore: () => _restore(context, map, versions[i]),
              onDelete: () {
                final cubit = context.read<CollectionCubit<MapVersion>>()
                  ..remove(versions[i].id);
                context.undoable(
                  'Version deleted',
                  () => cubit.add(versions[i]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.version,
    required this.difference,
    required this.onRestore,
    required this.onDelete,
  });

  final MapVersion version;

  /// Ideas added since this version; negative when some were removed.
  final int difference;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 130,
          color: context.colors.primary.withValues(alpha: 0.06),
          child: CustomPaint(painter: MapPreviewPainter(version.map)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(version.label, style: context.text.titleMedium),
                    Text(
                      [
                        '${Fmt.date(version.savedAt)}, ${Fmt.time(version.savedAt)}',
                        if (difference > 0)
                          '${countLabel(difference, 'idea')} added since',
                        if (difference < 0)
                          '${countLabel(-difference, 'idea')} removed since',
                      ].join('\n'),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(onPressed: onRestore, child: const Text('Restore')),
              IconButton(
                tooltip: 'Delete version',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
