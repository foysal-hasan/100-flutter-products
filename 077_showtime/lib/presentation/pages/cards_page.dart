import 'package:flutter/services.dart';
import 'package:showtime/core/core.dart';

import '../../domain/payment_card.dart';
import '../widgets/office_view.dart';

/// Saved cards. With [isPicking], tapping a valid card returns its id.
class CardsPage extends StatelessWidget {
  const CardsPage({super.key, this.isPicking = false});

  final bool isPicking;

  void _makeDefault(BuildContext context, PaymentCard card) {
    final cards = context.read<CollectionCubit<PaymentCard>>();
    for (final other in cards.items) {
      if (other.isDefault != (other.id == card.id)) {
        cards.update(other.copyWith(isDefault: other.id == card.id));
      }
    }
  }

  void _remove(BuildContext context, PaymentCard card) {
    final cards = context.read<CollectionCubit<PaymentCard>>()..remove(card.id);
    context.undoable('Card removed', () => cards.add(card));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(isPicking ? 'Pay with' : 'Payment cards')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.sheet<void>((_) => const _CardForm()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add card'),
    ),
    body: CollectionView<PaymentCard>(
      empty: const EmptyState(
        icon: Icons.credit_card_off_rounded,
        title: 'No cards saved',
        message: 'Add one to check out in a tap.',
      ),
      builder: (context, cards) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) {
          final card = cards[i];
          final isExpired = card.isExpired(DateTime.now());
          return Opacity(
            opacity: isExpired ? 0.6 : 1,
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
              onTap: isPicking && !isExpired
                  ? () => context.pop(card.id)
                  : null,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.nickname, style: context.text.titleMedium),
                        const SizedBox(height: 14),
                        Text(
                          '••••  ••••  ••••  ${card.lastFour}',
                          style: context.text.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${isExpired ? 'Expired' : 'Expires'} '
                          '${'${card.expiryMonth}'.padLeft(2, '0')}/'
                          '${card.expiryYear % 100}'
                          '${card.isDefault ? ', default' : ''}',
                          style: context.text.bodySmall?.copyWith(
                            color: isExpired
                                ? context.colors.error
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<VoidCallback>(
                    tooltip: 'Card options',
                    onSelected: (action) => action(),
                    itemBuilder: (_) => [
                      if (!card.isDefault && !isExpired)
                        PopupMenuItem(
                          value: () => _makeDefault(context, card),
                          child: const Text('Make default'),
                        ),
                      PopupMenuItem(
                        value: () => _remove(context, card),
                        child: const Text('Remove'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _CardForm extends StatefulWidget {
  const _CardForm();

  @override
  State<_CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<_CardForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cards = context.read<CollectionCubit<PaymentCard>>();
    final digits = _number.text.replaceAll(' ', '');
    final expiry = CardRules.parseExpiry(_expiry.text)!;
    cards.add(
      PaymentCard(
        id: newId(),
        nickname: _name.text.trim(),
        lastFour: digits.substring(digits.length - 4),
        expiryMonth: expiry.month,
        expiryYear: expiry.year,
        isDefault: cards.items.every((c) => !c.isDefault),
      ),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Add a card', style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Card nickname'),
        ),
        TextFormField(
          controller: _number,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9 ]')),
            LengthLimitingTextInputFormatter(23),
          ],
          validator: CardRules.number,
          decoration: const InputDecoration(
            labelText: 'Card number',
            helperText: 'Demo only. Just the last four digits are kept.',
          ),
        ),
        TextFormField(
          controller: _expiry,
          keyboardType: TextInputType.datetime,
          validator: (v) => CardRules.expiry(v, DateTime.now()),
          decoration: const InputDecoration(labelText: 'Expiry, MM/YY'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save card')),
      ],
    ),
  );
}
