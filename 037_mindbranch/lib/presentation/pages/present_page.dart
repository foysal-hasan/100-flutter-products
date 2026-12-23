import 'package:mindbranch/core/core.dart';

import '../../domain/map_tree.dart';
import '../../domain/mind_map.dart';
import '../map_context.dart';

/// Walks through the map one idea at a time. Each idea that has branches or
/// notes gets a slide.
class PresentPage extends StatefulWidget {
  const PresentPage({super.key, required this.mapId});

  final String mapId;

  @override
  State<PresentPage> createState() => _PresentPageState();
}

class _PresentPageState extends State<PresentPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int step) => _controller.animateToPage(
    _index + step,
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final map = context.watchMap(widget.mapId);
    if (map == null) return Scaffold(appBar: AppBar());
    final tree = MapTree(map);
    final slides = tree
        .flatten()
        .where((n) => n.notes.isNotEmpty || tree.childrenOf(n.id).isNotEmpty)
        .toList();
    if (slides.isEmpty) slides.add(map.nodes.first);
    final index = _index.clamp(0, slides.length - 1);
    final color = Color(slides[index].color);
    return Scaffold(
      backgroundColor: Color.lerp(color, Colors.black, 0.35),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (index + 1) / slides.length,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(5),
                      color: Colors.white,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close presentation',
                    color: Colors.white,
                    onPressed: () => context.pop<void>(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) =>
                    _Slide(node: slides[i], tree: tree),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Previous',
                    color: Colors.white,
                    disabledColor: Colors.white24,
                    onPressed: index == 0 ? null : () => _go(-1),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Text(
                    '${index + 1} of ${slides.length}',
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next',
                    color: Colors.white,
                    disabledColor: Colors.white24,
                    onPressed: index == slides.length - 1 ? null : () => _go(1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.node, required this.tree});

  final MindNode node;
  final MapTree tree;

  @override
  Widget build(BuildContext context) {
    final path = tree.pathTo(node.id)..removeLast();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (path.isNotEmpty)
              Text(
                path.map((n) => n.text).join('  ›  '),
                style: context.text.bodyLarge?.copyWith(color: Colors.white70),
              ),
            const SizedBox(height: 10),
            Text(
              node.text,
              style: context.text.displaySmall?.copyWith(color: Colors.white),
            ),
            if (node.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  node.notes,
                  style: context.text.titleMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
              ),
            const SizedBox(height: 28),
            for (final id in tree.childrenOf(node.id))
              _Point(node: tree.map.node(id)!),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.node});

  final MindNode node;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(
          node.isTask
              ? (node.isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded)
              : markerIcons[node.marker] ?? Icons.arrow_right_alt_rounded,
          size: 20,
          color: Colors.white,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            node.text,
            style: context.text.titleMedium?.copyWith(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}
