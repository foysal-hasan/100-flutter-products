import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../../domain/job.dart';
import '../../domain/job_filter.dart';
import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'application_page.dart';
import 'job_page.dart';
import 'saved_page.dart';

extension InboxContext on BuildContext {
  List<Notice> get inbox => notices(
    jobs: watch<CollectionCubit<Job>>().items,
    applications: watch<CollectionCubit<Application>>().items,
    interviews: watch<CollectionCubit<Interview>>().items,
    saved: watch<CollectionCubit<SavedJob>>().items,
    searches: watch<CollectionCubit<SavedSearch>>().items,
    now: DateTime.now(),
    followUpDays: watch<PreferencesCubit>().state.followUpDays,
  );
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context.inbox.where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Updates',
      color: color,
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
    NoticeKind.interview => (Icons.event_rounded, const Color(0xFFD97706)),
    NoticeKind.offer => (Icons.celebration_outlined, const Color(0xFF059669)),
    NoticeKind.followUp => (
      Icons.mark_email_unread_outlined,
      const Color(0xFF7C3AED),
    ),
    NoticeKind.closing => (
      Icons.hourglass_bottom_rounded,
      const Color(0xFFDC2626),
    ),
    NoticeKind.search => (Icons.manage_search_rounded, const Color(0xFF2563EB)),
  };

  static Widget _page(Notice n) => switch (n.kind) {
    NoticeKind.closing => JobPage(jobId: n.targetId),
    NoticeKind.search => const SavedPage(),
    _ => ApplicationPage(applicationId: n.targetId),
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final read = cubit.state.readNotices;
    final items = context.inbox;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates'),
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
              title: 'Nothing new',
              message: 'Interviews, offers, deadlines and new matches.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
                        subtitle: n.detail,
                        trailing: read.contains(n.id)
                            ? null
                            : CircleAvatar(
                                radius: 4,
                                backgroundColor: context.colors.primary,
                              ),
                        onTap: () {
                          cubit.markRead([n.id]);
                          context.push<void>(_page(n));
                        },
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
