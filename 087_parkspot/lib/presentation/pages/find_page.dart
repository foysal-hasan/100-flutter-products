import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/session.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/city_map.dart';
import '../widgets/city_plan.dart';
import '../widgets/results_sheet.dart';
import 'inbox_page.dart';
import 'lot_page.dart';

class FindPage extends StatefulWidget {
  const FindPage({super.key});

  @override
  State<FindPage> createState() => _FindPageState();
}

class _FindPageState extends State<FindPage> {
  static const _sheetSize = 0.52;

  final _search = TextEditingController();
  final _filters = <LotFilter>{};
  LotSort _sort = LotSort.distance;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filters.clear();
  });

  bool _matches(ParkingLot lot, Prefs prefs) {
    final query = _search.text.trim().toLowerCase();
    return '${lot.name} ${lot.address}'.toLowerCase().contains(query) &&
        _filters.every(
          (filter) => switch (filter) {
            LotFilter.saved => prefs.savedLots.contains(lot.id),
            LotFilter.open => lot.isOpenAt(DateTime.now()),
            LotFilter.charging => lot.evBays.isNotEmpty,
            LotFilter.covered => lot.amenities.contains(Amenity.covered),
            LotFilter.accessible => lot.accessibleBays.isNotEmpty,
            LotFilter.cheap => lot.hourlyCents < 300,
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final reviews = context.watch<CollectionCubit<Review>>().items;
    final ratings = {
      for (final id in reviews.map((r) => r.lotId).toSet())
        id: averageRating(reviews.where((r) => r.lotId == id))!,
    };
    final parkedAt = {
      for (final s in context.watch<CollectionCubit<ParkingSession>>().items)
        if (s.isActive) s.lotId,
    };
    double metres(ParkingLot lot) =>
        lot.distanceFrom(CityPlanPainter.user.dx, CityPlanPainter.user.dy);
    return Scaffold(
      body: CollectionView<ParkingLot>(
        empty: const EmptyState(
          icon: Icons.local_parking_rounded,
          title: 'No car parks here yet',
        ),
        builder: (context, all) {
          final lots = all.where((lot) => _matches(lot, prefs)).toList()
            ..sort(
              (a, b) => switch (_sort) {
                LotSort.distance => metres(a).compareTo(metres(b)),
                LotSort.price => a.hourlyCents.compareTo(b.hourlyCents),
                LotSort.free => b.freeCount.compareTo(a.freeCount),
                LotSort.rating => (ratings[b.id] ?? 0).compareTo(
                  ratings[a.id] ?? 0,
                ),
              },
            );
          return LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                CityMap(
                  lots: lots,
                  parkedAt: parkedAt,
                  bottomInset: box.maxHeight * _sheetSize - 60,
                  onSelected: (lot) =>
                      context.push<void>(LotPage(lotId: lot.id)),
                ),
                _SearchBar(
                  controller: _search,
                  onChanged: () => setState(() {}),
                ),
                DraggableScrollableSheet(
                  initialChildSize: _sheetSize,
                  minChildSize: 0.2,
                  maxChildSize: 0.84,
                  builder: (context, scroll) => ResultsSheet(
                    scroll: scroll,
                    lots: lots,
                    ratings: ratings,
                    filters: _filters,
                    sort: _sort,
                    onSort: (sort) => setState(() => _sort = sort),
                    onFilter: (filter) => setState(
                      () => _filters.contains(filter)
                          ? _filters.remove(filter)
                          : _filters.add(filter),
                    ),
                    onClear: _clear,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: SearchField(
                controller: controller,
                hint: 'Street or car park',
                onChanged: (_) => onChanged(),
              ),
            ),
          ),
          Material(
            color: context.colors.surfaceContainerLow,
            elevation: 3,
            shadowColor: const Color(0x44000000),
            borderRadius: BorderRadius.circular(14),
            child: const SizedBox.square(dimension: 50, child: InboxButton()),
          ),
        ],
      ),
    ),
  );
}
