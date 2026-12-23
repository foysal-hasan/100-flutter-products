import 'package:daybook/core/core.dart';

import '../../domain/writing_stats.dart';

class MilestonesPage extends StatelessWidget {
  const MilestonesPage({super.key, required this.goals});

  final List<Milestone> goals;

  @override
  Widget build(BuildContext context) {
    final sorted = [
      ...goals.where((g) => g.reached),
      ...goals.where((g) => !g.reached).toList()
        ..sort((a, b) => b.progress.compareTo(a.progress)),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Milestones')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final goal = sorted[i];
          return AppCard(
            child: Row(
              children: [
                ProgressRing(
                  value: goal.progress,
                  size: 52,
                  thickness: 5,
                  color: goal.reached ? context.colors.tertiary : null,
                  child: goal.reached
                      ? Icon(
                          Icons.check_rounded,
                          color: context.colors.tertiary,
                        )
                      : Text(
                          Fmt.percent(goal.progress),
                          style: context.text.labelSmall,
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: context.text.titleLarge?.copyWith(fontSize: 18),
                      ),
                      Text(
                        goal.reached
                            ? goal.description
                            : '${goal.description}: '
                                  '${Fmt.number(goal.current)} of '
                                  '${Fmt.number(goal.target)}',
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
        },
      ),
    );
  }
}
