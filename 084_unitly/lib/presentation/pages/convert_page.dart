import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/query.dart';
import '../../domain/records.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/category_style.dart';
import '../widgets/query_result.dart';
import 'converter_page.dart';
import 'custom_units_page.dart';
import 'settings.dart';
import 'sizes_page.dart';

class ConvertPage extends StatefulWidget {
  const ConvertPage({super.key});

  @override
  State<ConvertPage> createState() => _ConvertPageState();
}

class _ConvertPageState extends State<ConvertPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _setQuery(String text) => setState(() => _query.text = text);

  static bool _matches(UnitCategory category, Catalog catalog, String query) =>
      category.label.toLowerCase().contains(query) ||
      catalog
          .unitsOf(category)
          .any(
            (u) =>
                u.name.toLowerCase().contains(query) ||
                u.symbol.toLowerCase() == query ||
                u.aliases.contains(query),
          );

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final text = _query.text.trim();
    final query = parseQuery(text, catalog);
    final categories = query != null
        ? const <UnitCategory>[]
        : UnitCategory.values
              .where((c) => _matches(c, catalog, text.toLowerCase()))
              .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unitly'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const UnitSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          TextField(
            key: const ValueKey('query'),
            controller: _query,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.done,
            style: context.text.titleMedium,
            decoration: InputDecoration(
              hintText: 'Type 5 ft 11 in to cm',
              prefixIcon: const Icon(Icons.bolt_rounded),
              suffixIcon: text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: () => _setQuery(''),
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (query != null)
            QueryResult(query: query, catalog: catalog)
          else if (categories.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Not sure what that is',
              message: 'Try an amount and a unit, such as 180 lb in kg.',
              actionLabel: 'Clear',
              onAction: () => _setQuery(''),
            )
          else ...[
            if (text.isEmpty) ...[
              _Examples(onSelected: _setQuery),
              const _QuickPairs(),
              const SectionHeader('All units'),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 135,
                mainAxisExtent: 108,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: categories.length,
              itemBuilder: (_, i) => _CategoryCard(categories[i]),
            ),
            if (text.isEmpty) ...[
              const SectionHeader('More'),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: _LinkCard(
                      icon: Icons.checkroom_rounded,
                      title: 'Shoe and clothing sizes',
                      onTap: () => context.push<void>(const SizesPage()),
                    ),
                  ),
                  Expanded(
                    child: _LinkCard(
                      icon: Icons.add_box_rounded,
                      title: 'My own units',
                      onTap: () => context.push<void>(const CustomUnitsPage()),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples({required this.onSelected});

  final ValueChanged<String> onSelected;

  static const _examples = [
    '180 lb in kg',
    '1 1/2 cup to mL',
    '100 km/h in mph',
    '8 L/100km to mpg',
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 8,
      children: [
        for (final example in _examples)
          ActionChip(
            label: Text(example),
            onPressed: () => onSelected(example),
          ),
      ],
    ),
  );
}

/// Favourites as one-tap cards showing what one unit is worth.
class _QuickPairs extends StatelessWidget {
  const _QuickPairs();

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final settings = context.watch<SettingsCubit>().state;
    final pairs = context.watch<CollectionCubit<Favourite>>().items;
    if (pairs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Favourites'),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: pairs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final pair = pairs[i];
              final from = catalog.find(pair.category, pair.from);
              final to = catalog.find(pair.category, pair.to);
              if (from == null || to == null) return const SizedBox.shrink();
              return SizedBox(
                width: 152,
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push<void>(
                    ConverterPage(
                      category: pair.category,
                      from: pair.from,
                      to: pair.to,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            pair.category.icon,
                            size: 18,
                            color: context.colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '1 ${from.symbol}',
                              style: context.text.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      FittedBox(
                        child: Text(
                          '${settings.format(convert(1, from, to))} ${to.symbol}',
                          style: context.text.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard(this.category);

  final UnitCategory category;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(ConverterPage(category: category)),
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CategoryBadge(category),
        Text(
          category.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: onTap,
    child: Row(
      children: [
        IconSquare(icon),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, maxLines: 2, style: context.text.titleSmall),
        ),
      ],
    ),
  );
}
