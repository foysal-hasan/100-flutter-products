import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/group_stats.dart';
import '../../domain/people.dart';
import '../../domain/tab_book.dart';
import 'common.dart';

/// Totals, categories and who carried how much in one group.
class StatsSection extends StatelessWidget {
  const StatsSection({
    super.key,
    required this.expenses,
    required this.group,
    required this.book,
  });

  final List<Expense> expenses;
  final Group group;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final stats = GroupStats(expenses);
    if (expenses.isEmpty) {
      return const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to count yet',
      );
    }
    final format = group.currency.format;
    final people = stats.byPerson.entries.toList()
      ..sort((a, b) => b.value.paid.compareTo(a.value.paid));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Gap.md),
        Row(
          spacing: Gap.sm,
          children: [
            Expanded(
              child: StatTile(
                label: 'Total spent',
                value: format(stats.total),
                icon: Icons.payments_outlined,
              ),
            ),
            Expanded(
              child: group.kind == GroupKind.trip
                  ? StatTile(
                      label: 'Per day, ${stats.days} days',
                      value: format(stats.perDay),
                      icon: Icons.today_outlined,
                    )
                  : StatTile(
                      label: 'Largest, ${stats.largest!.title}',
                      value: format(stats.largest!.total),
                      icon: Icons.north_rounded,
                    ),
            ),
          ],
        ),
        const SectionHeader('Categories'),
        CategoryBreakdown(categories: stats.byCategory, format: format),
        const SectionHeader('Paid and used'),
        for (final MapEntry(:key, :value) in people)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                PersonAvatar(key, book: book, size: 36),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.nameOf(key), style: context.text.titleSmall),
                      Muted('used ${format(value.share)}'),
                    ],
                  ),
                ),
                Text(
                  'paid ${format(value.paid)}',
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Donut and legend of spending per category.
class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({
    super.key,
    required this.categories,
    required this.format,
  });

  final List<MapEntry<ExpenseCategory, int>> categories;
  final String Function(int cents) format;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      DonutChart(
        size: 124,
        thickness: 18,
        points: [
          for (final c in categories)
            ChartPoint(c.key.label, c.value.toDouble(), color: c.key.color),
        ],
      ),
      const SizedBox(width: Gap.xl),
      Expanded(
        child: Column(
          children: [
            for (final c in categories)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    CircleAvatar(radius: 5, backgroundColor: c.key.color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.key.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium,
                      ),
                    ),
                    Text(format(c.value), style: context.text.labelLarge),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
