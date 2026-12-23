import 'package:railmate/core/core.dart';

import '../../domain/notices.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';
import 'claim_page.dart';
import 'pass_form_page.dart';
import 'ticket_page.dart';
import 'train_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.delay ||
      NoticeKind.today => TicketPage(ticketId: notice.ticketId!),
      NoticeKind.claim => ClaimPage(ticketId: notice.ticketId!),
      NoticeKind.commute => TrainPage(
        trainId: notice.trainId!,
        date: DateTime.now().dateOnly,
      ),
      NoticeKind.pass => PassFormPage(
        renew: context.read<PassCubit>().items.firstWhere(
          (p) => 'pass-${p.id}' == notice.id,
        ),
      ),
    });
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead([
                    for (final n in notices) n.id,
                  ])
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All on track',
              message: 'Delays, claims and pass renewals will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final n = notices[i];
                final (icon, color) = switch (n.kind) {
                  NoticeKind.delay => (Icons.schedule_rounded, lateColor),
                  NoticeKind.today => (Icons.train_rounded, onTimeColor),
                  NoticeKind.claim => (Icons.payments_outlined, onTimeColor),
                  NoticeKind.commute => (Icons.route_rounded, lateColor),
                  NoticeKind.pass => (
                    Icons.badge_outlined,
                    context.colors.primary,
                  ),
                };
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, n),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: color.withValues(alpha: 0.13),
                        child: Icon(icon, size: 22, color: color),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(n.title, style: context.text.titleSmall),
                            Text(
                              n.body,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: read.contains(n.id)
                            ? Colors.transparent
                            : color,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
