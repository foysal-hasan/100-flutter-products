import 'package:goalpot/core/core.dart';

import '../../domain/money.dart';
import '../pots.dart';
import '../widgets/pot_jar.dart';
import 'goal_detail_page.dart';

/// Pots whose money was spent on what it was saved for.
class FinishedPage extends StatelessWidget {
  const FinishedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pots = context.watchPots().where((p) => !p.goal.isActive).toList()
      ..sort((a, b) => b.goal.finishedOn!.compareTo(a.goal.finishedOn!));
    return Scaffold(
      appBar: AppBar(title: const Text('Came true')),
      body: pots.isEmpty
          ? const EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'Not yet',
              message: 'Finished pots are kept here with their story.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                for (final p in pots)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      onTap: () =>
                          context.push<void>(GoalDetailPage(id: p.goal.id)),
                      child: Row(
                        spacing: 16,
                        children: [
                          PotJar(progress: p, height: 78),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 3,
                              children: [
                                Text(
                                  p.goal.name,
                                  style: context.text.titleMedium,
                                ),
                                Text(
                                  '${context.money(p.saved)} in ${daysBetween(p.goal.created, p.goal.finishedOn!)} days',
                                  style: context.text.bodyMedium,
                                ),
                                Text(
                                  'Finished ${Fmt.date(p.goal.finishedOn!)}',
                                  style: context.text.bodySmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: Color(0xFFF59E0B),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
