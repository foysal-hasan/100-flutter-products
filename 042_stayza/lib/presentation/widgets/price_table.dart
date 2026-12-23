import 'package:stayza/core/core.dart';

import '../../domain/pricing.dart';
import '../stay_context.dart';

class PriceTable extends StatelessWidget {
  const PriceTable({super.key, required this.quote, this.promoCode});

  final StayQuote quote;
  final String? promoCode;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        PriceRow(
          '${whole(quote.listing.nightly)} x ${plural(quote.nights, 'night')}',
          quote.base,
        ),
        if (quote.discount > 0)
          PriceRow(
            quote.isPromoApplied
                ? 'Promo ${promoCode ?? ''}'
                : 'Weekly discount',
            -quote.discount,
            isDiscount: true,
          ),
        PriceRow('Cleaning fee', quote.listing.cleaningFee),
        PriceRow('Service fee', quote.serviceFee),
        const Divider(height: 22),
        PriceRow('Total', quote.total, isStrong: true),
      ],
    ),
  );
}

class PriceRow extends StatelessWidget {
  const PriceRow(
    this.label,
    this.amount, {
    super.key,
    this.isStrong = false,
    this.isDiscount = false,
  });

  final String label;
  final double amount;
  final bool isStrong;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    final style = (isStrong ? context.text.titleMedium : context.text.bodyLarge)
        ?.copyWith(color: isDiscount ? const Color(0xFF16A34A) : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(exact(amount), style: style),
        ],
      ),
    );
  }
}
