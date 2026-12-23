import 'package:tablevine/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/inbox_button.dart';
import 'alerts_page.dart';
import 'booking_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = watchActivity(context);
    final read = context.watch<PreferencesCubit>().state.readActivity;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: items.every((a) => read.contains(a.id))
                ? null
                : () => context.read<PreferencesCubit>().markRead(
                    items.map((a) => a.id),
                  ),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing to report',
              message: 'Reminders and open tables show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) => _ActivityRow(
                item: items[i],
                unread: !read.contains(items[i].id),
              ),
            ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item, required this.unread});

  final Activity item;
  final bool unread;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () {
      context.read<PreferencesCubit>().markRead([item.id]);
      context.push<void>(
        item.kind == ActivityKind.alert
            ? const AlertsPage()
            : BookingPage(id: item.targetId),
      );
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.lg,
        children: [
          Icon(switch (item.kind) {
            ActivityKind.reminder => Icons.event_seat_outlined,
            ActivityKind.deadline => Icons.hourglass_bottom_rounded,
            ActivityKind.alert => Icons.notifications_active_outlined,
            ActivityKind.diary => Icons.auto_stories_outlined,
          }, color: context.colors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(item.title, style: context.text.titleMedium),
                Text(
                  item.body,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (unread)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: CircleAvatar(
                radius: 4,
                backgroundColor: context.colors.primary,
              ),
            ),
        ],
      ),
    ),
  );
}
