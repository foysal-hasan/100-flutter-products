import 'package:currencygo/core/core.dart';

import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/spend_row.dart';

/// Every spend of a trip with search, category filter and sorting.
class SpendsPage extends StatefulWidget {
  const SpendsPage({super.key, required this.trip});

  final Trip trip;

  @override
  State<SpendsPage> createState() => _SpendsPageState();
}

class _SpendsPageState extends State<SpendsPage> {
  final _search = TextEditingController();
  SpendCategory? _category;
  bool _byAmount = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watchHome();
    final all = context.watch<CollectionCubit<Spend>>().items.where(
      (s) => s.tripId == widget.trip.id,
    );
    final shown =
        all
            .where(
              (s) =>
                  s.matches(_search.text) &&
                  (_category == null || s.category == _category),
            )
            .toList()
          ..sort(
            (a, b) =>
                _byAmount ? b.usd.compareTo(a.usd) : b.date.compareTo(a.date),
          );
    final total = shown.fold<double>(0, (sum, s) => sum + s.usd);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spends'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _byAmount = !_byAmount),
            icon: const Icon(Icons.swap_vert_rounded, size: 20),
            label: Text(_byAmount ? 'Amount' : 'Newest'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SearchField(
              controller: _search,
              hint: 'Search titles and notes',
              onChanged: (_) => setState(() {}),
            ),
          ),
          ChoiceChips<SpendCategory?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: const [null, ...SpendCategory.values],
            selected: _category,
            labelOf: (c) => c?.label ?? 'All',
            onSelected: (c) => setState(() => _category = c),
          ),
          Expanded(
            child: shown.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching spends',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _search.clear();
                      _category = null;
                    }),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    children: [
                      Text(
                        '${shown.length} spends, ${home.ofUsd(total)}',
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      for (final s in shown)
                        SpendRow(spend: s, trip: widget.trip),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
