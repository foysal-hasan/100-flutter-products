import 'package:pulsefit/core/core.dart';

import '../../domain/milestones.dart';
import '../cubits/prefs_cubit.dart';
import '../training_context.dart';
import 'workout_detail_page.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final DateTime _seen = context.read<PrefsCubit>().state.unreadSince(
    DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PrefsCubit>().markInboxSeen();
    });
  }

  void _open(Notice notice) => notice.log == null
      ? context.pop<void>()
      : context.push<void>(WorkoutDetailPage(logId: notice.log!.id));

  @override
  Widget build(BuildContext context) {
    final notices = context.watchInbox();
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Records, goals and missed sessions show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 60),
              itemBuilder: (context, index) => _NoticeTile(
                notices[index],
                isNew: notices[index].date.isAfter(_seen),
                onTap: () => _open(notices[index]),
              ),
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile(this.notice, {required this.isNew, required this.onTap});

  final Notice notice;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (notice.kind) {
      NoticeKind.record => (
        Icons.workspace_premium_rounded,
        context.colors.tertiary,
      ),
      NoticeKind.goal => (Icons.flag_rounded, const Color(0xFF2FB673)),
      NoticeKind.missed => (Icons.event_busy_rounded, context.colors.error),
      NoticeKind.today => (
        Icons.fitness_center_rounded,
        context.colors.primary,
      ),
    };
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.16),
        child: Icon(icon, color: tone, size: 22),
      ),
      title: Text(notice.title),
      subtitle: Text(notice.body),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Text(
            notice.date.isSameDay(DateTime.now())
                ? 'Today'
                : Fmt.dayMonth(notice.date),
            style: context.text.labelSmall,
          ),
          if (isNew)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: context.colors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
