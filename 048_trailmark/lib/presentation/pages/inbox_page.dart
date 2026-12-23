import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/hike.dart';
import '../../domain/inbox.dart';
import '../../domain/plan.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import 'awards_page.dart';
import 'plan_page.dart';
import 'trail_page.dart';

List<InboxItem> _items(BuildContext context) => buildInbox(
  trails: context.watch<CollectionCubit<Trail>>().items,
  plans: context.watch<CollectionCubit<PlannedHike>>().items,
  reports: context.watch<CollectionCubit<ConditionReport>>().items,
  challenges: context.watch<CollectionCubit<Challenge>>().items,
  hikes: context.watch<CollectionCubit<Hike>>().items,
  reviews: context.watch<CollectionCubit<Review>>().items,
  now: DateTime.now(),
);

int unreadCount(BuildContext context) {
  final read = context.watch<SettingsCubit>().state.readInbox;
  return _items(context).where((i) => !read.contains(i.id)).length;
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, InboxItem item) {
    context.read<SettingsCubit>().markRead([item.id]);
    context.push<void>(switch (item.kind) {
      InboxKind.plan => PlanPage(planId: item.targetId),
      InboxKind.condition ||
      InboxKind.review => TrailPage(trailId: item.targetId),
      InboxKind.challenge || InboxKind.trophy => const AwardsPage(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items(context);
    final read = context.watch<SettingsCubit>().state.readInbox;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (items.any((i) => !read.contains(i.id)))
            TextButton(
              onPressed: () => context.read<SettingsCubit>().markRead(
                items.map((i) => i.id),
              ),
              child: const Text('Mark all read'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Plans, trail warnings and awards appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final item = items[i];
                final unread = !read.contains(item.id);
                return AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => _open(context, item),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      IconBadge(
                        switch (item.kind) {
                          InboxKind.plan => Icons.event_rounded,
                          InboxKind.condition => Icons.warning_amber_rounded,
                          InboxKind.challenge => Icons.flag_rounded,
                          InboxKind.trophy => Icons.emoji_events_rounded,
                          InboxKind.review => Icons.rate_review_outlined,
                        },
                        color: item.kind == InboxKind.condition
                            ? const Color(0xFFD97706)
                            : context.colors.primary,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title, style: context.text.titleSmall),
                            const SizedBox(height: 3),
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
                        Icon(
                          Icons.circle,
                          size: 9,
                          color: context.colors.tertiary,
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
