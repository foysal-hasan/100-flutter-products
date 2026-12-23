import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../../domain/hydration_book.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/beverage_style.dart';
import '../widgets/drink_tile.dart';
import 'beverage_form_page.dart';

/// Facts and personal history of one drink.
class BeveragePage extends StatelessWidget {
  const BeveragePage({super.key, required this.beverageId});

  final String beverageId;

  void _archive(BuildContext context, Beverage beverage) {
    final library = context.read<CollectionCubit<Beverage>>();
    final cup = context
        .read<CollectionCubit<Cup>>()
        .items
        .where((c) => c.beverageId == beverage.id)
        .firstOrNull;
    if (!beverage.archived && cup != null) {
      context.toast('${cup.name} still uses it. Change that cup first.');
      return;
    }
    library.update(beverage.archive(value: !beverage.archived));
    context.undoToast(
      beverage.archived ? 'Drink restored' : 'Drink archived',
      () => library.update(beverage),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final beverage = book.beverage(beverageId);
    final unit = context.unit;
    final now = DateTime.now();
    final drinks = book.drinks.where((d) => d.beverageId == beverageId).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final month = drinks
        .where((d) => !d.at.isBefore(daysBefore(now, 30)))
        .toList();
    final weekly = [
      for (var i = 5; i >= 0; i--)
        drinks
            .where(
              (d) =>
                  d.at.isAfter(daysBefore(now, 7 * i + 6)) &&
                  d.at.isBefore(daysBefore(now, 7 * i - 1)),
            )
            .fold<int>(0, (s, d) => s + d.millilitres),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(beverage.name),
        actions: [
          if (beverage.custom)
            IconButton(
              tooltip: 'Edit drink',
              onPressed: () =>
                  context.push<void>(BeverageFormPage(beverage: beverage)),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: beverage.archived ? 'Restore drink' : 'Archive drink',
            onPressed: () => _archive(context, beverage),
            icon: Icon(
              beverage.archived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(child: BeverageBadge(beverage, size: 104)),
          const SizedBox(height: Gap.lg),
          Text(
            '${Fmt.percent(beverage.factor)} hydrating',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            [
              if (beverage.caffeine > 0)
                '${Fmt.number(beverage.caffeine)} mg caffeine',
              if (beverage.sugar > 0)
                '${beverage.sugar.toStringAsFixed(1)} g sugar',
              if (beverage.caffeine == 0 && beverage.sugar == 0)
                'No caffeine or sugar'
              else
                'per 100 ml',
            ].join(' · '),
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Times in 30 days',
                  value: '${month.length}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Volume in 30 days',
                  value: unit.large(month.fold(0, (s, d) => s + d.millilitres)),
                ),
              ),
            ],
          ),
          if (drinks.isNotEmpty) ...[
            const SectionHeader('Last six weeks'),
            AppCard(
              child: BarChart(
                height: 130,
                highlight: 5,
                color: beverageTone(context, beverage),
                format: unit.axis,
                points: [
                  for (final (i, ml) in weekly.indexed)
                    ChartPoint(i == 5 ? 'Now' : '-${5 - i}w', ml.toDouble()),
                ],
              ),
            ),
            const SectionHeader('Recently'),
            for (final drink in drinks.take(6)) ...[
              Text(
                Fmt.weekday(drink.at),
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              DrinkTile(drink),
            ],
          ],
        ],
      ),
    );
  }
}
