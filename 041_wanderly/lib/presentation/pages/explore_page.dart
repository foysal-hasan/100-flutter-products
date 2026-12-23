import 'package:wanderly/core/core.dart';

import '../../domain/destination.dart';
import '../travel_context.dart';
import '../widgets/scene.dart';
import 'destination_page.dart';
import 'explore_filter_sheet.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _search = TextEditingController();
  DestinationFilter _filter = const DestinationFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<DestinationFilter>(
      (_) => ExploreFilterSheet(filter: _filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = const DestinationFilter();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Where next?'),
      actions: [
        IconButton(
          tooltip: _filter.savedOnly ? 'Show all places' : 'Show saved places',
          onPressed: () => setState(
            () => _filter = _filter.copyWith(savedOnly: !_filter.savedOnly),
          ),
          icon: Icon(
            _filter.savedOnly
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
          ),
        ),
        IconButton(
          tooltip: 'Filters',
          onPressed: _openFilters,
          icon: Badge.count(
            count: _filter.activeCount,
            isLabelVisible: _filter.activeCount > 0,
            child: const Icon(Icons.tune_rounded),
          ),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<Destination>(
      builder: (context, places) {
        final shown = _filter.apply(places);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'City, country or sight',
              onChanged: (v) =>
                  setState(() => _filter = _filter.copyWith(query: v)),
            ),
            const SizedBox(height: 12),
            ChoiceChips<String>(
              values: const ['All', 'City', 'Beach', 'Mountain', 'Nature'],
              selected: _filter.style,
              onSelected: (v) =>
                  setState(() => _filter = _filter.copyWith(style: v)),
            ),
            const SizedBox(height: 16),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.travel_explore_rounded,
                title: 'No matching places',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final place in shown) _DestinationCard(place),
          ],
        );
      },
    ),
  );
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard(this.place);

  final Destination place;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(DestinationPage(destinationId: place.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: Scene(
              color: Color(place.color),
              style: place.style,
              seed: place.name.length * 3,
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: SaveButton(place),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        place.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${money(place.dailyCost, 'USD')} a day',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
                Text(place.about),
                if (place.isGoodIn(DateTime.now()))
                  const Pill('At its best now', icon: Icons.wb_sunny_rounded),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Round bookmark toggle on top of artwork.
class SaveButton extends StatelessWidget {
  const SaveButton(this.place, {super.key});

  final Destination place;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: place.saved ? 'Remove from saved' : 'Save ${place.name}',
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF0F766E),
    ),
    onPressed: () => context.read<DestinationCubit>().update(
      place.withSaved(saved: !place.saved),
    ),
    icon: Icon(
      place.saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
    ),
  );
}
