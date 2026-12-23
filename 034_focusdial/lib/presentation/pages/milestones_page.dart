import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/insights.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/visuals.dart';

class MilestonesPage extends StatelessWidget {
  const MilestonesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<CollectionCubit<FocusSession>>().state.items;
    final goal = context.select((PrefsCubit c) => c.state.dailyGoal);
    final all = milestones(sessions, goal);
    final open = all.where((m) => !m.isReached).toList()
      ..sort((a, b) => b.progress.compareTo(a.progress));
    final reached = all.where((m) => m.isReached).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Milestones')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              ProgressRing(
                value: reached.length / all.length,
                size: 92,
                thickness: 10,
                child: Text(
                  '${reached.length}/${all.length}',
                  style: context.text.titleLarge,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  open.isEmpty
                      ? 'Every milestone reached. Enjoy it.'
                      : 'Closest now: ${open.first.title.toLowerCase()}, ${Fmt.percent(open.first.progress)} there.',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          if (open.isNotEmpty) const SectionHeader('In progress'),
          for (final milestone in open) _MilestoneRow(milestone: milestone),
          if (reached.isNotEmpty) const SectionHeader('Reached'),
          for (final milestone in reached) _MilestoneRow(milestone: milestone),
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({required this.milestone});

  final Milestone milestone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 21,
            backgroundColor: milestone.isReached
                ? const Color(0xFFEAB308)
                : context.colors.outlineVariant,
            child: Icon(
              milestone.isReached
                  ? Icons.emoji_events_rounded
                  : Icons.lock_outline_rounded,
              size: 20,
              color: milestone.isReached
                  ? const Color(0xFF3B2A00)
                  : context.muted,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(milestone.title, style: context.text.titleMedium),
                Text(
                  milestone.description,
                  style: context.text.bodySmall?.copyWith(color: context.muted),
                ),
                if (!milestone.isReached) ...[
                  const SizedBox(height: Gap.sm),
                  LinearProgressIndicator(
                    value: milestone.progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(6),
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ],
              ],
            ),
          ),
          if (!milestone.isReached) ...[
            const SizedBox(width: Gap.md),
            Text(
              Fmt.percent(milestone.progress),
              style: context.text.labelLarge,
            ),
          ],
        ],
      ),
    ),
  );
}
