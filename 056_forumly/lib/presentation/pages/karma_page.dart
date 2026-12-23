import 'package:forumly/core/core.dart';

import '../../domain/karma.dart';
import '../forum_scope.dart';
import '../widgets/rank_card.dart';
import '../widgets/thread_card.dart';
import 'community_page.dart';

class KarmaPage extends StatelessWidget {
  const KarmaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final report = karmaReport(
      userId: forum.meId,
      viewerId: forum.meId,
      threads: forum.threads,
      replies: forum.replies,
      now: DateTime.now(),
    );
    final top = report.byCommunity.firstOrNull?.points ?? 0;
    final posts = report.weekly.fold<int>(0, (sum, n) => sum + n);
    return Scaffold(
      appBar: AppBar(title: const Text('Karma')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          RankCard(report: report),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Threads',
                  value: Fmt.number(report.fromThreads),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Replies',
                  value: Fmt.number(report.fromReplies),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Answers',
                  value: '+${report.fromAnswers}',
                ),
              ),
            ],
          ),
          const SectionHeader('Posts per week'),
          AppCard(
            child: BarChart(
              height: 140,
              highlight: report.weekly.length - 1,
              format: (v) => v == 0 ? '' : '${v.round()}',
              points: [
                for (final (i, n) in report.weekly.indexed)
                  ChartPoint(
                    i == report.weekly.length - 1
                        ? 'Now'
                        : '-${report.weekly.length - 1 - i}w',
                    n.toDouble(),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Gap.sm),
            child: Text(
              '$posts posts in the last ${report.weekly.length} weeks',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          const SectionHeader('Where it comes from'),
          if (report.byCommunity.isEmpty)
            const Text('Post or reply somewhere to start earning karma.'),
          for (final share in report.byCommunity)
            if (forum.community(share.communityId) case final c?)
              InkWell(
                onTap: () =>
                    context.push<void>(CommunityPage(communityId: c.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(c.name, style: context.text.titleSmall),
                          ),
                          Text(
                            Fmt.number(share.points),
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          minHeight: 8,
                          value: top <= 0
                              ? 0
                              : (share.points / top).clamp(0.0, 1.0),
                          color: c.color,
                          backgroundColor: c.color.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (report.bestThread case final best?) ...[
            const SectionHeader('Your best thread'),
            ThreadCard(thread: best, forum: forum),
          ],
        ],
      ),
    );
  }
}
