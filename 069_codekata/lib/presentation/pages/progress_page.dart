import 'package:codekata/core/core.dart';

import '../../domain/dojo.dart';
import '../../domain/progress.dart';
import '../dojo_context.dart';
import '../widgets/heatmap.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final answers = dojo.days.fold(0, (s, d) => s + d.answers);
    final correct = dojo.days.fold(0, (s, d) => s + d.correct);
    final weak = topicScores(dojo.katas, dojo.recalls).take(5).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: CollectionView<PracticeDay>(
        empty: const EmptyState(
          icon: Icons.insights_rounded,
          title: 'No practice yet',
          message: 'Solve a challenge or answer a quiz to see your progress.',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(Fmt.number(dojo.points), style: context.text.displayMedium),
            Text(
              'points, ${dojo.rank.name}',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Heatmap(
              now: dojo.now,
              points: {for (final d in dojo.days) d.id: d.points},
              color: context.pass,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final (value, label) in [
                  ('${dojo.streak}', 'day streak'),
                  (
                    '${dojo.solvedCount}/${dojo.challenges.length}',
                    'challenges',
                  ),
                  (
                    answers == 0 ? '--' : Fmt.percent(correct / answers),
                    'right answers',
                  ),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(value, style: context.text.headlineSmall),
                        Text(label, style: context.text.bodySmall),
                      ],
                    ),
                  ),
              ],
            ),
            if (weak.isNotEmpty) ...[
              const SectionHeader('Weakest topics'),
              for (final t in weak) _TopicRow(score: t),
            ],
            const SectionHeader('Badges'),
            _Badges(dojo: dojo),
          ],
        ),
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({required this.score});

  final TopicScore score;

  @override
  Widget build(BuildContext context) {
    final ratio = score.correct / score.seen;
    final tone = ratio < 0.6 ? context.colors.error : context.pass;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(score.topic, style: context.text.titleSmall),
              ),
              Text(
                '${score.correct} of ${score.seen}',
                style: context.text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            color: tone,
            backgroundColor: tone.withValues(alpha: 0.16),
          ),
        ],
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.dojo});

  final Dojo dojo;

  @override
  Widget build(BuildContext context) => GridView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 240,
      mainAxisExtent: 134,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    children: [
      for (final b in dojo.badges)
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                b.progress >= 1
                    ? Icons.workspace_premium_rounded
                    : Icons.lock_outline_rounded,
                color: b.progress >= 1
                    ? const Color(0xFFF5A524)
                    : context.colors.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(b.title, style: context.text.titleSmall),
              Expanded(
                child: Text(
                  b.how,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (b.progress < 1)
                LinearProgressIndicator(
                  value: b.progress,
                  minHeight: 4,
                  color: context.pass,
                  backgroundColor: context.pass.withValues(alpha: 0.16),
                ),
            ],
          ),
        ),
    ],
  );
}
