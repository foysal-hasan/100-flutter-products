import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';

/// Coloured tile with the currency symbol; the hue follows the code.
class CurrencyBadge extends StatelessWidget {
  const CurrencyBadge(this.currency, {super.key, this.size = 44});

  final Currency currency;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hue = currency.id.codeUnits
        .fold<int>(0, (sum, c) => (sum * 37 + c) % 360)
        .toDouble();
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HSLColor.fromAHSL(1, hue, 0.5, dark ? 0.24 : 0.92).toColor(),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          currency.symbol,
          style: context.text.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: HSLColor.fromAHSL(1, hue, 0.6, dark ? 0.8 : 0.28).toColor(),
          ),
        ),
      ),
    );
  }
}
