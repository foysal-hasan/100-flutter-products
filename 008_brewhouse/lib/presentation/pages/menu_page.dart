import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../../domain/menu_item.dart';
import '../../domain/store.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/drink_art.dart';
import 'item_page.dart';

enum _Need {
  caffeineFree('No caffeine'),
  dairyFree('Dairy free'),
  light('Under 200 kcal');

  const _Need(this.label);

  final String label;

  /// Whether some way of making [item] fits.
  bool fits(MenuItem item) => switch (this) {
    caffeineFree => item.caffeine == 0,
    dairyFree => !item.containsDairy,
    light => BagLine(item: item).kcal < 200,
  };
}

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  static const _all = 'All';

  final _search = TextEditingController();
  String _category = _all;
  final Set<_Need> _needs = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _category = _all;
    _needs.clear();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Menu')),
    body: CollectionView<MenuItem>(
      builder: (context, menu) {
        final store = context.watchStore();
        final visible = menu
            .where(
              (m) =>
                  (_category == _all || m.category == _category) &&
                  m.matches(_search.text) &&
                  _needs.every((n) => n.fits(m)),
            )
            .toList();
        final groups = {for (final m in visible) m.category};
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverList.list(
                children: [
                  SearchField(
                    controller: _search,
                    hint: 'Search the menu',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: Gap.md),
                  ChoiceChips<String>(
                    values: const [_all, ...MenuItem.categories],
                    selected: _category,
                    onSelected: (v) => setState(() => _category = v),
                  ),
                  const SizedBox(height: Gap.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: Gap.sm,
                      children: [
                        for (final need in _Need.values)
                          FilterChip(
                            avatar: _needs.contains(need)
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: context.colors.onPrimary,
                                  )
                                : null,
                            label: Text(
                              need.label,
                              style: TextStyle(
                                color: _needs.contains(need)
                                    ? context.colors.onPrimary
                                    : context.colors.onSurface,
                              ),
                            ),
                            selected: _needs.contains(need),
                            onSelected: (on) => setState(
                              () => on ? _needs.add(need) : _needs.remove(need),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (visible.isEmpty)
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Not on the menu',
                      message: 'Try fewer filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    ),
                ],
              ),
            ),
            for (final group in groups) ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: SectionHeader(
                    group,
                    padding: const EdgeInsets.only(top: 20, bottom: 10),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 232,
                    mainAxisSpacing: Gap.md,
                    crossAxisSpacing: Gap.md,
                  ),
                  itemCount: visible.where((m) => m.category == group).length,
                  itemBuilder: (_, i) => _ItemCard(
                    item: visible
                        .where((m) => m.category == group)
                        .elementAt(i),
                    store: store,
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        );
      },
    ),
  );
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.store});

  final MenuItem item;
  final Store? store;

  @override
  Widget build(BuildContext context) {
    final soldOut = item.soldOutAt.contains(store?.id);
    final config = context.select(
      (PreferencesCubit c) => c.state.defaultConfig,
    );
    return Opacity(
      opacity: soldOut ? 0.5 : 1,
      child: AppCard(
        padding: const EdgeInsets.all(8),
        onTap: () => context.push<void>(ItemPage(item: item)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox.expand(
                child: ItemArt(
                  item,
                  config: config.copyWith(size: CupSize.medium),
                  radius: 16,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: soldOut
                          ? const _Flag('Sold out')
                          : item.isSeasonal
                          ? const _Flag('Seasonal')
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    item.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    usd(item.price),
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(label, style: context.text.labelSmall),
  );
}
