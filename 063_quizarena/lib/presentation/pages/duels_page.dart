import 'dart:async';

import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../arena_context.dart';
import '../widgets/duel_tile.dart';
import '../widgets/top_actions.dart';
import 'new_duel_page.dart';

class DuelsPage extends StatefulWidget {
  const DuelsPage({super.key});

  @override
  State<DuelsPage> createState() => _DuelsPageState();
}

class _DuelsPageState extends State<DuelsPage> {
  /// Refreshes countdowns and opponents' answers.
  late final Timer _refresh = Timer.periodic(
    const Duration(seconds: 30),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _refresh;
  }

  @override
  void dispose() {
    _refresh.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final rivals = {for (final r in context.watchAll<Rival>()) r.id: r};
    return Scaffold(
      appBar: AppBar(title: const Text('Duels'), actions: const [TopActions()]),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        backgroundColor: context.colors.tertiary,
        foregroundColor: context.colors.onTertiary,
        onPressed: () => context.push<void>(const NewDuelPage()),
        icon: const Icon(Icons.sports_mma_rounded),
        label: const Text('New duel'),
      ),
      body: CollectionView<Duel>(
        empty: const EmptyState(
          icon: Icons.sports_mma_rounded,
          title: 'No duels yet',
          message:
              'Challenge someone to five questions. You both have 48 '
              'hours to play.',
        ),
        builder: (context, all) {
          final duels = [...all]
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
          final score = headToHead(duels, now);
          final open = duels.where((d) => !d.statusAt(now).isFinished);
          final finished = duels.where((d) => d.statusAt(now).isFinished);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: StatTile(label: 'Won', value: '${score.won}'),
                  ),
                  Expanded(
                    child: StatTile(label: 'Lost', value: '${score.lost}'),
                  ),
                  Expanded(
                    child: StatTile(label: 'Drawn', value: '${score.drawn}'),
                  ),
                ],
              ),
              for (final (title, group) in [
                ('Open', open),
                ('Finished', finished),
              ])
                if (group.isNotEmpty) ...[
                  SectionHeader(title),
                  for (final duel in group)
                    if (rivals[duel.opponentId] case final rival?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: DuelTile(duel: duel, rival: rival),
                      ),
                ],
            ],
          );
        },
      ),
    );
  }
}
