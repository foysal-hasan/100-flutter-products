import 'package:tablevine/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/table_alert.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/inbox_page.dart';

/// Computes the inbox from the live collections.
List<Activity> watchActivity(BuildContext context) => buildActivity(
  bookings: context.watch<CollectionCubit<Booking>>().items,
  alerts: context.watch<CollectionCubit<TableAlert>>().items,
  venues: context.watch<CollectionCubit<Venue>>().items,
  visits: context.watch<CollectionCubit<Visit>>().items,
  reminderLead: Duration(
    hours: context.select((PreferencesCubit c) => c.state.reminderHours),
  ),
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
