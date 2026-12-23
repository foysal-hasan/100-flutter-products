import 'package:starchart/core/core.dart';

import '../../domain/planet.dart';
import '../../domain/target.dart';
import '../sky_context.dart';
import '../widgets/target_tile.dart';
import 'orrery_page.dart';
import 'sizes_page.dart';

enum _Sort { brightness, height, name }

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _query = TextEditingController();
  TargetKind _kind = TargetKind.planet;
  _Sort _sort = _Sort.brightness;
  bool _upTonight = false;
  bool _unseen = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _upTonight = false;
    _unseen = false;
  });

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final query = _query.text.trim().toLowerCase();
    // A search looks through every kind of object.
    final shown = [
      for (final t in sky.targets)
        if ((query.isEmpty
                ? t.kind == _kind
                : '${t.title} ${t.subtitle}'.toLowerCase().contains(query)) &&
            (!_unseen || !sky.isSeen(t.targetId)))
          if (sky.night.passage(t) case final p when !_upTonight || p.isVisible)
            (t, p),
    ];
    final now = sky.now;
    // Planets keep their order from the Sun.
    if (_kind != TargetKind.planet ||
        query.isNotEmpty ||
        _sort != _Sort.brightness) {
      shown.sort(
        (a, b) => switch (_sort) {
          _Sort.brightness =>
            a.$1.magnitudeAt(now).compareTo(b.$1.magnitudeAt(now)),
          _Sort.height => b.$2.bestAltitude.compareTo(a.$2.bestAltitude),
          _Sort.name => a.$1.title.compareTo(b.$1.title),
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _Sort.brightness,
                child: Text('Brightest first'),
              ),
              PopupMenuItem(
                value: _Sort.height,
                child: Text('Highest tonight'),
              ),
              PopupMenuItem(value: _Sort.name, child: Text('A to Z')),
            ],
          ),
        ],
      ),
      body: CollectionView<Planet>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            SearchField(
              controller: _query,
              hint: 'Mars, Orion, M31, galaxy',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            if (query.isEmpty)
              ChoiceChips<TargetKind>(
                values: const [
                  TargetKind.planet,
                  TargetKind.constellation,
                  TargetKind.deepSky,
                  TargetKind.star,
                ],
                selected: _kind,
                labelOf: (k) => switch (k) {
                  TargetKind.planet => 'Planets',
                  TargetKind.constellation => 'Constellations',
                  TargetKind.deepSky => 'Deep sky',
                  _ => 'Stars',
                },
                onSelected: (k) => setState(() => _kind = k),
              ),
            const SizedBox(height: 8),
            Row(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Up tonight'),
                  selected: _upTonight,
                  selectedColor: context.colors.primary.withValues(alpha: 0.25),
                  onSelected: (v) => setState(() => _upTonight = v),
                ),
                FilterChip(
                  label: const Text('Not seen yet'),
                  selected: _unseen,
                  selectedColor: context.colors.primary.withValues(alpha: 0.25),
                  onSelected: (v) => setState(() => _unseen = v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_kind == TargetKind.planet && query.isEmpty) ...[
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push<void>(const OrreryPage()),
                      icon: const Icon(Icons.blur_circular_rounded),
                      label: const Text('Orbits'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push<void>(const SizesPage()),
                      icon: const Icon(Icons.compare_rounded),
                      label: const Text('Compare'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.travel_explore_rounded,
                title: 'Nothing found',
                message: 'No object matches your search and filters.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final (target, passage) in shown)
              TargetTile(
                key: ValueKey(target.targetId),
                target: target,
                site: sky.site,
                passage: passage,
                isSeen: sky.isSeen(target.targetId),
              ),
          ],
        ),
      ),
    );
  }
}
