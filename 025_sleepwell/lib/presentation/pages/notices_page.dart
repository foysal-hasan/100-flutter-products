import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../cubits/sleep_cubits.dart';
import 'debt_page.dart';
import 'night_page.dart';
import 'routine_page.dart';
import 'week_page.dart';

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  late final DateTime _seen =
      context.read<NoticesSeenCubit>().state ??
      DateTime.now().subtract(const Duration(days: 4));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NoticesSeenCubit>().markSeen();
    });
  }

  void _open(Notice notice) => context.push<void>(switch (notice.kind) {
    NoticeKind.bedtime => const RoutinePage(),
    NoticeKind.debt => const DebtPage(),
    NoticeKind.report => WeekPage(
      day: notice.date.subtract(const Duration(days: 3)),
    ),
    NoticeKind.best => NightPage(id: notice.nightId!),
  });

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    return Scaffold(
      appBar: AppBar(title: const Text('Notices')),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Weekly reports and best nights arrive here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 56),
              itemBuilder: (context, i) => _NoticeTile(
                notices[i],
                isNew: notices[i].date.isAfter(_seen),
                onTap: () => _open(notices[i]),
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
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 6),
    onTap: onTap,
    leading: CircleAvatar(
      backgroundColor: context.colors.primary.withValues(alpha: 0.18),
      child: Icon(switch (notice.kind) {
        NoticeKind.bedtime => Icons.bedtime_rounded,
        NoticeKind.debt => Icons.hourglass_bottom_rounded,
        NoticeKind.report => Icons.calendar_view_week_rounded,
        NoticeKind.best => Icons.nightlight_rounded,
      }, color: context.colors.primary),
    ),
    title: Text(
      notice.title,
      style: TextStyle(fontWeight: isNew ? FontWeight.w700 : null),
    ),
    subtitle: Text(notice.body),
    trailing: Text(
      notice.date.isSameDay(DateTime.now())
          ? 'Today'
          : Fmt.dayMonth(notice.date),
      style: context.text.labelMedium,
    ),
  );
}
