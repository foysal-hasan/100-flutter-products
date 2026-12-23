import 'package:salonly/core/core.dart';

import '../../domain/notices.dart';
import '../cubits/prefs_cubit.dart';
import '../salon.dart';
import 'booking_page.dart';
import 'review_page.dart';
import 'visit_page.dart';

class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

  void _open(BuildContext context, Notice notice, Salon salon) {
    context.read<PrefsCubit>().markSeen([notice.id]);
    final visit = salon.visits.where((v) => v.id == notice.visitId).firstOrNull;
    final wait = notice.waitlist;
    final service = wait == null ? null : salon.service(wait.serviceId);
    if (service != null) {
      context.push<void>(
        BookingPage(
          service: service,
          artistId: wait!.artistId.isEmpty ? null : wait.artistId,
          day: wait.day,
        ),
      );
    } else if (visit != null && notice.kind == NoticeKind.review) {
      context.push<void>(ReviewPage(visit: visit));
    } else {
      context.push<void>(VisitPage(id: notice.visitId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final notices = salon.notices;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notices'),
        actions: [
          TextButton(
            onPressed: salon.unseenNotices == 0
                ? null
                : () => context.read<PrefsCubit>().markSeen(
                    notices.map((n) => n.id),
                  ),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Reminders and free waitlist times appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final n = notices[i];
                final unread = !salon.prefs.seenNotices.contains(n.id);
                return AppCard(
                  onTap: () => _open(context, n, salon),
                  child: Row(
                    spacing: Gap.md,
                    children: [
                      CircleAvatar(
                        backgroundColor: context.colors.primary.withValues(
                          alpha: 0.12,
                        ),
                        child: Icon(
                          n.kind.icon,
                          color: context.colors.primary,
                          size: 21,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(n.title, style: context.text.titleMedium),
                            Text(n.body, style: context.text.bodyMedium),
                          ],
                        ),
                      ),
                      if (unread)
                        Badge(
                          backgroundColor: context.colors.primary,
                          smallSize: 9,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
