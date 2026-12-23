import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../../domain/match.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/skills_page.dart';
import 'blocks.dart';
import 'job_card.dart';
import 'tone_pill.dart';

/// Explains the match score line by line.
class MatchCard extends StatelessWidget {
  const MatchCard(this.job, {super.key});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final match = matchJob(job, context.profile);
    final color = matchColor(match.score);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 16,
            children: [
              ProgressRing(
                value: match.score / 100,
                size: 68,
                thickness: 8,
                color: color,
                child: Text('${match.score}', style: context.text.titleLarge),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(match.label, style: context.text.titleMedium),
                    Muted(
                      '${match.matched.length} of ${job.skills.length} skills on your profile',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in match.matched)
                TonePill(
                  s,
                  icon: Icons.check_rounded,
                  color: const Color(0xFF059669),
                ),
              for (final s in match.missing)
                TonePill(
                  s,
                  icon: Icons.add_rounded,
                  color: context.colors.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 12),
          _Check('Salary meets your goal', match.salaryFits),
          _Check(
            job.remote ? 'You are open to remote work' : 'In your city',
            match.placeFits,
          ),
          _Check('${job.level.label} experience', match.levelFits),
          if (match.missing.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    context.push<void>(SkillsPage(suggestions: match.missing)),
                child: const Text('Add a skill you have'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.label, this.fits);

  final String label;
  final bool fits;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      spacing: 8,
      children: [
        Icon(
          fits ? Icons.check_circle_rounded : Icons.remove_circle_outline,
          size: 18,
          color: fits
              ? const Color(0xFF059669)
              : context.colors.onSurfaceVariant,
        ),
        Expanded(child: Text(label, style: context.text.bodyMedium)),
      ],
    ),
  );
}

/// Shows the job's middle salary on the range of comparable roles.
class SalaryCard extends StatelessWidget {
  const SalaryCard({super.key, required this.job, required this.insight});

  final Job job;
  final SalaryInsight insight;

  @override
  Widget build(BuildContext context) {
    final symbol = context.watch<PreferencesCubit>().state.currency.symbol;
    final difference = insight.difference(job.salaryMiddle);
    final percent = (difference.abs() * 100).round();
    final range = insight.high - insight.low;
    double place(double value) =>
        range == 0 ? 0.5 : ((value - insight.low) / range).clamp(0.0, 1.0);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            percent < 3
                ? 'In line with similar roles'
                : '$percent% ${difference > 0 ? 'above' : 'below'} similar roles',
            style: context.text.titleMedium,
          ),
          Muted(
            'Median of ${insight.sample} ${job.level.label.toLowerCase()} roles in ${job.field.label.toLowerCase()}',
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 22,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                alignment: Alignment.centerLeft,
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: context.colors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Positioned(
                    left: place(insight.median) * (box.maxWidth - 3),
                    child: Container(
                      width: 3,
                      height: 18,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Positioned(
                    left: place(job.salaryMiddle) * (box.maxWidth - 20),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: context.colors.tertiary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: context.colors.surfaceContainerLow,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Muted('$symbol${insight.low.round()}k')),
              Text(
                'Median $symbol${insight.median.round()}k',
                style: context.text.titleSmall,
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Muted('$symbol${insight.high.round()}k'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
