import 'package:forkful/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/address.dart';
import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/review.dart';
import '../../domain/voucher.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/addresses_page.dart';
import '../pages/inbox_page.dart';

/// Computes the inbox from the live collections.
List<Activity> watchActivity(BuildContext context) => buildActivity(
  orders: context.watch<CollectionCubit<FoodOrder>>().items,
  vouchers: context.watch<CollectionCubit<Voucher>>().items,
  reviews: context.watch<CollectionCubit<Review>>().items,
  now: Clock.now(),
);

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final addresses = context.watch<CollectionCubit<Address>>().items;
    final current =
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.firstOrNull;
    final read = context.watch<PreferencesCubit>().state.readActivity;
    final unread = watchActivity(
      context,
    ).where((a) => a.isUnread(read, Clock.now())).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => context.push<void>(const AddressesPage()),
              borderRadius: BorderRadius.circular(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current == null
                        ? 'Deliver to'
                        : 'Deliver to ${current.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          current?.oneLine ?? 'Add an address',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge?.copyWith(
                            fontSize: 19,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Inbox',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
