import 'package:parcelo/core/core.dart';

import '../../domain/quote.dart';
import '../cubits/prefs_cubit.dart';
import 'common.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({
    super.key,
    required this.quote,
    required this.isSelected,
    required this.onTap,
  });

  final Quote quote;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Ink(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? context.colors.primary
              : context.colors.outlineVariant,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          CarrierMark(quote.service.carrier),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(quote.service.label, style: context.text.titleMedium),
                Text(
                  '${quote.service.carrier.label}, '
                  '${Fmt.weekday(quote.arrives)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            context.prefs.money(quote.cents),
            style: context.text.titleLarge,
          ),
        ],
      ),
    ),
  );
}
