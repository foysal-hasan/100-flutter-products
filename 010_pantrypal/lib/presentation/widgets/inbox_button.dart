import 'package:pantrypal/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/clock.dart';
import '../../domain/insights.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/inbox_page.dart';

/// Computes the inbox from stock, history and settings.
List<Activity> watchActivity(BuildContext context) {
  final now = Clock.now();
  final preferences = context.watch<PreferencesCubit>().state;
  final insights = PantryInsights.from(
    context.watch<CollectionCubit<PantryEvent>>().items,
    now,
    monthCount: 1,
  );
  return buildActivity(
    items: context.watch<CollectionCubit<PantryItem>>().items,
    budget: BudgetStatus.of(preferences.budget, insights.thisMonth.bought, now),
    soonDays: preferences.soonDays,
    now: now,
  );
}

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
