import 'package:velour/core/core.dart';

import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/house_widgets.dart';
import 'appointment_page.dart';
import 'order_detail_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.order => OrderDetailPage(orderId: notice.targetId),
      NoticeKind.appointment => AppointmentPage(appointmentId: notice.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final notices = watchInbox(context);
    final read = context.watch<PreferencesCubit>().state.read;
    final hasUnread = notices.any((n) => isUnread(n, read, now));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead(
                    notices.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.mail_outline_rounded,
              title: 'No messages',
              message: 'Deliveries, trials and appointments write to you here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final notice = notices[index];
                final isNew = isUnread(notice, read, now);
                return InkWell(
                  onTap: () => _open(context, notice),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Gap.md,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Icon(
                            Icons.circle,
                            size: 8,
                            color: isNew
                                ? context.colors.tertiary
                                : Colors.transparent,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notice.title,
                                style: context.text.titleMedium?.copyWith(
                                  fontWeight: isNew
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                notice.body,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(Fmt.ago(notice.at), style: context.text.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
