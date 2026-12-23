import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/idea.dart';
import '../../domain/idea_book.dart';
import '../../domain/pantry_item.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/home_cards.dart';
import '../widgets/inbox_button.dart';
import '../widgets/item_row.dart';
import 'add_page.dart';
import 'ideas_page.dart';
import 'stocktake_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name);
    final preferences = context.watch<PreferencesCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name == null ? 'PantryPal' : 'Hello, ${name.split(' ').first}',
        ),
        actions: const [
          InboxButton(),
          SizedBox(width: Gap.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add food',
        onPressed: () => context.push<void>(const AddPage()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<PantryItem>(
        empty: EmptyState(
          icon: Icons.kitchen_rounded,
          title: 'Your shelves are empty',
          message: 'Add a few things from the fridge to get started.',
          actionLabel: 'Add food',
          onAction: () => context.push<void>(const AddPage()),
        ),
        builder: (context, items) {
          final now = Clock.now();
          final urgent =
              items
                  .where(
                    (i) => switch (i.freshness(now, preferences.soonDays)) {
                      Freshness.expired || Freshness.soon => true,
                      _ => false,
                    },
                  )
                  .toList()
                ..sort((a, b) => a.nextExpiry!.compareTo(b.nextExpiry!));
          final ideas = matchIdeas(
            ideaBook,
            items,
            now,
            preferences.soonDays,
          ).where((m) => m.urgent > 0).take(5).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              StockCard(items: items, soonDays: preferences.soonDays),
              const SizedBox(height: Gap.md),
              Row(
                spacing: Gap.md,
                children: [
                  Expanded(child: ToBuyTile(items: items)),
                  const Expanded(child: WasteTile()),
                ],
              ),
              const SectionHeader('Use these first'),
              if (urgent.isEmpty)
                Text(
                  'Nothing needs using up in the next '
                  '${countLabel(preferences.soonDays, 'day')}. Nice.',
                  style: context.text.bodyLarge,
                ),
              for (final i in urgent) ItemRow(i),
              if (ideas.isNotEmpty) ...[
                SectionHeader(
                  'Cook it before it goes',
                  actionLabel: 'All ideas',
                  onAction: () => context.push<void>(const IdeasPage()),
                ),
                SizedBox(
                  height: 176,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ideas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
                    itemBuilder: (_, i) => IdeaCard(ideas[i]),
                  ),
                ),
              ],
              const SizedBox(height: Gap.xl),
              AppCard(
                onTap: () => context.push<void>(const StocktakePage()),
                child: Row(
                  spacing: Gap.md,
                  children: [
                    Icon(
                      Icons.fact_check_outlined,
                      color: context.colors.primary,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Quick count', style: context.text.titleMedium),
                          Text(
                            'Walk past a shelf and set the numbers straight',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
