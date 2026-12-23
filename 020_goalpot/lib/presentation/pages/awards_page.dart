import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../pots.dart';

const _icons = {
  'drop': Icons.water_drop_rounded,
  'flame': Icons.local_fire_department_rounded,
  'bolt': Icons.bolt_rounded,
  'coin': Icons.toll_rounded,
  'star': Icons.star_rounded,
  'flag': Icons.flag_rounded,
};

class AwardsPage extends StatelessWidget {
  const AwardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final list =
        awards(context.watchPots(), context.watchAll<Entry>(), DateTime.now())
          ..sort(
            // Next goals first, closest on top; earned ones follow.
            (a, b) => a.isEarned != b.isEarned
                ? (a.isEarned ? 1 : -1)
                : b.ratio.compareTo(a.ratio),
          );
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 186,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: list.length,
        itemBuilder: (_, i) => _AwardCard(award: list[i]),
      ),
    );
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard({required this.award});

  final Award award;

  @override
  Widget build(BuildContext context) {
    final earned = award.isEarned;
    const gold = Color(0xFFF59E0B);
    final tone = earned ? gold : context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ProgressRing(
            value: award.ratio,
            size: 74,
            thickness: 7,
            color: earned ? gold : context.colors.primary,
            child: Icon(_icons[award.icon], color: tone, size: 30),
          ),
          const SizedBox(height: 12),
          Text(
            award.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            earned
                ? 'Earned'
                : '${Fmt.compact(award.value.floor())} of ${Fmt.compact(award.goal)} ${award.unit}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
