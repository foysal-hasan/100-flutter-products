import 'package:brewhouse/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/inbox_button.dart';
import 'gifts_page.dart';
import 'order_page.dart';
import 'pass_page.dart';
import 'rewards_page.dart';
import 'top_up_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Activity item) {
    context.read<PreferencesCubit>().markRead([item.id]);
    context.push<void>(switch (item.kind) {
      ActivityKind.order => OrderPage(id: item.orderId!),
      ActivityKind.reward => const RewardsPage(),
      ActivityKind.pass => const PassPage(),
      ActivityKind.gift => const GiftsPage(),
      ActivityKind.wallet => const TopUpPage(),
    });
  }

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
              title: 'Nothing new',
              message: 'Orders, gifts and rewards show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final item = items[i];
                final unread = !read.contains(item.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, item),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Gap.md,
                    children: [
                      CircleAvatar(
                        backgroundColor: context.colors.primary.withValues(
                          alpha: unread ? 1 : 0.12,
                        ),
                        child: Icon(
                          switch (item.kind) {
                            ActivityKind.order => Icons.coffee_rounded,
                            ActivityKind.reward => Icons.stars_rounded,
                            ActivityKind.pass => Icons.loyalty_rounded,
                            ActivityKind.gift => Icons.redeem_rounded,
                            ActivityKind.wallet => Icons.credit_card_rounded,
                          },
                          size: 20,
                          color: unread
                              ? context.colors.onPrimary
                              : context.colors.primary,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: context.text.titleSmall),
                            Text(
                              item.body,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        agoLabel(item.at),
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
