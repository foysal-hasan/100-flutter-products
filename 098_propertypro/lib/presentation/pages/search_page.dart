import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../../domain/search.dart';
import '../market_scope.dart';
import '../widgets/area_map.dart';
import '../widgets/home_card.dart';
import 'filter_page.dart';
import 'home_page.dart';
import 'notices_page.dart';
import 'property_settings.dart';

/// Search results as a list or on the map.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial = const HomeFilter(), this.title});

  final HomeFilter initial;

  /// Shown instead of the brand bar when opened from a saved search.
  final String? title;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late HomeFilter _filter = widget.initial;
  late final _search = TextEditingController(text: widget.initial.query);
  bool _map = false;
  String? _selected;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.push<HomeFilter>(FilterPage(initial: _filter));
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() => setState(() {
    _filter = const HomeFilter();
    _search.clear();
  });

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final homes = _filter.apply(market.homes);
    final selected = homes.where((h) => h.id == _selected).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'PropertyPro'),
        actions: [
          if (widget.title == null) ...[
            IconButton(
              tooltip: 'Updates',
              onPressed: () => context.push<void>(const NoticesPage()),
              icon: Badge.count(
                count: market.unseenNotices,
                isLabelVisible: market.unseenNotices > 0,
                child: const Icon(Icons.notifications_none_rounded),
              ),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () => context.push<void>(const PropertySettings()),
              icon: Avatar(market.myName, size: 30),
            ),
            const SizedBox(width: Gap.xs),
          ],
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Street, area or type',
                    onChanged: (v) =>
                        setState(() => _filter = _filter.copyWith(query: v)),
                  ),
                ),
                IconButton(
                  tooltip: 'Filters',
                  onPressed: _openFilters,
                  icon: Badge.count(
                    count: _filter.ruleCount,
                    isLabelVisible: _filter.ruleCount > 0,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CollectionView<Property>(
                    builder: (context, _) {
                      if (_map) {
                        return Stack(
                          children: [
                            Positioned.fill(
                              child: AreaMap(
                                homes: homes,
                                selectedId: _selected,
                                savedIds: {for (final s in market.saved) s.id},
                                onSelected: (id) =>
                                    setState(() => _selected = id),
                              ),
                            ),
                            if (selected != null)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 16,
                                child: AppCard(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    4,
                                    12,
                                    4,
                                  ),
                                  child: HomeRow(
                                    selected,
                                    onTap: () => context.push<void>(
                                      HomeDetailPage(id: selected.id),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }
                      if (homes.isEmpty) {
                        return EmptyState(
                          icon: Icons.home_work_outlined,
                          title: 'No homes match',
                          message: 'Widen the price or drop a requirement.',
                          actionLabel: 'Clear filters',
                          onAction: _clear,
                        );
                      }
                      return RefreshIndicator(
                        onRefresh: context
                            .read<CollectionCubit<Property>>()
                            .load,
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          itemCount: homes.length + 1,
                          itemBuilder: (_, i) => i == 0
                              ? Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    '${homes.length} '
                                    '${homes.length == 1 ? 'home' : 'homes'} · '
                                    '${_filter.sort.label.toLowerCase()}',
                                    style: context.text.bodySmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: HomeCard(homes[i - 1]),
                                ),
                        ),
                      );
                    },
                  ),
                ),
                Align(
                  alignment: _map
                      ? Alignment.topCenter
                      : Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: _ViewToggle(
                      map: _map,
                      onTap: () => setState(() => _map = !_map),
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

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.map, required this.onTap});

  final bool map;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: context.colors.onSurface,
      foregroundColor: context.colors.surface,
      minimumSize: const Size(0, 44),
      shape: const StadiumBorder(),
      elevation: 4,
    ),
    onPressed: onTap,
    icon: Icon(map ? Icons.view_agenda_outlined : Icons.map_outlined, size: 19),
    label: Text(map ? 'List' : 'Map'),
  );
}
