import 'package:vaultbank/core/core.dart';

import '../../domain/bank_card.dart';
import '../bank_context.dart';
import '../widgets/card_controls.dart';
import '../widgets/card_face.dart';
import '../widgets/transaction_tile.dart';
import 'card_form_page.dart';

class CardsPage extends StatefulWidget {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends State<CardsPage> {
  final _controller = PageController(viewportFraction: 0.88);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cards'),
      actions: [
        IconButton(
          tooltip: 'New card',
          onPressed: () => context.push<void>(const CardFormPage()),
          icon: const Icon(Icons.add_card_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<BankCard>(
      empty: EmptyState(
        icon: Icons.credit_card_off_outlined,
        title: 'No cards',
        message: 'A virtual card is ready in seconds.',
        actionLabel: 'Get a card',
        onAction: () => context.push<void>(const CardFormPage()),
      ),
      builder: (context, all) {
        final bank = context.watchBank();
        // Working cards first, cancelled ones at the end.
        final cards = [
          ...all.where((c) => !c.isCancelled),
          ...all.where((c) => c.isCancelled),
        ];
        final card = cards[_index.clamp(0, cards.length - 1)];
        final purchases = bank.transactions
            .where((t) => t.cardId == card.id)
            .take(6);
        final width = MediaQuery.sizeOf(context).width.clamp(0, 840) * 0.88;
        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          children: [
            SizedBox(
              height: (width - 12) / 1.62,
              child: PageView(
                controller: _controller,
                onPageChanged: (value) => setState(() => _index = value),
                children: [
                  for (final c in cards)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: CardFace(c),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                for (final c in cards)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: c.id == card.id ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.id == card.id
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardControls(
                    card: card,
                    spent: card.spentIn(bank.transactions, DateTime.now()),
                    accountName:
                        bank.account(card.accountId)?.name ?? 'Closed account',
                  ),
                  const SectionHeader('Purchases'),
                  if (purchases.isEmpty)
                    Text(
                      'This card has not been used yet.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  for (final t in purchases) TransactionTile(t),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
