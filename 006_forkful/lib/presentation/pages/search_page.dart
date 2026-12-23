import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/restaurant.dart';
import '../../domain/restaurant_filter.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/filter_bar.dart';
import '../widgets/restaurant_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  RestaurantFilter _filter = const RestaurantFilter();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    _controller.text = query;
    setState(() => _filter = _filter.copyWith(query: query));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (q) =>
              setState(() => _filter = _filter.copyWith(query: q)),
          onSubmitted: context.read<PreferencesCubit>().remember,
          decoration: InputDecoration(
            hintText: 'Try ramen or tacos',
            isDense: true,
            suffixIcon: _filter.query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () => _search(''),
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
      ),
    ),
    body: _filter.query.trim().isEmpty
        ? _Suggestions(onPick: _search)
        : CollectionView<Restaurant>(
            builder: (context, items) {
              final results = _filter.apply(items, Clock.now());
              return ListView(
                padding: const EdgeInsets.only(top: Gap.sm, bottom: Gap.xl),
                children: [
                  FilterBar(
                    filter: _filter,
                    onChanged: (f) => setState(() => _filter = f),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SectionHeader(
                      results.length == 1
                          ? '1 result'
                          : '${results.length} results',
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  if (results.isEmpty)
                    EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches for "${_filter.query.trim()}"',
                      message: _filter.activeCount > 0
                          ? 'Your filters may be hiding results.'
                          : 'Check the spelling or try a cuisine.',
                      actionLabel: _filter.activeCount > 0
                          ? 'Clear filters'
                          : 'Clear search',
                      onAction: () => _filter.activeCount > 0
                          ? setState(
                              () => _filter = RestaurantFilter(
                                query: _filter.query,
                              ),
                            )
                          : _search(''),
                    ),
                  for (final r in results)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: RestaurantCard(
                        r,
                        matches: _filter.matchingDishes(r),
                      ),
                    ),
                ],
              );
            },
          ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});

  final ValueChanged<String> onPick;

  static const _popular = [
    'Ramen',
    'Burger',
    'Biryani',
    'Tacos',
    'Tiramisu',
    'Salad',
    'Pancakes',
    'Bao',
  ];

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<PreferencesCubit>().state.recentSearches;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            'Recent',
            actionLabel: 'Clear',
            onAction: context.read<PreferencesCubit>().clearRecent,
            padding: const EdgeInsets.only(top: 12, bottom: 4),
          ),
          for (final query in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(query),
              onTap: () => onPick(query),
            ),
        ],
        const SectionHeader('Popular right now'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final query in _popular)
              ActionChip(label: Text(query), onPressed: () => onPick(query)),
          ],
        ),
      ],
    );
  }
}
