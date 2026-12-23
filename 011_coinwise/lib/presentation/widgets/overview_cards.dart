import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/category.dart';
import '../../domain/ledger.dart';
import '../books_context.dart';
import 'category_icon.dart';

class SpendRing extends StatelessWidget {
  const SpendRing({super.key, required this.ledger, required this.books});

  final Ledger ledger;
  final Books books;

  @override
  Widget build(BuildContext context) => Center(
    child: DonutChart(
      size: 220,
      thickness: 24,
      points: [
        for (final e in ledger.byCategory())
          ChartPoint(
            books.category(e.key).name,
            e.value,
            color: books.category(e.key).tone,
          ),
      ],
      center: SizedBox(
        width: 146,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Spent',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            FittedBox(
              child: Text(
                context.watchPreferences().money(ledger.expense),
                style: context.text.headlineMedium,
              ),
            ),
            Text(
              ledger.income > 0
                  ? '${Fmt.percent(ledger.savingsRate)} of income kept'
                  : 'No income yet',
              textAlign: TextAlign.center,
              style: context.text.labelMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class FlowCard extends StatelessWidget {
  const FlowCard(this.ledger, {super.key});

  final Ledger ledger;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (final (i, (label, value)) in [
            ('Income', ledger.income),
            ('Expenses', ledger.expense),
            ('Net', ledger.net),
          ].indexed) ...[
            if (i > 0) const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  Text(
                    label,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.watchPreferences().money(value, whole: true),
                      style: context.text.titleMedium?.copyWith(
                        color: label == 'Net' && value < 0
                            ? context.colors.error
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class CategoryShareRow extends StatelessWidget {
  const CategoryShareRow({
    super.key,
    required this.category,
    required this.amount,
    required this.share,
    required this.onTap,
  });

  final Category category;
  final double amount;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CategoryIcon(category, size: 38),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(
                      Fmt.percent(share),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: Gap.sm),
                    Text(
                      context.watchPreferences().money(amount),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: share,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  color: category.tone,
                  backgroundColor: category.tone.withValues(alpha: 0.14),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
