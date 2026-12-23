import 'package:kidscount/core/core.dart';

import '../../domain/session.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/game_tile.dart';

/// All games of one child, grouped by day.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.playerId});

  final String playerId;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  Skill? _skill;

  @override
  Widget build(BuildContext context) {
    final games = context
        .watchFamily()
        .gamesOf(widget.playerId)
        .where((s) => _skill == null || s.skill == _skill)
        .toList();
    final days = <DateTime, List<Session>>{};
    for (final g in games) {
      days.putIfAbsent(g.playedAt.dateOnly, () => []).add(g);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Games')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ChoiceChips<Skill?>(
            values: const [null, ...Skill.values],
            selected: _skill,
            labelOf: (s) => s?.label ?? 'All',
            onSelected: (s) => setState(() => _skill = s),
          ),
          if (games.isEmpty)
            EmptyState(
              icon: Icons.toys_outlined,
              title: 'No games',
              message: 'Nothing was played here yet.',
              actionLabel: _skill == null ? null : 'Show all games',
              onAction: () => setState(() => _skill = null),
            ),
          for (final MapEntry(key: day, value: list) in days.entries) ...[
            SectionHeader(
              Fmt.pattern('EEEE, d MMMM', day),
              padding: const EdgeInsets.only(top: 20, bottom: 10),
            ),
            Card(
              child: Column(
                children: [for (final g in list) GameTile(session: g)],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
