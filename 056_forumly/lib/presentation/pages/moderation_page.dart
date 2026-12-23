import 'package:forumly/core/core.dart';

import '../../domain/forum_view.dart';
import '../../domain/moderation.dart';
import '../forum_actions.dart';
import '../forum_scope.dart';
import 'member_page.dart';
import 'thread_page.dart';

/// Reported posts of the communities the user moderates, plus past decisions.
class ModerationPage extends StatelessWidget {
  const ModerationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final forum = context.watchForum();
    final queue = moderationQueue(forum.reports, forum.communities, forum.meId);
    final settled = <String, Report>{
      for (final r in forum.reports)
        if (r.status != ReportStatus.open && forum.moderates(r.communityId))
          r.targetId: r,
    }.values.toList()..sort((a, b) => b.resolvedAt!.compareTo(a.resolvedAt!));
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Moderation'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'To review (${queue.length})'),
              Tab(text: 'Decided (${settled.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            if (queue.isEmpty)
              const EmptyState(
                icon: Icons.verified_user_rounded,
                title: 'All clear',
                message: 'Reported posts from your communities appear here.',
              )
            else
              ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: queue.length,
                separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
                itemBuilder: (_, i) => _CaseCard(item: queue[i], forum: forum),
              ),
            if (settled.isEmpty)
              const EmptyState(
                icon: Icons.history_rounded,
                title: 'No decisions yet',
                message: 'Posts you approve or remove are listed here.',
              )
            else
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final r in settled)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        r.status == ReportStatus.upheld
                            ? Icons.delete_sweep_rounded
                            : Icons.check_circle_rounded,
                        color: r.status == ReportStatus.upheld
                            ? context.colors.error
                            : const Color(0xFF16A34A),
                      ),
                      title: Text(
                        _describe(forum, r).text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${r.status == ReportStatus.upheld ? 'Removed' : 'Approved'} · ${r.reason.label} · ${Fmt.ago(r.resolvedAt!)}',
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

typedef _Subject = ({String text, String? authorId, String? threadId});

_Subject _describe(ForumView forum, Report r) {
  if (r.target == ReportTarget.thread) {
    final t = forum.thread(r.targetId);
    return (
      text: t == null ? 'Deleted thread' : '${t.title}\n${t.body}',
      authorId: t?.authorId,
      threadId: t?.id,
    );
  }
  final reply = forum.replies.where((x) => x.id == r.targetId).firstOrNull;
  return (
    text: reply?.body ?? 'Deleted reply',
    authorId: reply?.authorId,
    threadId: reply?.threadId,
  );
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, required this.forum});

  final ReportCase item;
  final ForumView forum;

  @override
  Widget build(BuildContext context) {
    final subject = _describe(forum, item.first);
    final author = subject.authorId;
    final reasons = {for (final r in item.reports) r.reason.label}.join(', ');
    final notes = [
      for (final r in item.reports)
        if (r.note.isNotEmpty) r,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      reasons,
                      icon: Icons.flag_rounded,
                      color: context.colors.error,
                    ),
                    if (item.isUrgent)
                      Pill('Urgent', color: context.colors.tertiary),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              Text(
                item.reporters == 1 ? '1 report' : '${item.reporters} reports',
                style: context.text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          InkWell(
            onTap: subject.threadId == null
                ? null
                : () => context.push<void>(
                    ThreadPage(threadId: subject.threadId!),
                  ),
            child: Text(
              subject.text,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge,
            ),
          ),
          const SizedBox(height: Gap.sm),
          if (author != null)
            InkWell(
              onTap: () => context.push<void>(MemberPage(memberId: author)),
              child: Text(
                '${context.nameOf(forum, author)} in ${forum.community(item.first.communityId)?.name} · ${item.first.target.name}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
          for (final r in notes)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: Gap.sm),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.colors.onSurface.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '"${r.note}" ${context.nameOf(forum, r.reporterId)}',
                style: context.text.bodySmall,
              ),
            ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.resolveCase(item, remove: false),
                  child: const Text('Approve'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.colors.error,
                    foregroundColor: context.colors.onError,
                  ),
                  onPressed: () => context.resolveCase(item, remove: true),
                  child: const Text('Remove'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
