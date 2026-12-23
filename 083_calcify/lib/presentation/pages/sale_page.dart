import 'package:calcify/core/core.dart';

import '../../domain/finance.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';

class SalePage extends StatefulWidget {
  const SalePage({super.key});

  @override
  State<SalePage> createState() => _SalePageState();
}

class _SalePageState extends State<SalePage> with NumberInputs {
  @override
  void initState() {
    super.initState();
    controllerOf('price', '129');
    controllerOf('discount', '25');
    controllerOf('tax', '0');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final price = centsOf('price');
    final discount = numberOf('discount') ?? 0;
    final tax = numberOf('tax') ?? 0;
    final isValid =
        price != null &&
        price > 0 &&
        discount >= 0 &&
        discount <= 100 &&
        tax >= 0 &&
        tax <= 100;
    final sale = isValid
        ? salePrice(
            priceCents: price,
            discountPercent: discount,
            taxPercent: tax,
          )
        : null;
    return ToolScaffold(
      title: 'Sale price',
      children: [
        numberField('price', 'Price', prefix: '${settings.currency} '),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(child: numberField('discount', 'Discount', suffix: '%')),
            Expanded(child: numberField('tax', 'Tax on top', suffix: '%')),
          ],
        ),
        const SizedBox(height: 12),
        ChoiceChips<int>(
          values: const [10, 20, 25, 30, 50, 70],
          selected: discount.round(),
          labelOf: (v) => '$v% off',
          onSelected: (v) =>
              setState(() => controllerOf('discount', '').text = '$v'),
        ),
        const SizedBox(height: 20),
        if (sale == null)
          const InputHint('Enter a price and percentages from 0 to 100.')
        else ...[
          AnswerCard(
            label: 'You pay',
            value: settings.money(sale.total),
            detail: 'You save ${settings.money(sale.saved)}',
          ),
          const SizedBox(height: 12),
          ResultCard([
            ResultRow('Before', settings.money(price!)),
            ResultRow('After discount', settings.money(price - sale.saved)),
            ResultRow('Tax', settings.money(sale.tax)),
          ]),
        ],
      ],
    );
  }
}
