import 'package:lingoleap/core/core.dart';

import '../../domain/league.dart';
import '../study_context.dart';
import '../widgets/counters.dart';

class LeaguePage extends StatelessWidget {
  const LeaguePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Emerald League'),
      actions: const [InboxButton()],
    ),
    body: CollectionView<Rival>(
      builder: (context, _) {
        final table = context.watchLeague;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _LeagueHeader(table: table),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  for (final row in table) ...[
                    if (row.rank == promotionPlaces + 1)
                      _ZoneLine(
                        label: 'Promotion zone',
                        icon: Icons.keyboard_double_arrow_up_rounded,
                        color: context.colors.primary,
                      ),
                    if (row.rank == table.length - demotionPlaces + 1)
                      _ZoneLine(
                        label: 'Demotion zone',
                        icon: Icons.keyboard_double_arrow_down_rounded,
                        color: context.colors.error,
                      ),
                    _StandingRow(row: row),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _LeagueHeader extends StatelessWidget {
  const _LeagueHeader({required this.table});

  final List<Standing> table;

  String _advice() {
    final me = table.firstWhere((s) => s.isMe);
    if (me.rank == 1) {
      return 'You lead by ${me.xp - table[1].xp} XP. Keep it up.';
    }
    final ahead = table[me.rank - 2];
    final gap = ahead.xp - me.xp + 1;
    return '$gap XP more and you pass ${ahead.name.split(' ').first}.';
  }

  @override
  Widget build(BuildContext context) {
    final left = leagueEnds(DateTime.now()).difference(DateTime.now());
    final me = table.firstWhere((s) => s.isMe);
    return AppCard(
      child: Row(
        spacing: 16,
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              '#${me.rank}',
              style: context.text.titleLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_advice(), style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Ends in ${left.inDays}d ${left.inHours % 24}h. '
                  'Top $promotionPlaces move up.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneLine extends StatelessWidget {
  const _ZoneLine({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    color: color.withValues(alpha: 0.10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        Icon(icon, size: 16, color: color),
        Text(label, style: context.text.labelMedium),
        Icon(icon, size: 16, color: color),
      ],
    ),
  );
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({required this.row});

  final Standing row;

  Color? _medal() => switch (row.rank) {
    1 => const Color(0xFFE9A400),
    2 => const Color(0xFF8C99A6),
    3 => const Color(0xFFB97333),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final medal = _medal();
    final rival = row.rival;
    return Material(
      color: row.isMe
          ? context.colors.primary.withValues(alpha: 0.13)
          : Colors.transparent,
      child: InkWell(
        onTap: rival == null
            ? () => AppShell.goTo(context, 4)
            : () => context.sheet<void>((_) => _RivalSheet(rival: rival)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              SizedBox(
                width: 26,
                child: medal == null
                    ? Text(
                        '${row.rank}',
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall,
                      )
                    : Icon(
                        Icons.workspace_premium_rounded,
                        color: medal,
                        semanticLabel: 'Place ${row.rank}',
                      ),
              ),
              Avatar(row.name, size: 38),
              Expanded(
                child: Text(
                  row.isMe ? '${row.name} (you)' : row.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(fontSize: 15),
                ),
              ),
              Text('${row.xp} XP', style: context.text.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rival's week compared with the learner's.
class _RivalSheet extends StatelessWidget {
  const _RivalSheet({required this.rival});

  final Rival rival;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final mine = context.watchLearner?.weekXp(now) ?? 0;
    final theirs = rival.weekXp(now);
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 14,
          children: [
            Avatar(rival.name, size: 56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rival.name, style: context.text.titleLarge),
                  Text(
                    'Learning ${rival.learning}, ${rival.streak}-day streak',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        BarChart(
          height: 130,
          highlight: now.weekday - 1,
          format: (v) => v == 0 ? '' : '${v.round()}',
          points: [
            for (final (i, day) in days.indexed)
              ChartPoint(
                day,
                i < now.weekday ? rival.dailyXp[i].toDouble() : 0,
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          theirs > mine
              ? '${theirs - mine} XP ahead of you this week.'
              : theirs == mine
              ? 'You are level this week.'
              : 'You are ${mine - theirs} XP ahead this week.',
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
      ],
    );
  }
}
