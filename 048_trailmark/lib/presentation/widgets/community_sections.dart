import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/hike.dart';
import '../../domain/trail.dart';
import '../pages/conditions_page.dart';
import 'bits.dart';
import 'review_sheet.dart';

/// Latest condition of a trail with a link to all reports.
class ConditionSection extends StatelessWidget {
  const ConditionSection({super.key, required this.trail});

  final Trail trail;

  @override
  Widget build(BuildContext context) {
    final report = currentCondition(
      context.watch<CollectionCubit<ConditionReport>>().items,
      trail.id,
      DateTime.now(),
    );
    void open() => context.push<void>(ConditionsPage(trail: trail));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader('Conditions', actionLabel: 'Reports', onAction: open),
        AppCard(
          onTap: open,
          color: report == null || report.status == TrailStatus.clear
              ? null
              : report.status.color.withValues(alpha: 0.1),
          child: report == null
              ? const Text('No reports in the last two weeks. Add the first.')
              : ConditionBody(report: report),
        ),
      ],
    );
  }
}

class ConditionBody extends StatelessWidget {
  const ConditionBody({super.key, required this.report});

  final ConditionReport report;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      IconBadge(report.status.icon, color: report.status.color),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(report.status.label, style: context.text.titleMedium),
            const SizedBox(height: 2),
            Text(report.note, style: context.text.bodyMedium),
            const SizedBox(height: 6),
            Text(
              '${report.author}, ${Fmt.ago(report.date)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, required this.trail});

  final Trail trail;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Review>>();
    final reviews = cubit.items.where((r) => r.trailId == trail.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final blocker = reviewBlocker(
      trail.id,
      reviews,
      context.watch<CollectionCubit<Hike>>().items.map((h) => h.trailId),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          reviews.isEmpty
              ? 'Reviews'
              : 'Reviews, ${averageStars(reviews).toStringAsFixed(1)}',
          actionLabel: 'Write one',
          onAction: () => blocker == null
              ? context.sheet<void>((_) => ReviewSheet(trailId: trail.id))
              : context.toast(blocker),
        ),
        if (reviews.isEmpty) const Text('Be the first to review this trail.'),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Avatar(r.author),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.mine ? '${r.author} (you)' : r.author,
                              style: context.text.titleSmall,
                            ),
                          ),
                          Text(Fmt.ago(r.date), style: context.text.bodySmall),
                        ],
                      ),
                      const SizedBox(height: 2),
                      RatingStars(r.stars.toDouble()),
                      const SizedBox(height: 4),
                      Text(r.text),
                    ],
                  ),
                ),
                if (r.mine)
                  IconButton(
                    tooltip: 'Delete my review',
                    onPressed: () {
                      cubit.remove(r.id);
                      showUndo(context, 'Review deleted', () => cubit.add(r));
                    },
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
