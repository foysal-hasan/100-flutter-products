import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../widgets/blocks.dart';
import '../widgets/movement_tile.dart';

/// The stock ledger, for everything or one product.
class MovementsPage extends StatefulWidget {
  const MovementsPage({super.key, this.productId, this.title = 'Movements'});

  final String? productId;
  final String title;

  @override
  State<MovementsPage> createState() => _MovementsPageState();
}

class _MovementsPageState extends State<MovementsPage> {
  final _search = TextEditingController();
  MovementType? _type;
  var _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _type = null;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: CollectionView<Movement>(
      builder: (context, items) {
        final visible =
            items
                .where(
                  (m) =>
                      (widget.productId == null ||
                          m.productId == widget.productId) &&
                      (_type == null || m.type == _type) &&
                      '${m.productName} ${m.reason} ${m.reference} ${m.actor}'
                          .toLowerCase()
                          .contains(_query),
                )
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        final days = <DateTime, List<Movement>>{};
        for (final m in visible.take(200)) {
          days.putIfAbsent(m.date.dateOnly, () => []).add(m);
        }
        final entries = days.entries.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SearchField(
                controller: _search,
                hint: 'Item, reason, person or reference',
                onChanged: (q) =>
                    setState(() => _query = q.trim().toLowerCase()),
              ),
            ),
            ChoiceChips<MovementType?>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: const [null, ...MovementType.values],
              selected: _type,
              labelOf: (t) => t?.label ?? 'All',
              onSelected: (t) => setState(() => _type = t),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.swap_vert_rounded,
                      title: 'No movements match',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: entries.length,
                      itemBuilder: (context, i) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionHeader(
                            entries[i].key.isSameDay(DateTime.now())
                                ? 'Today'
                                : Fmt.weekday(entries[i].key),
                            padding: const EdgeInsets.only(top: 20, bottom: 10),
                          ),
                          RowGroup(
                            children: [
                              for (final m in entries[i].value) MovementTile(m),
                            ],
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}
