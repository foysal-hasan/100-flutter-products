import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/wallet.dart';
import 'bits.dart';

/// Lets the rider pick a payment method; returns its id.
class PaymentSheet extends StatelessWidget {
  const PaymentSheet({super.key, this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context) {
    final methods = context.watch<CollectionCubit<PaymentMethod>>().items;
    final balance = walletBalance(
      context.watch<CollectionCubit<WalletEntry>>().items,
    );
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pay with', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final m in methods)
          RowTile(
            leading: IconBadge(paymentIcon(m.kind)),
            title: m.label,
            subtitle: switch (m.kind) {
              PaymentKind.wavecash => '${cents(balance)} available',
              PaymentKind.cash => 'Pay the driver directly',
              PaymentKind.card when m.isExpired(now) => 'Expired',
              PaymentKind.card =>
                'Expires ${'${m.expiryMonth}'.padLeft(2, '0')}/'
                    '${m.expiryYear % 100}',
            },
            trailing: Icon(
              m.id == selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
            ),
            onTap: m.isExpired(now) ? null : () => context.pop(m.id),
          ),
      ],
    );
  }
}
