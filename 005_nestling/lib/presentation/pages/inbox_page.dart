import 'package:nestling/core/core.dart';

import '../../domain/notice.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/home_widgets.dart';
import 'assembly_page.dart';
import 'order_detail_page.dart';
import 'samples_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    context.push<void>(switch (notice.kind) {
      NoticeKind.order => OrderDetailPage(orderId: notice.targetId),
      NoticeKind.samples => const SamplesPage(),
      NoticeKind.parts => AssemblyPage(itemId: notice.targetId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final notices = watchInbox(context);
    final read = context.watch<PreferencesCubit>().state.read;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: notices.any((n) => isUnread(n, read, now))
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
              message: 'Deliveries, samples and parts write to you here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final notice = notices[index];
                final isNew = isUnread(notice, read, now);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, notice),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Gap.md,
                    children: [
                      Icon(
                        switch (notice.kind) {
                          NoticeKind.order => Icons.local_shipping_outlined,
                          NoticeKind.samples => Icons.palette_outlined,
                          NoticeKind.parts => Icons.handyman_outlined,
                        },
                        color: isNew
                            ? context.colors.primary
                            : context.colors.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notice.title,
                              style: context.text.titleSmall?.copyWith(
                                fontWeight: isNew
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                            Text(
                              notice.body,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(Fmt.ago(notice.at), style: context.text.labelSmall),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
