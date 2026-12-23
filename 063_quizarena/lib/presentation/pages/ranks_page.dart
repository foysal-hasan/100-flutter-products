import 'package:quizarena/core/core.dart';

import '../../domain/ranking.dart';
import '../arena_context.dart';
import '../widgets/category_style.dart';
import '../widgets/top_actions.dart';
import 'rival_page.dart';

class RanksPage extends StatefulWidget {
  const RanksPage({super.key});

  @override
  State<RanksPage> createState() => _RanksPageState();
}

class _RanksPageState extends State<RanksPage> {
  RankScope _scope = RankScope.week;
  bool _friendsOnly = false;

  void _open(BuildContext context, Rank rank) => rank.isMe
      ? AppShell.goTo(context, 4)
      : context.push<void>(RivalPage(rivalId: rank.rival!.id));

  @override
  Widget build(BuildContext context) {
    final ranks = context.watchRanks(_scope, friendsOnly: _friendsOnly);
    return Scaffold(
      appBar: AppBar(title: const Text('Ranks'), actions: const [TopActions()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ChoiceChips<RankScope>(
                  values: RankScope.values,
                  selected: _scope,
                  labelOf: (s) => s.label,
                  onSelected: (s) => setState(() => _scope = s),
                ),
              ),
              FilterChip(
                label: const Text('Friends'),
                selected: _friendsOnly,
                labelStyle: TextStyle(
                  color: _friendsOnly
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                onSelected: (v) => setState(() => _friendsOnly = v),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (ranks.length >= 3)
            _Podium(
              top: ranks.take(3).toList(),
              onTap: (r) => _open(context, r),
            ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                for (final rank in ranks.skip(ranks.length >= 3 ? 3 : 0))
                  _RankRow(rank: rank, onTap: () => _open(context, rank)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Practice and your own quizzes do not count towards ranks.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.top, required this.onTap});

  /// First, second and third place.
  final List<Rank> top;
  final ValueChanged<Rank> onTap;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: 8,
    children: [
      for (final (index, height, color) in const [
        (1, 84.0, Color(0xFF94A3B8)),
        (0, 116.0, Color(0xFFEAB308)),
        (2, 62.0, Color(0xFFC2783A)),
      ])
        Expanded(
          child: GestureDetector(
            onTap: () => onTap(top[index]),
            child: Column(
              children: [
                Avatar(top[index].name, size: index == 0 ? 68 : 54),
                const SizedBox(height: 6),
                Text(
                  top[index].isMe ? 'You' : top[index].name.split(' ').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  Fmt.number(top[index].points),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: height,
                  width: double.infinity,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14),
                    ),
                  ),
                  child: Text(
                    '${top[index].place}',
                    style: context.text.headlineMedium?.copyWith(
                      color: const Color(0xFF1C1030),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.onTap});

  final Rank rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: rank.isMe ? arenaPurple.withValues(alpha: 0.28) : Colors.transparent,
    child: ListTile(
      onTap: onTap,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${rank.place}',
              textAlign: TextAlign.center,
              style: context.text.titleSmall,
            ),
          ),
          Avatar(rank.name, size: 38),
        ],
      ),
      title: Text(
        rank.isMe ? '${rank.name} (you)' : rank.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(Fmt.number(rank.points), style: context.text.titleSmall),
    ),
  );
}
