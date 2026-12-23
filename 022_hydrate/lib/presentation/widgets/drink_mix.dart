import 'package:hydrate/core/core.dart';

import '../../domain/hydration_book.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/beverage_page.dart';
import 'beverage_style.dart';

/// Share of each drink over the last [days] days.
class DrinkMix extends StatelessWidget {
  const DrinkMix({super.key, required this.book, required this.days});

  final HydrationBook book;
  final int days;

  @override
  Widget build(BuildContext context) {
    final volumes = <String, int>{};
    for (final drink in book.since(daysBefore(DateTime.now(), days))) {
      volumes[drink.beverageId] =
          (volumes[drink.beverageId] ?? 0) + drink.millilitres;
    }
    final sorted = volumes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sorted.fold<int>(0, (s, e) => s + e.value);
    if (total == 0) return const Text('No drinks in this period.');
    return AppCard(
      child: Row(
        children: [
          DonutChart(
            size: 116,
            thickness: 18,
            points: [
              for (final e in sorted)
                ChartPoint(
                  book.beverage(e.key).name,
                  e.value.toDouble(),
                  color: beverageTone(context, book.beverage(e.key)),
                ),
            ],
            center: Text(
              context.unit.large(total),
              style: context.text.titleSmall,
            ),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              children: [
                for (final e in sorted.take(5))
                  InkWell(
                    onTap: () =>
                        context.push<void>(BeveragePage(beverageId: e.key)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: beverageTone(
                                context,
                                book.beverage(e.key),
                              ),
                            ),
                          ),
                          const SizedBox(width: Gap.sm),
                          Expanded(
                            child: Text(
                              book.beverage(e.key).name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            Fmt.percent(e.value / total),
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
