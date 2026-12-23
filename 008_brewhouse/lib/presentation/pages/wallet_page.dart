import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/loyalty.dart';
import '../../domain/pickup_order.dart';
import '../../domain/wallet.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/brew_card.dart';
import '../widgets/option_row.dart';
import 'gifts_page.dart';
import 'order_page.dart';
import 'pass_page.dart';
import 'rewards_page.dart';
import 'top_up_page.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  static const _short = 8;

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final pass = context.watchPass();
    final stamps = Loyalty.balance(
      context.watch<CollectionCubit<PickupOrder>>().items,
    );
    final name = context.select((AccountCubit c) => c.state.user?.name);
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: CollectionView<WalletEntry>(
        builder: (context, all) {
          final entries = [...all]..sort((a, b) => b.at.compareTo(a.at));
          final visible = _showAll ? entries : entries.take(_short).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              BrewCard(balance: Wallet.balance(all), holder: name ?? 'Guest'),
              const SizedBox(height: Gap.md),
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push<void>(const TopUpPage()),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Top up'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push<void>(const GiftsPage()),
                      icon: const Icon(Icons.redeem_rounded),
                      label: const Text('Gifts'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              OptionGroupCard(
                children: [
                  OptionRow(
                    icon: Icons.stars_rounded,
                    title: 'Stamps',
                    subtitle: Loyalty.canRedeem(stamps)
                        ? 'A free drink is waiting'
                        : '$stamps of ${Loyalty.stampsPerReward} collected',
                    onTap: () => context.push<void>(const RewardsPage()),
                  ),
                  OptionRow(
                    icon: Icons.loyalty_rounded,
                    title: pass?.plan.title ?? 'Coffee pass',
                    subtitle: pass == null
                        ? 'One drink a day for a month'
                        : '${countLabel(pass.daysLeftAt(Clock.now()), 'day')} '
                              'left',
                    onTap: () => context.push<void>(const PassPage()),
                  ),
                ],
              ),
              const SectionHeader('Activity'),
              if (entries.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No movements yet',
                ),
              for (final e in visible) _EntryRow(e),
              if (!_showAll && entries.length > _short)
                TextButton(
                  onPressed: () => setState(() => _showAll = true),
                  child: Text('Show all ${entries.length}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow(this.entry);

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final isCredit = entry.amount > 0;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: context.colors.primary.withValues(alpha: 0.1),
        child: Icon(
          switch (entry.kind) {
            WalletKind.topUp => Icons.add_card_rounded,
            WalletKind.bonus => Icons.auto_awesome_rounded,
            WalletKind.purchase => Icons.coffee_rounded,
            WalletKind.refund => Icons.undo_rounded,
            WalletKind.giftSent ||
            WalletKind.giftReceived => Icons.redeem_rounded,
            WalletKind.pass => Icons.loyalty_rounded,
          },
          size: 20,
          color: context.colors.primary,
        ),
      ),
      title: Text(entry.kind.label),
      subtitle: Text('${entry.detail}, ${dayLabel(entry.at)}'),
      trailing: Text(
        '${isCredit ? '+' : '-'}${usd(entry.amount.abs())}',
        style: context.text.titleSmall?.copyWith(
          color: isCredit ? const Color(0xFF3C8D5A) : null,
        ),
      ),
      onTap: entry.orderId == null
          ? null
          : () => context.push<void>(OrderPage(id: entry.orderId!)),
    );
  }
}
