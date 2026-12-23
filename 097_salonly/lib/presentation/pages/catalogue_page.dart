import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../salon.dart';
import '../widgets/service_card.dart';

enum _Sort {
  menu('Menu order'),
  price('Lowest price'),
  time('Shortest first');

  const _Sort(this.label);

  final String label;
}

class CataloguePage extends StatefulWidget {
  const CataloguePage({super.key, this.category});

  final Category? category;

  @override
  State<CataloguePage> createState() => _CataloguePageState();
}

class _CataloguePageState extends State<CataloguePage> {
  final _search = TextEditingController();
  late Category? _category = widget.category;
  _Sort _sort = _Sort.menu;
  bool _savedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _category = null;
    _savedOnly = false;
  });

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final query = _search.text.trim().toLowerCase();
    final visible = salon.services
        .where(
          (s) =>
              s.isActive &&
              (_category == null || s.category == _category) &&
              (!_savedOnly || salon.prefs.favourites.contains(s.id)) &&
              '${s.name} ${s.description}'.toLowerCase().contains(query),
        )
        .toList();
    switch (_sort) {
      case _Sort.menu:
        break;
      case _Sort.price:
        visible.sort((a, b) => a.cents.compareTo(b.cents));
      case _Sort.time:
        visible.sort((a, b) => a.minutes.compareTo(b.minutes));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('The menu'),
        actions: [
          IconButton(
            tooltip: _savedOnly ? 'Show all' : 'Show saved only',
            isSelected: _savedOnly,
            onPressed: () => setState(() => _savedOnly = !_savedOnly),
            icon: const Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(
              Icons.favorite_rounded,
              color: context.colors.primary,
            ),
          ),
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in _Sort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SearchField(
              controller: _search,
              hint: 'Balayage, facial, brows',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<Category?>(
            values: const [null, ...Category.values],
            selected: _category,
            labelOf: (c) => c?.label ?? 'All',
            padding: const EdgeInsets.symmetric(horizontal: 20),
            onSelected: (c) => setState(() => _category = c),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: _savedOnly
                        ? Icons.favorite_border_rounded
                        : Icons.search_off_rounded,
                    title: _savedOnly ? 'Nothing saved here' : 'No match',
                    message: _savedOnly
                        ? 'Tap the heart on a service to keep it.'
                        : 'Try another word or category.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 12, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const Divider(indent: 90),
                    itemBuilder: (_, i) => ServiceRow(visible[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
