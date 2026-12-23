import 'package:classmate/core/core.dart';

import '../../domain/inbox.dart';
import '../cubits/settings_cubit.dart';
import '../planner_context.dart';
import 'assignment_page.dart';
import 'attendance_page.dart';
import 'exam_page.dart';
import 'focus_page.dart';
import 'gradebook_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice n) {
    context.read<ReadNoticesCubit>().markRead([n.id]);
    final planner = context.readPlanner();
    context.push<void>(switch (n.kind) {
      NoticeKind.overdue ||
      NoticeKind.due => AssignmentPage(assignmentId: n.targetId),
      NoticeKind.exam => ExamPage(examId: n.targetId),
      NoticeKind.attendance => AttendancePage(courseId: n.courseId),
      NoticeKind.grade => GradebookPage(courseId: n.courseId),
      NoticeKind.plan => FocusPage(
        courseId: n.courseId,
        planned: planner.sessions.where((s) => s.id == n.targetId).firstOrNull,
      ),
    });
  }

  @override
  Widget build(BuildContext context) {
    final notices = buildNotices(context.watchPlanner(), context.settings);
    final seen = context.watch<ReadNoticesCubit>().state;
    final unread = notices.where((n) => !seen.contains(n.id)).toList();
    final read = notices.where((n) => seen.contains(n.id)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: unread.isEmpty
                ? null
                : () => context.read<ReadNoticesCubit>().markRead(
                    unread.map((n) => n.id),
                  ),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are up to date',
              message: 'Deadlines, exams and new marks show up here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                for (final (label, list) in [
                  ('New', unread),
                  ('Earlier', read),
                ])
                  if (list.isNotEmpty) ...[
                    SectionHeader(
                      label,
                      padding: const EdgeInsets.only(top: 12, bottom: 10),
                    ),
                    Card(
                      child: Column(
                        children: [
                          for (final (i, n) in list.indexed) ...[
                            if (i > 0) const Divider(indent: 68),
                            _NoticeTile(
                              notice: n,
                              isRead: seen.contains(n.id),
                              onTap: () => _open(context, n),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
              ],
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({
    required this.notice,
    required this.isRead,
    required this.onTap,
  });

  final Notice notice;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (notice.kind) {
      NoticeKind.overdue => (Icons.error_outline_rounded, context.colors.error),
      NoticeKind.due => (Icons.event_rounded, context.colors.primary),
      NoticeKind.exam => (Icons.quiz_outlined, const Color(0xFF7C3AED)),
      NoticeKind.attendance => (
        Icons.how_to_reg_outlined,
        context.colors.error,
      ),
      NoticeKind.grade => (Icons.school_outlined, const Color(0xFF16A34A)),
      NoticeKind.plan => (Icons.timer_outlined, const Color(0xFFD97706)),
    };
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.13),
        child: Icon(icon, size: 20, color: tone),
      ),
      title: Text(
        notice.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall?.copyWith(
          fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: Text(notice.body, style: context.text.bodySmall),
      trailing: isRead
          ? null
          : CircleAvatar(radius: 4, backgroundColor: context.colors.primary),
    );
  }
}
