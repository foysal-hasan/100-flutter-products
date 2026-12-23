import 'package:forumly/core/core.dart';

import '../../domain/karma.dart';

/// Karma total, rank, and progress to the next rank.
class RankCard extends StatelessWidget {
  const RankCard({super.key, required this.report, this.onTap});

  final KarmaReport report;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rank = report.rank;
    final next = rank.next;
    const ink = Colors.white;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Fmt.number(report.total),
                    style: context.text.displaySmall?.copyWith(
                      color: ink,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: Gap.sm),
                  Text(
                    'karma',
                    style: context.text.bodyLarge?.copyWith(
                      color: ink.withValues(alpha: 0.8),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    rank.label,
                    style: context.text.titleMedium?.copyWith(
                      color: const Color(0xFFFDBA74),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rank.progress(report.total),
                  minHeight: 7,
                  color: const Color(0xFFFB923C),
                  backgroundColor: ink.withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(height: Gap.sm),
              Text(
                next == null
                    ? 'Top rank reached'
                    : '${Fmt.number(next.from - report.total)} to ${next.label}'
                          ' · ${report.acceptedAnswers} accepted answers',
                style: context.text.bodySmall?.copyWith(
                  color: ink.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
