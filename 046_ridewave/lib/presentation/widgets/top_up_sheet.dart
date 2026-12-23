import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/wallet.dart';
import 'bits.dart';

/// Adds money to WaveCash from a saved card.
class TopUpSheet extends StatefulWidget {
  const TopUpSheet({super.key, this.needed = 0});

  /// Preselects the smallest amount covering this shortfall.
  final int needed;

  @override
  State<TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<TopUpSheet> {
  static const _amounts = [1000, 2000, 5000, 10000];

  late int _amount = _amounts.firstWhere(
    (a) => a >= widget.needed,
    orElse: () => _amounts.last,
  );

  Future<void> _submit(PaymentMethod card) async {
    final saved = await context.read<CollectionCubit<WalletEntry>>().add(
      WalletEntry(
        id: newId(),
        title: 'Top-up from ${card.brand}',
        cents: _amount,
        date: DateTime.now(),
      ),
    );
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('${cents(_amount)} added to WaveCash');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final card = context
        .watch<CollectionCubit<PaymentMethod>>()
        .items
        .where((m) => m.kind == PaymentKind.card && !m.isExpired(now))
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Top up WaveCash', style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        Text(
          cents(_amount),
          textAlign: TextAlign.center,
          style: context.text.displayMedium,
        ),
        const SizedBox(height: Gap.lg),
        Center(
          child: ChoiceChips<int>(
            values: _amounts,
            selected: _amount,
            labelOf: (v) => Fmt.money(v / 100, decimals: 0),
            onSelected: (v) => setState(() => _amount = v),
          ),
        ),
        const SizedBox(height: Gap.lg),
        RowTile(
          leading: const IconBadge(Icons.credit_card_rounded),
          title: card?.label ?? 'No valid card',
          subtitle: card == null
              ? 'Add a card in Wallet first'
              : 'Charged immediately',
        ),
        const SizedBox(height: Gap.md),
        FilledButton(
          onPressed: card == null ? null : () => _submit(card),
          child: const Text('Add money'),
        ),
      ],
    );
  }
}
