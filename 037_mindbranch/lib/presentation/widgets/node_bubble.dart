import 'package:mindbranch/core/core.dart';

import '../../domain/map_layout.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';

/// An idea on the canvas. The first two levels are filled, deeper ones are
/// tinted.
class NodeBubble extends StatelessWidget {
  const NodeBubble({
    super.key,
    required this.node,
    required this.depth,
    required this.selected,
    required this.hiddenCount,
  });

  final MindNode node;
  final int depth;
  final bool selected;

  /// Ideas hidden below a collapsed one.
  final int hiddenCount;

  @override
  Widget build(BuildContext context) {
    final isRoot = depth == 0;
    final filled = depth < 2;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = Color(node.color);
    final ink = filled
        ? Colors.white
        : Color.lerp(color, isDark ? Colors.white : Colors.black, 0.45)!;
    final size = nodeSize(node, isRoot: isRoot);
    final overdue =
        !node.isDone && (node.due?.isBefore(DateTime.now().dateOnly) ?? false);
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              decoration: BoxDecoration(
                color: filled
                    ? color
                    : Color.alphaBlend(
                        color.withValues(alpha: isDark ? 0.24 : 0.12),
                        context.colors.surface,
                      ),
                borderRadius: BorderRadius.circular(isRoot ? 22 : 16),
                border: Border.all(
                  width: selected ? 3 : 1.5,
                  color: selected
                      ? context.colors.onSurface
                      : filled
                      ? color
                      : color.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (node.isTask)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: Icon(
                        node.isDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 17,
                        color: overdue ? context.colors.error : ink,
                      ),
                    ),
                  if (markerIcons[node.marker] case final icon?)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(icon, size: 16, color: ink),
                    ),
                  Flexible(
                    child: Text(
                      node.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style:
                          (isRoot
                                  ? context.text.titleMedium
                                  : context.text.labelLarge)
                              ?.copyWith(
                                color: ink,
                                height: 1.25,
                                letterSpacing: 0,
                                fontSize: isRoot ? 16 : 13,
                                decoration: node.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                decorationColor: ink,
                              ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (node.notes.isNotEmpty || node.linkedMapId.isNotEmpty)
            Positioned(
              top: -7,
              right: 8,
              child: _Badge(
                color: color,
                child: Icon(
                  node.linkedMapId.isNotEmpty
                      ? Icons.north_east_rounded
                      : Icons.notes_rounded,
                  size: 11,
                  color: color,
                ),
              ),
            ),
          if (hiddenCount > 0)
            Positioned(
              bottom: -9,
              right: 8,
              child: _Badge(
                color: color,
                child: Text(
                  '+$hiddenCount',
                  style: context.text.labelSmall?.copyWith(
                    fontSize: 10,
                    height: 1.1,
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: color, width: 1.2),
    ),
    child: child,
  );
}
