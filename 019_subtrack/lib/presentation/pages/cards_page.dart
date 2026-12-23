import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/card_form.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';

/// Cards with everything charged to them.
class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    void create() => context.sheet<void>((_) => const CardForm());
    return Scaffold(
      appBar: AppBar(title: const Text('Cards')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_card',
        onPressed: create,
        icon: const Icon(Icons.add_card_rounded),
        label: const Text('Add card'),
      ),
      body: CollectionView<PaymentCard>(
        empty: EmptyState(
          icon: Icons.credit_card_rounded,
          title: 'No cards yet',
          message:
              'Know what stops working when a card expires. Only the last four digits are kept.',
          actionLabel: 'Add card',
          onAction: create,
        ),
        builder: (context, cards) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [for (final card in cards) _CardSection(card: card)],
        ),
      ),
    );
  }
}

class _CardSection extends StatelessWidget {
  const _CardSection({required this.card});

  final PaymentCard card;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final items = context
        .watchAll<Subscription>()
        .where((s) => s.cardId == card.id && s.isActive)
        .toList();
    final failing = items
        .where((s) => !card.worksOn(s.nextCharge(now) ?? now))
        .length;
    final monthly = sumMoney(items.map((s) => s.monthlyCost));
    const white = Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SizedBox(
            height: 150,
            child: Material(
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    context.sheet<void>((_) => CardForm(existing: card)),
                child: ArtTile(
                  color: Color(card.color),
                  seed: card.lastDigits.hashCode,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.label,
                                style: context.text.titleMedium?.copyWith(
                                  color: white,
                                ),
                              ),
                            ),
                            const Icon(Icons.edit_outlined, color: white),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          '••••  ${card.lastDigits}',
                          style: context.text.titleLarge?.copyWith(
                            color: white,
                          ),
                        ),
                        Text(
                          'Valid until ${Fmt.pattern('MM/yy', card.expires)}, ${context.money(monthly)} a month',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: white),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (failing > 0)
            Notice(
              failing == 1
                  ? 'The next charge comes after this card expires'
                  : '$failing charges come after this card expires',
              icon: Icons.credit_card_off_rounded,
              color: context.colors.error,
            ),
          if (items.isNotEmpty)
            ListCard(
              indent: 72,
              children: [
                for (final s in items) SubscriptionTile(subscription: s),
              ],
            )
          else
            const Text('Nothing is charged to this card.'),
        ],
      ),
    );
  }
}
