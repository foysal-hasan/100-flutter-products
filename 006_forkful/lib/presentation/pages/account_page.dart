import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../../domain/voucher.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/product_settings.dart';
import 'addresses_page.dart';
import 'cards_page.dart';
import 'inbox_page.dart';
import 'insights_page.dart';
import 'my_reviews_page.dart';
import 'offers_page.dart';
import 'rewards_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final orders = context.watch<CollectionCubit<FoodOrder>>().items;
    final vouchers = context.watch<CollectionCubit<Voucher>>().items;
    final rewards = Rewards.from(orders, vouchers, now);
    final spend = SpendInsights.from(orders, now, monthCount: 2);
    final offers = vouchers.where((v) => v.isActive(now)).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ForkfulSettings()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(user?.name ?? 'Guest', size: 64),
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
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: _Stat(
                  icon: Icons.stars_rounded,
                  value: '${rewards.balance}',
                  label: 'Points',
                  onTap: () => context.push<void>(const RewardsPage()),
                ),
              ),
              Expanded(
                child: _Stat(
                  icon: Icons.local_offer_rounded,
                  value: '$offers',
                  label: 'Offers',
                  onTap: () => context.push<void>(const OffersPage()),
                ),
              ),
              Expanded(
                child: _Stat(
                  icon: Icons.insights_rounded,
                  value: usdWhole(spend.thisMonth),
                  label: 'This month',
                  onTap: () => context.push<void>(const InsightsPage()),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.notifications_none_rounded,
                title: 'Inbox',
                subtitle: 'Order updates and reminders',
                onTap: () => context.push<void>(const InboxPage()),
              ),
              OptionRow(
                icon: Icons.place_outlined,
                title: 'Addresses',
                subtitle: 'Where riders should go',
                onTap: () => context.push<void>(const AddressesPage()),
              ),
              OptionRow(
                icon: Icons.credit_card_rounded,
                title: 'Payment methods',
                subtitle: 'Cards and default choice',
                onTap: () => context.push<void>(const CardsPage()),
              ),
              OptionRow(
                icon: Icons.rate_review_outlined,
                title: 'My reviews',
                subtitle: 'Edit or remove what you wrote',
                onTap: () => context.push<void>(const MyReviewsPage()),
              ),
              OptionRow(
                icon: Icons.settings_outlined,
                title: 'Settings',
                subtitle: 'Diet, tips, appearance and data',
                onTap: () => context.push<void>(const ForkfulSettings()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary, size: 22),
        const SizedBox(height: Gap.sm),
        FittedBox(child: Text(value, style: context.text.titleLarge)),
        Text(
          label,
          maxLines: 1,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
