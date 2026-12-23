import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/beverage_style.dart';
import '../widgets/cup_sheet.dart';
import 'beverage_form_page.dart';
import 'beverage_page.dart';

/// Manages one-tap cups and the drink library.
class DrinksPage extends StatefulWidget {
  const DrinksPage({super.key});

  @override
  State<DrinksPage> createState() => _DrinksPageState();
}

class _DrinksPageState extends State<DrinksPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Drinks'),
      actions: [
        IconButton(
          tooltip: 'New drink',
          onPressed: () => context.push<void>(const BeverageFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Beverage>(
      builder: (context, beverages) {
        final cups = context.watch<CollectionCubit<Cup>>().items;
        final query = _search.text.trim().toLowerCase();
        final found = beverages
            .where((b) => b.name.toLowerCase().contains(query))
            .toList();
        final active = found.where((b) => !b.archived).toList();
        final archived = found.where((b) => b.archived).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SectionHeader(
              'My cups',
              padding: const EdgeInsets.only(bottom: Gap.sm),
              actionLabel: 'Add cup',
              onAction: () => context.sheet<void>((_) => const CupSheet()),
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  if (cups.isEmpty)
                    const ListTile(
                      title: Text('No cups yet'),
                      subtitle: Text('Save your mug or bottle to log in a tap'),
                    ),
                  for (final cup in cups)
                    ListTile(
                      onTap: () =>
                          context.sheet<void>((_) => CupSheet(cup: cup)),
                      leading: BeverageBadge(
                        beverages
                                .where((b) => b.id == cup.beverageId)
                                .firstOrNull ??
                            Beverage.unknown,
                        size: 40,
                      ),
                      title: Text(cup.name),
                      trailing: Text(
                        context.unit.format(cup.millilitres),
                        style: context.text.titleSmall,
                      ),
                    ),
                ],
              ),
            ),
            const SectionHeader('Drink library'),
            SearchField(
              controller: _search,
              hint: 'Search drinks',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.sm),
            if (found.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No drink called "${_search.text.trim()}"',
                actionLabel: 'Clear search',
                onAction: () => setState(_search.clear),
              ),
            for (final b in active) _BeverageRow(b),
            if (archived.isNotEmpty) ...[
              const SectionHeader('Archived'),
              for (final b in archived) _BeverageRow(b),
            ],
          ],
        );
      },
    ),
  );
}

class _BeverageRow extends StatelessWidget {
  const _BeverageRow(this.beverage);

  final Beverage beverage;

  @override
  Widget build(BuildContext context) {
    final facts = [
      '${Fmt.percent(beverage.factor)} hydrating',
      if (beverage.caffeine > 0) 'caffeine',
      if (beverage.sugar > 0) 'sugar',
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => context.push<void>(BeveragePage(beverageId: beverage.id)),
      leading: BeverageBadge(beverage),
      title: Text(beverage.name),
      subtitle: Text(facts.join(' · ')),
      trailing: beverage.custom
          ? const Pill('Yours')
          : const Icon(Icons.chevron_right_rounded),
    );
  }
}
