import 'package:staffly/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/onboarding.dart';
import '../../domain/records.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'employee_page.dart';
import 'leave_page.dart';
import 'news_page.dart';
import 'onboarding_page.dart';
import 'time_form_page.dart';

extension InboxContext on BuildContext {
  List<Notice> get inbox => notices(
    employees: employees,
    requests: leave,
    entries: timeEntries,
    onboardings: watch<CollectionCubit<Onboarding>>().items,
    documents: watch<CollectionCubit<EmployeeDocument>>().items,
    news: watch<CollectionCubit<Announcement>>().items,
    access: access,
    now: DateTime.now(),
  );
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context.inbox.where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  static (IconData, Color) _style(NoticeKind kind) => switch (kind) {
    NoticeKind.approval => (Icons.how_to_reg_rounded, const Color(0xFFD97706)),
    NoticeKind.decision => (
      Icons.beach_access_outlined,
      const Color(0xFF059669),
    ),
    NoticeKind.forgotten => (Icons.timer_off_outlined, const Color(0xFFDC2626)),
    NoticeKind.onboarding => (Icons.checklist_rounded, const Color(0xFF0D9488)),
    NoticeKind.document => (
      Icons.description_outlined,
      const Color(0xFFDC2626),
    ),
    NoticeKind.news => (Icons.campaign_outlined, const Color(0xFF7C3AED)),
  };

  void _open(BuildContext context, Notice n) {
    context.read<PreferencesCubit>().markRead([n.id]);
    final entry = context.read<CollectionCubit<TimeEntry>>().byId(n.targetId);
    context.push<void>(switch (n.kind) {
      NoticeKind.approval ||
      NoticeKind.decision => LeaveDetailPage(requestId: n.targetId),
      NoticeKind.forgotten => TimeFormPage(entry: entry),
      NoticeKind.onboarding => OnboardingDetailPage(onboardingId: n.targetId),
      NoticeKind.document => EmployeePage(employeeId: n.targetId),
      NoticeKind.news => NewsDetailPage(newsId: n.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final read = cubit.state.readNotices;
    final items = context.inbox;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: items.any((n) => !read.contains(n.id))
                ? () => cubit.markRead(items.map((n) => n.id))
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message: 'Requests, decisions, deadlines and news.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                RowGroup(
                  children: [
                    for (final n in items)
                      InfoTile(
                        leading: IconTile(
                          _style(n.kind).$1,
                          color: _style(n.kind).$2,
                        ),
                        title: n.title,
                        titleLines: 2,
                        subtitle: n.detail,
                        trailing: read.contains(n.id)
                            ? null
                            : CircleAvatar(
                                radius: 4,
                                backgroundColor: context.colors.primary,
                              ),
                        onTap: () => _open(context, n),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
