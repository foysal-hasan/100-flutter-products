import 'package:brewhouse/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/clock.dart';
import '../../domain/gift.dart';
import '../../domain/pickup_order.dart';
import '../../domain/wallet.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/inbox_page.dart';

/// Computes the inbox from the live collections.
List<Activity> watchActivity(BuildContext context) => buildActivity(
  orders: context.watch<CollectionCubit<PickupOrder>>().items,
  wallet: context.watch<CollectionCubit<WalletEntry>>().items,
  gifts: context.watch<CollectionCubit<Gift>>().items,
  pass: context.watchPass(),
  now: Clock.now(),
);

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readActivity;
    final unread = watchActivity(
      context,
    ).where((a) => !read.contains(a.id)).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}
