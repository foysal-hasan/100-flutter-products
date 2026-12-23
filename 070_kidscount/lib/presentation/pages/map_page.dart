import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/player.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/buddy.dart';
import '../widgets/kid_bar.dart';
import '../widgets/star_row.dart';
import '../widgets/world_painter.dart';
import 'game_page.dart';

/// Path through four worlds. The buddy waits at the next level.
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _scroll = ScrollController();
  String? _shownFor;

  static const _headerHeight = 86.0;
  static const _stopHeight = 122.0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the next level into view when the child changes.
  void _jumpTo(Level level, String playerId) {
    if (_shownFor == playerId) return;
    _shownFor = playerId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final y =
          (level.world.index + 1) * _headerHeight +
          (level.number - 1) * _stopHeight +
          level.world.index * 30;
      _scroll.jumpTo(
        (y - 260).clamp(0.0, _scroll.position.maxScrollExtent).toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final player = family.player;
    final current = family.level;
    if (player != null && current != null) _jumpTo(current, player.id);
    return Scaffold(
      appBar: const KidBar(),
      body: CollectionView<Level>(
        builder: (context, _) => SingleChildScrollView(
          controller: _scroll,
          child: Column(
            children: [
              for (final world in World.values)
                _WorldSection(
                  world: world,
                  levels: family.levels.where((l) => l.world == world).toList(),
                  best: family.best,
                  current: current,
                  isOpen: (l) => isUnlocked(l, family.levels, family.best),
                  animal: player?.animal ?? Animal.fox,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldSection extends StatelessWidget {
  const _WorldSection({
    required this.world,
    required this.levels,
    required this.best,
    required this.current,
    required this.isOpen,
    required this.animal,
  });

  final World world;
  final List<Level> levels;
  final Map<String, int> best;
  final Level? current;
  final bool Function(Level) isOpen;
  final Animal animal;

  static const _columns = [0.27, 0.55, 0.74, 0.5];

  @override
  Widget build(BuildContext context) {
    final look = worldLooks[world]!;
    final stops = [
      for (final (i, l) in levels.indexed)
        Offset(
          _columns[(l.number - 1) % _columns.length],
          _MapPageState._headerHeight + 44 + i * _MapPageState._stopHeight,
        ),
    ];
    final earned = levels.fold(0, (s, l) => s + (best[l.id] ?? 0));
    return SizedBox(
      height:
          _MapPageState._headerHeight +
          levels.length * _MapPageState._stopHeight +
          30,
      child: CustomPaint(
        painter: WorldPainter(world: world, stops: stops),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned(
                left: 20,
                right: 20,
                top: 20,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        world.label,
                        style: context.text.headlineLarge?.copyWith(
                          color: look.text,
                        ),
                      ),
                    ),
                    const Icon(Icons.star_rounded, color: Play.star, size: 26),
                    const SizedBox(width: 4),
                    Text(
                      '$earned/${levels.length * 3}',
                      style: context.text.titleLarge?.copyWith(
                        color: look.text,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (i, level) in levels.indexed)
                Positioned(
                  left: stops[i].dx * box.maxWidth - 60,
                  top: stops[i].dy - 42,
                  width: 120,
                  child: _Stop(
                    level: level,
                    stars: best[level.id] ?? 0,
                    isOpen: isOpen(level),
                    isCurrent: level.id == current?.id,
                    text: look.text,
                  ),
                ),
              for (final (i, level) in levels.indexed)
                if (level.id == current?.id)
                  Positioned(
                    left: stops[i].dx > 0.5
                        ? stops[i].dx * box.maxWidth - 128
                        : stops[i].dx * box.maxWidth + 50,
                    top: stops[i].dy - 40,
                    child: IgnorePointer(
                      child: Buddy(animal, size: 78, mood: Mood.cheer),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.level,
    required this.stars,
    required this.isOpen,
    required this.isCurrent,
    required this.text,
  });

  final Level level;
  final int stars;
  final bool isOpen;
  final bool isCurrent;
  final Color text;

  @override
  Widget build(BuildContext context) {
    final color = isOpen ? skillColor(level.skill) : const Color(0xFF94A3B8);
    return Column(
      children: [
        Semantics(
          button: true,
          enabled: isOpen,
          label: 'Level ${level.number}, ${level.skill.label}',
          child: Material(
            color: color,
            elevation: isOpen ? 4 : 0,
            shape: CircleBorder(
              side: BorderSide(
                color: isCurrent ? Play.star : Colors.white,
                width: isCurrent ? 6 : 4,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('level_${level.number}'),
              onTap: isOpen
                  ? () {
                      context.buzz();
                      GamePage.open(context, level);
                    }
                  : () => context.toast('Finish the level before this one'),
              child: SizedBox.square(
                dimension: 76,
                child: Icon(
                  isOpen ? skillIcon(level.skill) : Icons.lock_rounded,
                  color: Colors.white,
                  size: isOpen ? 38 : 30,
                ),
              ),
            ),
          ),
        ),
        if (stars > 0)
          Container(
            margin: const EdgeInsets.only(top: 3),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(99),
            ),
            child: StarRow(
              stars,
              size: 22,
              emptyColor: const Color(0xFFCBD5E1),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              level.skill.label,
              style: context.text.titleSmall?.copyWith(color: text),
            ),
          ),
      ],
    );
  }
}
