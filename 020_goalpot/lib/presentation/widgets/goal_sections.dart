import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/money.dart';
import '../pots.dart';
import 'kit.dart';

/// Whether the pot will be full in time, and what it takes.
class PaceCard extends StatelessWidget {
  const PaceCard({super.key, required this.progress, required this.onWhatIf});

  final GoalProgress progress;
  final VoidCallback onWhatIf;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final projected = p.projected;
    return AppCard(
      onTap: p.isComplete ? null : onWhatIf,
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Pill(
                  p.isComplete
                      ? 'Goal reached'
                      : p.isOnTrack
                      ? 'On track'
                      : 'Behind plan',
                  color: p.isOnTrack
                      ? context.colors.primary
                      : context.colors.error,
                ),
                Text(
                  p.isComplete
                      ? 'This pot is full. Time to enjoy it.'
                      : projected == null
                      ? 'Make a deposit to see when you finish.'
                      : 'At this pace you finish around ${Fmt.date(projected)}.',
                  style: context.text.titleMedium,
                ),
                if (!p.isComplete)
                  Text(
                    '${context.money(p.neededPerMonth)} a month gets you there in time',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (!p.isComplete) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class MilestoneRow extends StatelessWidget {
  const MilestoneRow({super.key, required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final reached = progress.milestones;
    final tone = potTone(context, progress.goal);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          for (final step in const [25, 50, 75, 100])
            Expanded(
              child: Column(
                spacing: 4,
                children: [
                  Icon(
                    reached.containsKey(step)
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: reached.containsKey(step)
                        ? tone
                        : context.colors.outlineVariant,
                  ),
                  Text('$step%', style: context.text.titleSmall),
                  Text(
                    switch (reached[step]) {
                      final date? => Fmt.dayMonth(date),
                      null => context.money(
                        progress.goal.target * step / 100,
                        decimals: 0,
                      ),
                    },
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

/// What the money is for; items can be ticked off once bought.
class CostList extends StatelessWidget {
  const CostList({super.key, required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final goal = progress.goal;
    final paid = sumMoney(goal.costs.where((c) => c.paid).map((c) => c.amount));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('What it is for'),
        ListCard(
          indent: 56,
          children: [
            for (final (i, cost) in goal.costs.indexed)
              CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                value: cost.paid,
                onChanged: (_) => context.store<Goal>().update(
                  goal.copyWith(
                    costs: [
                      for (final (j, c) in goal.costs.indexed)
                        i == j ? c.toggled() : c,
                    ],
                  ),
                ),
                title: Text(
                  cost.name,
                  style: TextStyle(
                    decoration: cost.paid ? TextDecoration.lineThrough : null,
                  ),
                ),
                secondary: Text(
                  context.money(cost.amount, decimals: 0),
                  style: context.text.titleSmall,
                ),
              ),
            if (paid > 0)
              InfoRow(label: 'Already bought', value: context.money(paid)),
          ],
        ),
      ],
    );
  }
}

class MemberList extends StatelessWidget {
  const MemberList({super.key, required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final totals = progress.byMember;
    final me = context.select((AccountCubit c) => c.state.user?.name) ?? 'You';
    final people = ['', ...progress.goal.members];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Saving together'),
        ListCard(
          indent: 70,
          children: [
            for (final person in people)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                leading: Avatar(person.isEmpty ? me : person, size: 42),
                title: Text(person.isEmpty ? 'You' : person),
                titleTextStyle: context.text.titleSmall,
                subtitle: LinearProgressIndicator(
                  value: progress.saved <= 0
                      ? 0
                      : ((totals[person] ?? 0) / progress.saved).clamp(
                          0.0,
                          1.0,
                        ),
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(5),
                  color: potTone(context, progress.goal),
                  backgroundColor: potTone(
                    context,
                    progress.goal,
                  ).withValues(alpha: 0.15),
                ),
                trailing: Text(
                  context.money(totals[person] ?? 0),
                  style: context.text.titleSmall,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
