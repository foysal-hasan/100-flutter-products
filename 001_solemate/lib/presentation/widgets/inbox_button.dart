import 'package:solemate/core/core.dart';

import '../../domain/bookmark.dart';
import '../../domain/drop.dart';
import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../../domain/size_alert.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/inbox_page.dart';

/// The current inbox; rebuilds with everything it derives from.
List<Notice> watchInbox(BuildContext context) {
  final preferences = context.watch<PreferencesCubit>().state;
  return buildInbox(
    now: DateTime.now(),
    sneakers: context.watch<CollectionCubit<Sneaker>>().items,
    drops: context.watch<CollectionCubit<Drop>>().items,
    entries: context.watch<CollectionCubit<DropEntry>>().items,
    reminders: context.watch<CollectionCubit<DropReminder>>().items,
    alerts: context.watch<CollectionCubit<SizeAlert>>().items,
    saved: context.watch<CollectionCubit<SavedItem>>().items,
    orders: context.watch<CollectionCubit<Order>>().items,
    sizes: preferences.sizes,
    muted: preferences.muted,
  );
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    final now = DateTime.now();
    final unread = watchInbox(
      context,
    ).where((n) => preferences.isUnread(n, now));
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread.length,
        isLabelVisible: unread.isNotEmpty,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
