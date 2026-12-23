import 'package:plantora/core/core.dart';

import '../../domain/garden.dart';
import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../cubits/preferences_cubit.dart';
import '../garden_desk.dart';
import '../pages/account_page.dart';
import '../pages/inbox_page.dart';

/// The current inbox; rebuilds with everything it derives from.
List<Notice> watchInbox(BuildContext context) {
  return buildInbox(
    now: DateTime.now(),
    schedule: watchSchedule(context),
    plants: context.watch<CollectionCubit<GardenPlant>>().items,
    orders: context.watch<CollectionCubit<Order>>().items,
  );
}

/// Older messages count as seen.
bool isUnread(Notice notice, Set<String> read, DateTime now) =>
    !read.contains(notice.id) && now.difference(notice.at).inDays < 14;

/// Inbox and account buttons shared by the tab pages.
class AccountActions extends StatelessWidget {
  const AccountActions({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final read = context.watch<PreferencesCubit>().state.read;
    final unread = watchInbox(context).where((n) => isUnread(n, read, now));
    final name = context.select((AccountCubit c) => c.state.user?.name);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Inbox',
          onPressed: () => context.push<void>(const InboxPage()),
          icon: Badge.count(
            count: unread.length,
            isLabelVisible: unread.isNotEmpty,
            child: const Icon(Icons.notifications_none_rounded),
          ),
        ),
        IconButton(
          tooltip: 'Account',
          onPressed: () => context.push<void>(const AccountPage()),
          icon: Avatar(name ?? 'Guest', size: 32),
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}
