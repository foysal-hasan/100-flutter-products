import 'package:parkspot/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/wallet.dart';
import '../cubits/parking_desk.dart';
import '../widgets/common.dart';
import '../widgets/top_up_sheet.dart';
import 'booking_page.dart';
import 'card_form_page.dart';
import 'receipt_page.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  WalletEntryKind? _kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Wallet')),
    body: CollectionView<WalletEntry>(
      builder: (context, all) {
        final entries =
            all.where((e) => _kind == null || e.kind == _kind).toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        final cards = context.watch<CollectionCubit<PaymentCard>>().items;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _BalanceCard(balance: walletBalance(all)),
            SectionHeader(
              'Cards',
              actionLabel: 'Add card',
              onAction: () => context.push<void>(const CardFormPage()),
            ),
            if (cards.isEmpty)
              Text(
                'Add a card to top up and to pay when the wallet is empty.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final (i, card) in cards.indexed) ...[
                      if (i > 0) const Divider(indent: 56),
                      _CardTile(card: card, cards: cards),
                    ],
                  ],
                ),
              ),
            const SectionHeader('Activity'),
            ChoiceChips<WalletEntryKind?>(
              values: const [null, ...WalletEntryKind.values],
              selected: _kind,
              labelOf: (kind) => kind?.label ?? 'All',
              onSelected: (kind) => setState(() => _kind = kind),
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              EmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Nothing here',
                message: _kind == null
                    ? 'Top up to start paying from your wallet.'
                    : 'No entries of this kind yet.',
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final (i, entry) in entries.indexed) ...[
                      if (i > 0) const Divider(indent: 16),
                      _EntryTile(entry: entry),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  Future<void> _topUp(BuildContext context) async {
    if (ParkingDesk.of(context).card == null) {
      context.push<void>(const CardFormPage());
      return;
    }
    await context.sheet<void>((_) => const TopUpSheet());
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFF16295C),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Balance',
                style: context.text.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              FittedBox(
                child: Text(
                  money(balance),
                  style: context.text.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: context.colors.tertiary,
            foregroundColor: context.colors.onTertiary,
          ),
          onPressed: () => _topUp(context),
          child: const Text('Top up'),
        ),
      ],
    ),
  );
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.cards});

  final PaymentCard card;
  final List<PaymentCard> cards;

  void _makeDefault(BuildContext context) {
    final cubit = context.read<CollectionCubit<PaymentCard>>();
    for (final other in cards) {
      if (other.isDefault != (other.id == card.id)) {
        cubit.update(other.asDefault(other.id == card.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpired = card.isExpiredAt(DateTime.now());
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 6),
      leading: const Icon(Icons.credit_card_rounded),
      title: Text(card.label),
      subtitle: Text(
        isExpired
            ? 'Expired ${card.expiry}'
            : 'Expires ${card.expiry}${card.isDefault ? ', default' : ''}',
        style: isExpired ? TextStyle(color: context.colors.error) : null,
      ),
      trailing: PopupMenuButton<VoidCallback>(
        tooltip: 'Card options',
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          if (!card.isDefault && !isExpired)
            PopupMenuItem(
              value: () => _makeDefault(context),
              child: const Text('Make default'),
            ),
          PopupMenuItem(
            value: () => context.removeWithUndo<PaymentCard>(
              card,
              '${card.label} removed',
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final WalletEntry entry;

  @override
  Widget build(BuildContext context) {
    final reference = entry.referenceId;
    final isCredit = entry.amountCents > 0;
    return ListTile(
      title: Text(entry.detail),
      subtitle: Text('${entry.kind.label}, ${Fmt.weekday(entry.at)}'),
      trailing: Text(
        '${isCredit ? '+' : ''}${money(entry.amountCents)}',
        style: context.text.titleSmall?.copyWith(
          color: isCredit ? readable(context, freeColor) : null,
        ),
      ),
      onTap: reference == null
          ? null
          : switch (entry.kind) {
              WalletEntryKind.parking => () => context.push<void>(
                ReceiptPage(sessionId: reference),
              ),
              WalletEntryKind.booking || WalletEntryKind.refund =>
                () => context.push<void>(BookingPage(bookingId: reference)),
              _ => null,
            },
    );
  }
}
