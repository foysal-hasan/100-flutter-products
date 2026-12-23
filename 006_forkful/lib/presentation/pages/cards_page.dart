import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/payment_card.dart';
import '../actions.dart';
import '../widgets/card_art.dart';
import 'card_form_page.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Payment methods')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const CardFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New card'),
    ),
    body: CollectionView<PaymentCard>(
      empty: const EmptyState(
        icon: Icons.credit_card_off_rounded,
        title: 'No cards saved',
        message: 'You can always pay cash on delivery.',
      ),
      builder: (context, cards) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.xl),
        itemBuilder: (context, i) {
          final card = cards[i];
          final expired = card.isExpiredAt(Clock.now());
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardArt(
                network: card.network,
                number: '••••  ••••  ••••  ${card.last4}',
                holder: card.holder,
                expiry: card.expiry,
                dimmed: expired,
              ),
              const SizedBox(height: Gap.xs),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: expired
                          ? Pill('Expired', color: context.colors.error)
                          : card.isDefault
                          ? const Pill(
                              'Default',
                              icon: Icons.check_circle_rounded,
                            )
                          : TextButton(
                              onPressed: () => context.makeDefaultCard(card),
                              child: const Text('Make default'),
                            ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${card.label}',
                    onPressed: () =>
                        context.removeWithUndo<PaymentCard>(card, card.label),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}
