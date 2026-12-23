import 'package:courseway/core/core.dart';

import '../../domain/notice.dart';
import '../cubits/profile_cubit.dart';
import '../learn_context.dart';
import 'certificate_page.dart';
import 'course_page.dart';
import 'project_page.dart';
import 'quiz_page.dart';
import 'thread_page.dart';

/// Plan, answers, open steps and course updates.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  IconData _icon(NoticeKind kind) => switch (kind) {
    NoticeKind.plan => Icons.event_note_rounded,
    NoticeKind.reply => Icons.forum_rounded,
    NoticeKind.project => Icons.design_services_rounded,
    NoticeKind.quiz => Icons.quiz_rounded,
    NoticeKind.certificate => Icons.workspace_premium_rounded,
    NoticeKind.update => Icons.new_releases_rounded,
  };

  void _open(BuildContext context, Notice notice) {
    context.read<ProfileCubit>().change((p) => p.markRead([notice.id]));
    final id = notice.targetId;
    context.push<void>(switch (notice.kind) {
      NoticeKind.reply => ThreadPage(threadId: id),
      NoticeKind.project => ProjectPage(courseId: id),
      NoticeKind.quiz => QuizPage(courseId: id),
      NoticeKind.certificate => CertificatePage(courseId: id),
      NoticeKind.plan || NoticeKind.update => CoursePage(courseId: id),
    });
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices;
    final read = context.watchProfile.readNotices;
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<ProfileCubit>().change(
                    (p) => p.markRead([for (final n in notices) n.id]),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message: 'Answers, open quizzes and updates show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final notice = notices[i];
                final isUnread = !read.contains(notice.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, notice),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Icon(
                        _icon(notice.kind),
                        color: isUnread
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              notice.title,
                              style: context.text.titleSmall?.copyWith(
                                fontSize: 15,
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            Text(
                              notice.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              Fmt.dayMonth(notice.at),
                              style: context.text.labelMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUnread)
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: context.colors.tertiary,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
