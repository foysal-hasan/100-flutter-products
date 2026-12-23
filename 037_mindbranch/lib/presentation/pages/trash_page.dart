import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../cubits/prefs_cubit.dart';
import '../map_context.dart';

/// Deleted maps. Maps past the retention period are erased on opening.
class TrashPage extends StatefulWidget {
  const TrashPage({super.key});

  @override
  State<TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<TrashPage> {
  @override
  void initState() {
    super.initState();
    final keep = context.read<PrefsCubit>().state.keepDeletedDays;
    final now = DateTime.now();
    _erase(
      context.mapsCubit.items.where(
        (m) => m.isDeleted && daysUntilErased(m, now, keep) == 0,
      ),
    );
  }

  Future<void> _erase(Iterable<MindMap> maps) async {
    final cubit = context.mapsCubit;
    for (final map in maps.toList()) {
      await cubit.remove(map.id);
    }
  }

  Future<void> _confirmErase(List<MindMap> maps) async {
    final ok = await context.confirm(
      title: maps.length == 1
          ? 'Erase ${maps.first.title}?'
          : 'Erase ${maps.length} maps?',
      message: 'This cannot be undone.',
      action: 'Erase',
    );
    if (ok && mounted) await _erase(maps);
  }

  @override
  Widget build(BuildContext context) {
    final keep = context.watch<PrefsCubit>().state.keepDeletedDays;
    final maps = context.watchMaps().where((m) => m.isDeleted).toList()
      ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash'),
        actions: [
          if (maps.isNotEmpty)
            TextButton(
              onPressed: () => _confirmErase(maps),
              child: const Text('Empty'),
            ),
        ],
      ),
      body: maps.isEmpty
          ? EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'Trash is empty',
              message: 'Deleted maps stay here for $keep days.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              itemCount: maps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final map = maps[i];
                final left = daysUntilErased(map, DateTime.now(), keep);
                return AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(map.title, style: context.text.titleMedium),
                            Text(
                              '${countLabel(map.nodes.length, 'idea')}, '
                              'erased in ${countLabel(left, 'day')}',
                              style: context.text.bodySmall?.copyWith(
                                color: left <= 3
                                    ? context.colors.error
                                    : context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.mapsCubit.update(
                          map.copyWith(deletedAt: () => null),
                        ),
                        child: const Text('Restore'),
                      ),
                      IconButton(
                        tooltip: 'Erase ${map.title}',
                        onPressed: () => _confirmErase([map]),
                        icon: const Icon(Icons.delete_forever_outlined),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
