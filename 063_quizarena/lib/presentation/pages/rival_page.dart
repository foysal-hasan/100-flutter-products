import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../../domain/ranking.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/duel_tile.dart';
import 'new_duel_page.dart';

/// Another player's profile with the shared duel record.
class RivalPage extends StatelessWidget {
  const RivalPage({super.key, required this.rivalId});

  final String rivalId;

  @override
  Widget build(BuildContext context) {
    final rivals = context.watch<CollectionCubit<Rival>>();
    final rival = rivals.byId(rivalId);
    if (rival == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_rounded,
          title: 'Player not found',
        ),
      );
    }
    final now = DateTime.now();
    final duels = context
        .watchAll<Duel>()
        .where((d) => d.opponentId == rivalId)
        .toList();
    final score = headToHead(duels, now);
    final place = context
        .watchRanks(RankScope.week)
        .where((r) => r.rival?.id == rivalId)
        .first
        .place;
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: rival.isFriend ? 'Remove friend' : 'Add friend',
            onPressed: () {
              rivals.update(rival.withFriend(isFriend: !rival.isFriend));
              context.toast(
                rival.isFriend
                    ? '${rival.name} removed from friends'
                    : '${rival.name} added to friends',
              );
            },
            icon: Icon(
              rival.isFriend
                  ? Icons.person_remove_alt_1_rounded
                  : Icons.person_add_alt_1_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Center(child: Avatar(rival.name, size: 96)),
          const SizedBox(height: 12),
          Text(
            rival.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            rival.motto,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Pill(
                rival.favourite.label,
                icon: rival.favourite.icon,
                color: readable(context, rival.favourite.color),
              ),
              if (rival.isFriend)
                const Pill('Friend', icon: Icons.favorite_rounded),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(label: 'This week', value: '#$place'),
              ),
              Expanded(
                child: StatTile(
                  label: 'All points',
                  value: Fmt.compact(rival.pointsEver(now)),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'You vs them',
                  value: '${score.won} : ${score.lost}',
                ),
              ),
            ],
          ),
          const SectionHeader('Points this week'),
          AppCard(
            child: BarChart(
              height: 130,
              highlight: now.weekday - 1,
              format: (v) => v == 0 ? '' : Fmt.compact(v),
              points: [
                for (final (i, day) in days.indexed)
                  ChartPoint(
                    day,
                    i < now.weekday ? rival.weekPoints[i].toDouble() : 0,
                  ),
              ],
            ),
          ),
          const SectionHeader('Your duels'),
          if (duels.isEmpty)
            Text(
              'You have not played each other yet.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final duel in duels)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DuelTile(duel: duel, rival: rival),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: FilledButton(
          onPressed: () => context.push<void>(NewDuelPage(rival: rival)),
          child: const Text('Challenge'),
        ),
      ),
    );
  }
}
