import 'package:currencygo/core/core.dart';

import '../../domain/trip.dart';
import '../pages/spend_form_page.dart';
import '../travel_context.dart';
import 'bits.dart';

class SpendRow extends StatelessWidget {
  const SpendRow({super.key, required this.spend, required this.trip});

  final Spend spend;
  final Trip trip;

  @override
  Widget build(BuildContext context) => RowTile(
    leading: IconBadge(spend.category.icon, color: spend.category.color),
    title: spend.title,
    subtitle:
        '${Fmt.dayMonth(spend.date)}, ${context.paidWithLabel(spend.paidWith)}',
    trailing: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          context.watchHome().ofUsd(spend.usd),
          style: context.text.titleMedium,
        ),
        Text(
          context.currency(spend.code)?.format(spend.amount) ?? spend.code,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
    onTap: () => context.push<void>(SpendFormPage(trip: trip, existing: spend)),
  );
}
