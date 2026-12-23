import 'package:pantrypal/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/pantry_item.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/inbox_button.dart';
import 'item_page.dart';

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
              title: 'All under control',
              message: 'Expiry dates and low stock show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(indent: 56),
              itemBuilder: (context, i) {
                final item = items[i];
                final unread = !read.contains(item.id);
                final tone = switch (item.kind) {
                  ActivityKind.expired => freshnessColor(Freshness.expired),
                  ActivityKind.today ||
                  ActivityKind.soon => freshnessColor(Freshness.soon),
                  ActivityKind.low ||
                  ActivityKind.budget => context.colors.primary,
                };
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: tone.withValues(alpha: 0.14),
                    child: Icon(
                      switch (item.kind) {
                        ActivityKind.expired => Icons.error_outline_rounded,
                        ActivityKind.today => Icons.today_rounded,
                        ActivityKind.soon => Icons.schedule_rounded,
                        ActivityKind.low => Icons.shopping_basket_outlined,
                        ActivityKind.budget => Icons.savings_outlined,
                      },
                      color: tone,
                      size: 21,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(item.body),
                  trailing: CircleAvatar(
                    radius: 4,
                    backgroundColor: unread
                        ? context.colors.primary
                        : Colors.transparent,
                  ),
                  onTap: () {
                    context.read<PreferencesCubit>().markRead([item.id]);
                    if (item.itemId case final id?) {
                      context.push<void>(ItemPage(id: id));
                    } else {
                      context.pop<void>();
                      AppShell.goTo(context, 3);
                    }
                  },
                );
              },
            ),
    );
  }
}
