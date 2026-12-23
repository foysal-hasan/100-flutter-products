import 'package:satoshi_view/core/core.dart';

import '../../domain/transaction.dart';

/// Price and fee inputs that apply to the transaction [type].
class PriceAndFeeFields extends StatelessWidget {
  const PriceAndFeeFields({
    super.key,
    required this.type,
    required this.coinId,
    required this.price,
    required this.fee,
  });

  final TxType type;
  final String coinId;
  final TextEditingController price;

  /// Trading fee in USD, or the network fee in coins for transfers.
  final TextEditingController fee;

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);
    final isTransfer = type == TxType.transfer;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        if (!isTransfer)
          Expanded(
            child: TextFormField(
              key: const ValueKey('price'),
              controller: price,
              keyboardType: decimal,
              validator: Validators.number(min: 0, max: 1e9),
              decoration: const InputDecoration(
                labelText: 'Price per coin',
                prefixText: r'$ ',
              ),
            ),
          ),
        if (type != TxType.reward)
          Expanded(
            child: TextFormField(
              controller: fee,
              keyboardType: decimal,
              validator: (v) => (v ?? '').trim().isEmpty
                  ? null
                  : Validators.number(min: 0, max: 1e6)(v),
              decoration: InputDecoration(
                labelText: isTransfer ? 'Network fee' : 'Fee',
                prefixText: isTransfer ? null : r'$ ',
                suffixText: isTransfer ? coinId : null,
              ),
            ),
          ),
      ],
    );
  }
}
