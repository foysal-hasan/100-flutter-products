import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';

/// Milestones of the current book as a vertical line.
class PlanTimeline extends StatelessWidget {
  const PlanTimeline({super.key, required this.club, required this.page});

  final Club club;
  final int page;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final next = planStatus(club.plan, page, now).next;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        children: [
          for (final (i, m) in club.plan.indexed)
            _Step(
              milestone: m,
              isDone: page >= m.page,
              isMissed: page < m.page && m.due.dateOnly.isBefore(now.dateOnly),
              isNext: m == next && page < m.page,
              isLast: i == club.plan.length - 1,
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.milestone,
    required this.isDone,
    required this.isMissed,
    required this.isNext,
    required this.isLast,
  });

  final Milestone milestone;
  final bool isDone;
  final bool isMissed;
  final bool isNext;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tone = isMissed
        ? context.colors.error
        : isDone || isNext
        ? context.colors.primary
        : context.colors.outlineVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : isMissed
                    ? Icons.error_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 22,
                color: tone,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: isDone ? tone : context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      isLast
                          ? 'The end, page ${milestone.page}'
                          : 'Page ${milestone.page}',
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: isNext ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                  Text(
                    Fmt.weekday(milestone.due),
                    style: context.text.bodyMedium?.copyWith(
                      color: isMissed ? context.colors.error : null,
                    ),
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
