import 'package:clinicly/core/core.dart';

import '../../domain/billing.dart';
import '../../domain/notices.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/care_context.dart';
import '../widgets/layout.dart';
import 'bills_page.dart';
import 'record_page.dart';
import 'visit_page.dart';

/// Notices that appeared since the page was last opened.
int unreadNotices(BuildContext context) {
  final seen = context.prefs.noticesSeenAt;
  final notices = context.notices;
  return seen == null
      ? notices.length
      : notices.where((n) => n.at.isAfter(seen)).length;
}

class NoticesPage extends StatefulWidget {
  const NoticesPage({super.key});

  @override
  State<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends State<NoticesPage> {
  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsCubit>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => prefs.markNoticesSeen(),
    );
  }

  void _open(Notice notice) {
    switch (notice.kind) {
      case NoticeKind.bill:
        final bill = context.read<CollectionCubit<Bill>>().byId(
          notice.targetId,
        );
        if (bill != null) context.sheet<void>((_) => BillSheet(bill: bill));
      case NoticeKind.record:
        context.push<void>(RecordPage(recordId: notice.targetId));
      case _:
        context.push<void>(VisitPage(visitId: notice.targetId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.notices;
    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are up to date',
              message: 'Reminders, bills and new records appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final notice = notices[i];
                final (icon, color) = switch (notice.kind) {
                  NoticeKind.reminder => (
                    Icons.event_rounded,
                    context.colors.primary,
                  ),
                  NoticeKind.checkIn => (
                    Icons.how_to_reg_outlined,
                    context.colors.primary,
                  ),
                  NoticeKind.earlier => (
                    Icons.bolt_rounded,
                    context.colors.tertiary,
                  ),
                  NoticeKind.bill => (
                    Icons.receipt_long_outlined,
                    context.colors.tertiary,
                  ),
                  NoticeKind.record => (
                    Icons.description_outlined,
                    const Color(0xFF4F7BE0),
                  ),
                  NoticeKind.review => (
                    Icons.star_rounded,
                    const Color(0xFFF5A524),
                  ),
                };
                return InfoRow(
                  leading: TintedIcon(icon, color: color),
                  title: notice.title,
                  subtitle: notice.body,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(notice),
                );
              },
            ),
    );
  }
}
