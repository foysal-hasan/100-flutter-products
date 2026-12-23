import 'package:mindbranch/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../../domain/outline.dart';
import '../map_context.dart';
import '../widgets/folder_sheet.dart';
import '../widgets/text_prompt.dart';
import 'editor_page.dart';
import 'idea_page.dart';
import 'versions_page.dart';

/// Statistics and management actions of one map.
class MapInfoPage extends StatelessWidget {
  const MapInfoPage({super.key, required this.mapId});

  final String mapId;

  Future<void> _rename(BuildContext context, MindMap map) async {
    final title = await promptText(
      context,
      title: 'Rename map',
      initial: map.title,
    );
    if (title != null && context.mounted) {
      context.history.commit(map.copyWith(title: title));
    }
  }

  Future<void> _export(BuildContext context, MindMap map) async {
    await Clipboard.setData(ClipboardData(text: toOutline(map)));
    if (context.mounted) context.toast('Copied as a Markdown outline');
  }

  void _saveTemplate(BuildContext context, MindMap map) {
    context.read<CollectionCubit<MapTemplate>>().add(
      MapTemplate(id: newId(), title: map.title, outline: toOutline(map)),
    );
    context.toast('Added to your templates');
  }

  Future<void> _duplicate(BuildContext context, MindMap map) async {
    final copy = duplicateMap(map, now: DateTime.now());
    context.mapsCubit.add(copy);
    await context.push<void>(EditorPage(mapId: copy.id));
  }

  void _trash(BuildContext context, MindMap map) {
    context.trash(map);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(mapId);
    if (map == null) return Scaffold(appBar: AppBar());
    final stats = MapStats(map);
    final folder = watchFolder(context, map.folderId);
    final versions = context
        .watch<CollectionCubit<MapVersion>>()
        .state
        .items
        .where((v) => v.map.id == mapId)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Map details'),
        actions: [
          IconButton(
            tooltip: map.favourite ? 'Remove favourite' : 'Add favourite',
            onPressed: () => context.mapsCubit.update(
              map.copyWith(favourite: !map.favourite),
            ),
            icon: Icon(
              map.favourite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: map.favourite ? context.colors.tertiary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _rename(context, map),
            child: Row(
              children: [
                Expanded(
                  child: Text(map.title, style: context.text.headlineMedium),
                ),
                const Icon(Icons.edit_outlined, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Created ${Fmt.date(map.createdAt)}, edited ${Fmt.ago(map.updatedAt)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          AppCard(
            child: Row(
              children: [
                ProgressRing(
                  value: stats.progress,
                  size: 92,
                  thickness: 10,
                  child: Text(
                    stats.tasks == 0 ? '–' : Fmt.percent(stats.progress),
                    style: context.text.titleMedium,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        stats.tasks == 0
                            ? 'No tasks yet'
                            : '${stats.done} of ${countLabel(stats.tasks, 'task')} done',
                        style: context.text.titleMedium,
                      ),
                      Text(
                        '${countLabel(stats.ideas, 'idea')}, '
                        '${countLabel(stats.levels, 'level')}, '
                        '${countLabel(stats.words, 'word')}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (stats.branches.isNotEmpty) ...[
            const SectionHeader('Main branches'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final (node, size) in stats.branches)
                    _BranchBar(
                      node: node,
                      size: size,
                      largest: stats.branches.first.$2,
                      onTap: () => context.push<void>(
                        IdeaPage(mapId: map.id, nodeId: node.id),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SectionHeader('Manage'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Item(
                  icon: Icons.folder_outlined,
                  title: folder?.name ?? 'No folder',
                  onTap: () => moveToFolder(context, map),
                ),
                _Item(
                  icon: Icons.history_rounded,
                  title: 'Versions',
                  trailing: '$versions',
                  onTap: () => context.push<void>(VersionsPage(mapId: map.id)),
                ),
                _Item(
                  icon: Icons.content_copy_rounded,
                  title: 'Duplicate',
                  onTap: () => _duplicate(context, map),
                ),
                _Item(
                  icon: Icons.dashboard_customize_outlined,
                  title: 'Save as template',
                  onTap: () => _saveTemplate(context, map),
                ),
                _Item(
                  icon: Icons.ios_share_rounded,
                  title: 'Copy as Markdown',
                  onTap: () => _export(context, map),
                ),
                _Item(
                  icon: Icons.delete_outline_rounded,
                  title: 'Move to trash',
                  onTap: () => _trash(context, map),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: trailing == null
        ? const Icon(Icons.chevron_right_rounded)
        : Text(trailing!, style: context.text.labelLarge),
    onTap: onTap,
  );
}

class _BranchBar extends StatelessWidget {
  const _BranchBar({
    required this.node,
    required this.size,
    required this.largest,
    required this.onTap,
  });

  final MindNode node;
  final int size;
  final int largest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              node.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: size / largest,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: Color(node.color),
              backgroundColor: Color(node.color).withValues(alpha: 0.12),
            ),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '$size',
              textAlign: TextAlign.end,
              style: context.text.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );
}
