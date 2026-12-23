import 'dart:math';

import 'package:vaultbank/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/bank_card.dart';
import '../bank_context.dart';
import '../widgets/card_face.dart';

/// Sixteen digits starting with 99, a range no card network issues.
String newCardNumber() {
  final random = Random();
  return '99${List.generate(14, (_) => random.nextInt(10)).join()}';
}

/// Number, limits, payment channels and loss reporting of one card.
class CardPage extends StatefulWidget {
  const CardPage({super.key, required this.cardId});

  final String cardId;

  @override
  State<CardPage> createState() => _CardPageState();
}

class _CardPageState extends State<CardPage> {
  bool _showNumber = false;
  double? _limit;

  Future<void> _update(BankCard card) =>
      context.read<CollectionCubit<BankCard>>().update(card);

  Future<void> _reportLost(BankCard card) async {
    final cubit = context.read<CollectionCubit<BankCard>>();
    final confirmed = await context.confirm(
      title: 'Report as lost or stolen?',
      message:
          'This card stops working for good. A replacement with a new number '
          'and the same settings is ready right away.',
      action: 'Cancel card',
    );
    if (!confirmed) return;
    final replacement = card.replacement(
      id: newId(),
      number: newCardNumber(),
      now: DateTime.now(),
    );
    if (!await cubit.update(card.copyWith(isCancelled: true))) return;
    if (!await cubit.add(replacement) || !mounted) return;
    context
      ..toast('Card cancelled. Your new one ends in ${replacement.last4}.')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final card = bank.card(widget.cardId);
    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.credit_card_off_outlined,
          title: 'Card not found',
        ),
      );
    }
    final isUsable = !card.isCancelled;
    final limit = _limit ?? card.monthlyLimit;
    return Scaffold(
      appBar: AppBar(title: Text(card.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          CardFace(card, showNumber: _showNumber),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _showNumber = !_showNumber),
                  icon: Icon(
                    _showNumber
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                  ),
                  label: Text(_showNumber ? 'Hide number' : 'Show number'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isUsable
                      ? () async {
                          await Clipboard.setData(
                            ClipboardData(text: card.number),
                          );
                          if (context.mounted) {
                            context.toast('Card number copied');
                          }
                        }
                      : null,
                  icon: const Icon(Icons.copy_rounded, size: 19),
                  label: const Text('Copy'),
                ),
              ),
            ],
          ),
          const SectionHeader('Monthly limit'),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.money(limit, decimals: 0),
                        style: context.text.headlineSmall,
                      ),
                    ),
                    Text(
                      '${Fmt.money(card.spentIn(bank.transactions, DateTime.now()))} '
                      'used',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: limit.clamp(0, 5000),
                  max: 5000,
                  divisions: 50,
                  label: Fmt.money(limit, decimals: 0),
                  onChanged: isUsable
                      ? (value) => setState(() => _limit = value)
                      : null,
                  onChangeEnd: (value) =>
                      _update(card.copyWith(monthlyLimit: value)),
                ),
              ],
            ),
          ),
          const SectionHeader('Where it works'),
          Card(
            child: Column(
              children: [
                for (final (i, (icon, label, value, next)) in [
                  (
                    Icons.language_rounded,
                    'Online payments',
                    card.allowsOnline,
                    card.copyWith(allowsOnline: !card.allowsOnline),
                  ),
                  (
                    Icons.contactless_outlined,
                    'Contactless',
                    card.allowsContactless,
                    card.copyWith(allowsContactless: !card.allowsContactless),
                  ),
                  (
                    Icons.local_atm_rounded,
                    'Cash machines',
                    card.allowsCash,
                    card.copyWith(allowsCash: !card.allowsCash),
                  ),
                ].indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  SwitchListTile(
                    secondary: Icon(icon),
                    title: Text(label),
                    value: value,
                    // A virtual card has no plastic to tap or insert.
                    onChanged: isUsable && !(card.isVirtual && i > 0)
                        ? (_) => _update(next)
                        : null,
                  ),
                ],
              ],
            ),
          ),
          if (isUsable) ...[
            const SizedBox(height: Gap.xl),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colors.error,
              ),
              onPressed: () => _reportLost(card),
              icon: const Icon(Icons.report_outlined),
              label: const Text('Report lost or stolen'),
            ),
          ],
        ],
      ),
    );
  }
}
