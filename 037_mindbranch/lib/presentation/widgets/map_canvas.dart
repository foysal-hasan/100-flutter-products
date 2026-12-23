import 'dart:math' as math;

import 'package:mindbranch/core/core.dart';

import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import 'link_painter.dart';
import 'node_bubble.dart';

/// Zoomable, draggable drawing of [map]. Drags are reported once, on release.
class MapCanvas extends StatefulWidget {
  const MapCanvas({
    super.key,
    required this.map,
    required this.view,
    required this.showGrid,
    required this.onTapNode,
    required this.onOpenNode,
    required this.onMoved,
    required this.onTapEmpty,
    this.selectedId,
    this.focusId,
  });

  final MindMap map;
  final MapViewController view;
  final bool showGrid;
  final String? selectedId;

  /// Idea to centre when the canvas opens.
  final String? focusId;
  final ValueChanged<MindNode> onTapNode;
  final ValueChanged<MindNode> onOpenNode;
  final ValueChanged<MindNode> onMoved;
  final VoidCallback onTapEmpty;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

/// Lets the page around a [MapCanvas] control zoom and position.
class MapViewController extends TransformationController {
  Size viewport = Size.zero;

  /// Shows the whole map. With [readable] text keeps a minimum size, and a
  /// large map starts at its top or centre instead.
  void fit(MindMap map, {bool readable = false}) {
    final bounds = mapBounds(map).inflate(20);
    final scale = math.min(
      viewport.width / bounds.width,
      viewport.height / bounds.height,
    );
    final zoom = scale.clamp(readable ? 0.62 : 0.25, 1.1);
    final height = viewport.height / zoom;
    final top = bounds.height > height
        ? (map.nodes.first.y - bounds.top < height / 2
              ? bounds.top
              : map.nodes.first.y - height / 2)
        : bounds.center.dy - height / 2;
    final centre = bounds.width * zoom > viewport.width
        ? map.nodes.first.x
        : bounds.center.dx;
    _show(Offset(centre, top + height / 2), zoom);
  }

  void focus(MindNode node) => _show(Offset(node.x, node.y), 1);

  void _show(Offset centre, double scale) {
    value = Matrix4.identity()
      ..translateByDouble(
        viewport.width / 2 - centre.dx * scale,
        viewport.height / 2 - centre.dy * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }
}

class _MapCanvasState extends State<MapCanvas> {
  bool _placed = false;

  /// Position of the idea under the finger.
  MindNode? _dragged;

  void _drag(MindNode node, Offset delta) {
    final current = _dragged ?? node;
    setState(
      () => _dragged = current.copyWith(
        x: (current.x + delta.dx).clamp(90, canvasSize - 90),
        y: (current.y + delta.dy).clamp(40, canvasSize - 40),
      ),
    );
  }

  void _drop() {
    final node = _dragged;
    if (node == null) return;
    setState(() => _dragged = null);
    widget.onMoved(node);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final dragged = _dragged;
      final map = dragged == null
          ? widget.map
          : widget.map.replaceNode(dragged);
      widget.view.viewport = constraints.biggest;
      if (!_placed) {
        _placed = true;
        final focus = map.node(widget.focusId);
        focus == null
            ? widget.view.fit(map, readable: true)
            : widget.view.focus(focus);
      }
      final tree = MapTree(map);
      return InteractiveViewer(
        transformationController: widget.view,
        constrained: false,
        minScale: 0.25,
        maxScale: 2.5,
        child: GestureDetector(
          onTap: widget.onTapEmpty,
          child: SizedBox.square(
            dimension: canvasSize,
            child: CustomPaint(
              painter: LinkPainter(
                map,
                widget.showGrid ? context.colors.outlineVariant : null,
              ),
              child: Stack(
                children: [
                  for (final node in tree.flatten(visibleOnly: true))
                    Positioned(
                      key: ValueKey(node.id),
                      left: node.x,
                      top: node.y,
                      child: FractionalTranslation(
                        translation: const Offset(-0.5, -0.5),
                        child: GestureDetector(
                          onTap: () => widget.onTapNode(node),
                          onLongPress: () => widget.onOpenNode(node),
                          onPanUpdate: (d) => _drag(node, d.delta),
                          onPanEnd: (_) => _drop(),
                          onPanCancel: _drop,
                          child: NodeBubble(
                            node: node,
                            depth: tree.depth[node.id]!,
                            selected: node.id == widget.selectedId,
                            hiddenCount: node.collapsed
                                ? tree.descendants(node.id).length
                                : 0,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
