import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';
import '../pages/editor_page.dart';
import '../pages/map_info_page.dart';
import 'folder_sheet.dart';
import 'link_painter.dart';

class MapCard extends StatelessWidget {
  const MapCard({super.key, required this.map});

  final MindMap map;

  @override
  Widget build(BuildContext context) {
    final folder = watchFolder(context, map.folderId);
    final tint = folder == null ? context.colors.primary : Color(folder.color);
    final open = map.nodes.where((n) => n.isTask && !n.isDone).length;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(EditorPage(mapId: map.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: tint.withValues(alpha: 0.08),
                  child: CustomPaint(painter: MapPreviewPainter(map)),
                ),
                if (map.favourite)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Icon(
                      Icons.star_rounded,
                      size: 20,
                      semanticLabel: 'Favourite',
                      color: context.colors.tertiary,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 2, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        map.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        open > 0
                            ? countLabel(open, 'open task')
                            : countLabel(map.nodes.length, 'idea'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _MapMenu(map: map),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapMenu extends StatelessWidget {
  const _MapMenu({required this.map});

  final MindMap map;

  @override
  Widget build(BuildContext context) => PopupMenuButton<VoidCallback>(
    tooltip: 'Options for ${map.title}',
    onSelected: (action) => action(),
    itemBuilder: (_) => [
      PopupMenuItem(
        value: () =>
            context.mapsCubit.update(map.copyWith(favourite: !map.favourite)),
        child: Text(map.favourite ? 'Remove favourite' : 'Add favourite'),
      ),
      PopupMenuItem(
        value: () => moveToFolder(context, map),
        child: const Text('Move to folder'),
      ),
      PopupMenuItem(
        value: () =>
            context.mapsCubit.add(duplicateMap(map, now: DateTime.now())),
        child: const Text('Duplicate'),
      ),
      PopupMenuItem(
        value: () => context.push<void>(MapInfoPage(mapId: map.id)),
        child: const Text('Details'),
      ),
      PopupMenuItem(
        value: () => context.trash(map),
        child: const Text('Move to trash'),
      ),
    ],
  );
}
