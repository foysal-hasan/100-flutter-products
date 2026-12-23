import 'package:ridewave/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../cubits/settings_cubit.dart';
import 'contacts_page.dart';
import 'driver_page.dart';
import 'expenses_page.dart';
import 'inbox_page.dart';
import 'insights_page.dart';
import 'places_page.dart';
import 'ride_settings_page.dart';
import 'support_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final settings = context.watch<SettingsCubit>().state;
    final insights = RideInsights(
      context.watch<CollectionCubit<Ride>>().items,
      DateTime.now(),
    );
    final open = context
        .watch<CollectionCubit<Ticket>>()
        .items
        .where((t) => !t.resolved)
        .length;
    final unread = unreadCount(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const RideSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Row(
            children: [
              Avatar(user?.name ?? 'Guest', size: 60),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.headlineSmall,
                    ),
                    Text(
                      user?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          _BudgetCard(insights: insights, budget: settings.budgetCents),
          for (final (title, rows) in [
            (
              'Rides',
              [
                _Link(
                  Icons.bookmark_border_rounded,
                  'Saved places',
                  () => const PlacesPage(),
                ),
                _Link(
                  Icons.favorite_border_rounded,
                  'Drivers',
                  () => const DriversPage(),
                ),
                _Link(
                  Icons.work_outline_rounded,
                  'Business expenses',
                  () => const ExpensesPage(),
                ),
              ],
            ),
            (
              'Help and safety',
              [
                _Link(
                  Icons.notifications_none_rounded,
                  'Inbox',
                  () => const InboxPage(),
                  count: unread,
                ),
                _Link(
                  Icons.support_agent_rounded,
                  'Support requests',
                  () => const SupportPage(),
                  count: open,
                ),
                _Link(
                  Icons.verified_user_outlined,
                  'Trusted contacts',
                  () => const ContactsPage(),
                ),
              ],
            ),
          ]) ...[
            SectionHeader(title),
            Card(
              child: Column(
                children: [
                  for (final (i, row) in rows.indexed) ...[
                    if (i > 0) const Divider(indent: 56),
                    ListTile(
                      leading: Icon(row.icon),
                      title: Text(row.label),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          if (row.count > 0) Badge.count(count: row.count),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                      onTap: () => context.push<void>(row.page()),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Link {
  const _Link(this.icon, this.label, this.page, {this.count = 0});

  final IconData icon;
  final String label;
  final Widget Function() page;
  final int count;
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.insights, required this.budget});

  final RideInsights insights;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final ratio = budget == 0 ? 0.0 : insights.spent / budget;
    return AppCard(
      onTap: () => context.push<void>(const InsightsPage()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Spent in ${Fmt.pattern('MMMM', insights.now)}',
                  style: context.text.titleSmall,
                ),
              ),
              Text('Insights', style: context.text.labelLarge),
              const Icon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(cents(insights.spent), style: context.text.displaySmall),
          if (budget > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: ratio.clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: ratio >= 1
                  ? context.colors.error
                  : context.colors.tertiary,
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: 8),
            Text(
              ratio >= 1
                  ? '${cents(insights.spent - budget)} over your '
                        '${cents(budget)} budget'
                  : '${cents(budget - insights.spent)} left of your '
                        '${cents(budget)} budget',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
