import 'package:calmspace/core/core.dart';

import '../../domain/practice.dart';
import '../widgets/scene_art.dart';
import 'journey_page.dart';

class MilestonesPage extends StatelessWidget {
  const MilestonesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = watchMilestones(context)
      ..sort((a, b) => b.progress.compareTo(a.progress));
    return Scaffold(
      appBar: AppBar(title: const Text('Milestones')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: all.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, index) => _MilestoneCard(all[index], index),
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  const _MilestoneCard(this.milestone, this.index);

  final Milestone milestone;
  final int index;

  static const _colors = [
    Color(0xFFD39B52),
    Color(0xFF5B7DB1),
    Color(0xFF6F8F72),
    Color(0xFFB5727F),
  ];

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 72,
          child: SceneArt(
            color: milestone.reached
                ? _colors[index % _colors.length]
                : const Color(0xFF9AA0AA),
            seed: index,
            radius: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(milestone.title, style: context.text.titleMedium),
              Text(
                milestone.detail,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (!milestone.reached) ...[
                const SizedBox(height: Gap.sm),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: milestone.progress,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Text(
                      '${milestone.current} of ${milestone.target}',
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (milestone.reached)
          Padding(
            padding: const EdgeInsets.only(left: Gap.sm),
            child: Icon(
              Icons.check_circle_rounded,
              color: context.colors.tertiary,
            ),
          ),
      ],
    ),
  );
}
