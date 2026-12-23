import 'package:pulsefit/core/core.dart';

import '../../domain/milestones.dart';
import '../training_context.dart';

class MilestonesPage extends StatelessWidget {
  const MilestonesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = milestones(
      context.watchLogs(),
      DateTime.now(),
      context.weeklyGoal,
    )..sort((a, b) => b.progress.compareTo(a.progress));
    final earned = all.where((m) => m.earned).toList();
    final next = all.where((m) => !m.earned).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Milestones')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (earned.isNotEmpty) ...[
            SectionHeader(
              '${earned.length} earned',
              padding: const EdgeInsets.only(bottom: Gap.md),
            ),
            for (final m in earned) _MilestoneRow(m),
          ],
          if (next.isNotEmpty) ...[
            const SectionHeader('Still to come'),
            for (final m in next) _MilestoneRow(m),
          ],
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow(this.milestone);

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final m = milestone;
    final tone = m.earned
        ? context.colors.tertiary
        : context.colors.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ProgressRing(
              value: m.progress,
              size: 52,
              thickness: 4,
              color: tone,
              child: Icon(
                m.earned
                    ? Icons.military_tech_rounded
                    : Icons.lock_outline_rounded,
                size: 24,
                color: tone,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title, style: context.text.titleMedium),
                  Text(
                    m.detail,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!m.earned)
              Text(
                '${Fmt.number(m.current)}/${Fmt.number(m.target)}',
                style: context.text.titleSmall,
              ),
          ],
        ),
      ),
    );
  }
}
