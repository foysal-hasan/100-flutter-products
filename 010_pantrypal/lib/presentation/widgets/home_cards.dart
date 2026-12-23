import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/idea.dart';
import '../../domain/insights.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/shopping.dart';
import '../formatting.dart';
import '../pages/idea_page.dart';
import 'product_art.dart';

class StockCard extends StatelessWidget {
  const StockCard({super.key, required this.items, required this.soonDays});

  final List<PantryItem> items;
  final int soonDays;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    int count(Freshness f) =>
        items.where((i) => i.freshness(now, soonDays) == f).length;
    final value = items.fold(0, (sum, i) => sum + i.value);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        spacing: 20,
        children: [
          DonutChart(
            size: 122,
            thickness: 15,
            points: [
              for (final f in Freshness.values)
                ChartPoint(
                  f.name,
                  count(f).toDouble(),
                  color: freshnessColor(f),
                ),
            ],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${items.where((i) => i.quantity > 0).length}',
                  style: context.text.headlineMedium?.copyWith(height: 1),
                ),
                Text('in stock', style: context.text.bodySmall),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 7,
              children: [
                for (final (f, label) in const [
                  (Freshness.fresh, 'fresh'),
                  (Freshness.soon, 'use soon'),
                  (Freshness.expired, 'expired'),
                ])
                  Row(
                    spacing: Gap.sm,
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: freshnessColor(f),
                      ),
                      Flexible(
                        child: Text(
                          '${count(f)} $label',
                          style: context.text.titleSmall,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 2),
                Text(
                  'Worth ${context.money(value)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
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

class ToBuyTile extends StatelessWidget {
  const ToBuyTile({super.key, required this.items});

  final List<PantryItem> items;

  @override
  Widget build(BuildContext context) {
    final lines = buildShoppingList(
      items,
      context.watch<CollectionCubit<ShoppingEntry>>().items,
    );
    return _SmallTile(
      icon: Icons.shopping_basket_rounded,
      value: '${lines.length} to buy',
      label:
          'About ${context.money(lines.fold(0, (sum, l) => sum + l.cost), whole: true)}',
      onTap: () => AppShell.goTo(context, 2),
    );
  }
}

class WasteTile extends StatelessWidget {
  const WasteTile({super.key});

  @override
  Widget build(BuildContext context) {
    final insights = PantryInsights.from(
      context.watch<CollectionCubit<PantryEvent>>().items,
      Clock.now(),
    );
    return _SmallTile(
      icon: Icons.eco_rounded,
      value: countLabel(insights.daysWithoutWaste, 'day'),
      label: 'without waste',
      onTap: () => AppShell.goTo(context, 3),
    );
  }
}

class _SmallTile extends StatelessWidget {
  const _SmallTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary),
        const SizedBox(height: Gap.sm),
        FittedBox(child: Text(value, style: context.text.titleLarge)),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class IdeaCard extends StatelessWidget {
  const IdeaCard(this.match, {super.key});

  final IdeaMatch match;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 188,
    child: AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(IdeaPage(idea: match.idea)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductArt(match.idea.art, size: 62),
          const Spacer(),
          Text(
            match.idea.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          const SizedBox(height: 3),
          Text(
            'Saves ${countLabel(match.urgent, 'item')}, '
            '${match.idea.minutes} min',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    ),
  );
}
