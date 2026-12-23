import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/wallet.dart';
import '../actions/ride_actions.dart';
import '../widgets/bits.dart';
import '../widgets/top_up_sheet.dart';
import 'add_card_page.dart';
import 'promos_page.dart';
import 'receipt_page.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  Future<void> _makeDefault(BuildContext context, PaymentMethod method) async {
    final cubit = context.read<CollectionCubit<PaymentMethod>>();
    for (final m in cubit.items) {
      final wanted = m.id == method.id;
      if (m.isDefault != wanted) await cubit.update(m.withDefault(wanted));
    }
    if (context.mounted) context.toast('${method.label} is now the default');
  }

  Future<void> _remove(BuildContext context, PaymentMethod method) async {
    final cubit = context.read<CollectionCubit<PaymentMethod>>();
    await cubit.remove(method.id);
    if (context.mounted) {
      context.undoToast('Card removed', () => cubit.add(method));
    }
  }

  @override
  Widget build(BuildContext context) {
    final methods = context.watch<CollectionCubit<PaymentMethod>>().items;
    final now = DateTime.now();
    final promos = context
        .watch<CollectionCubit<Promo>>()
        .items
        .where((p) => p.isActive(now))
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: CollectionView<WalletEntry>(
        builder: (context, entries) {
          final sorted = [...entries]..sort((a, b) => b.date.compareTo(a.date));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              _BalanceCard(balance: walletBalance(entries)),
              const SizedBox(height: Gap.md),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                onTap: () => context.push<void>(const PromosPage()),
                child: RowTile(
                  leading: const IconBadge(Icons.sell_rounded),
                  title: 'Promos',
                  subtitle: promos == 0
                      ? 'Add a code to save'
                      : '$promos ready to use',
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              SectionHeader(
                'Payment methods',
                actionLabel: 'Add card',
                onAction: () => context.push<void>(const AddCardPage()),
              ),
              Card(
                child: Column(
                  children: [
                    for (final (i, m) in methods.indexed) ...[
                      if (i > 0) const Divider(indent: 72),
                      _MethodRow(
                        method: m,
                        expired: m.isExpired(now),
                        onDefault: () => _makeDefault(context, m),
                        onRemove: () => _remove(context, m),
                      ),
                    ],
                  ],
                ),
              ),
              const SectionHeader('WaveCash activity'),
              if (sorted.isEmpty) const Text('No activity yet.'),
              for (final e in sorted)
                RowTile(
                  leading: IconBadge(
                    e.cents > 0
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: e.cents > 0 ? const Color(0xFF16A34A) : null,
                  ),
                  title: e.title,
                  subtitle: Fmt.date(e.date),
                  trailing: Text(
                    '${e.cents > 0 ? '+' : '-'}${cents(e.cents.abs())}',
                    style: context.text.titleMedium?.copyWith(
                      color: e.cents > 0 ? const Color(0xFF16A34A) : null,
                    ),
                  ),
                  onTap: e.rideId == null
                      ? null
                      : () =>
                            context.push<void>(ReceiptPage(rideId: e.rideId!)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF111827), Color(0xFF14532D)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 8,
          children: [
            const Icon(Icons.waves_rounded, color: Color(0xFF4ADE80)),
            Text(
              'WaveCash',
              style: context.text.titleMedium?.copyWith(color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                cents(balance),
                maxLines: 1,
                style: context.text.displaySmall?.copyWith(color: Colors.white),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4ADE80),
                foregroundColor: const Color(0xFF111827),
                minimumSize: const Size(64, 44),
              ),
              onPressed: () => context.sheet<void>((_) => const TopUpSheet()),
              child: const Text('Top up'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.method,
    required this.expired,
    required this.onDefault,
    required this.onRemove,
  });

  final PaymentMethod method;
  final bool expired;
  final VoidCallback onDefault;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isCard = method.kind == PaymentKind.card;
    final canDefault = !method.isDefault && !expired;
    final canRemove = isCard && !method.isDefault;
    return RowTile(
      padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
      leading: IconBadge(paymentIcon(method.kind)),
      title: method.label,
      subtitle: expired
          ? 'Expired'
          : method.isDefault
          ? 'Default'
          : isCard
          ? 'Expires ${'${method.expiryMonth}'.padLeft(2, '0')}/'
                '${method.expiryYear % 100}'
          : method.kind == PaymentKind.cash
          ? 'Pay the driver directly'
          : 'Prepaid balance',
      trailing: !canDefault && !canRemove
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A)),
            )
          : PopupMenuButton<VoidCallback>(
              tooltip: 'Manage ${method.label}',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                if (canDefault)
                  PopupMenuItem(
                    value: onDefault,
                    child: const Text('Make default'),
                  ),
                if (canRemove)
                  PopupMenuItem(value: onRemove, child: const Text('Remove')),
              ],
            ),
    );
  }
}
