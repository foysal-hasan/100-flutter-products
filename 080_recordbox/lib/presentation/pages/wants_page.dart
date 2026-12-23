import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/want_tile.dart';
import 'want_form_page.dart';

enum _WantFilter { all, available, priority }

class WantsPage extends StatefulWidget {
  const WantsPage({super.key});

  @override
  State<WantsPage> createState() => _WantsPageState();
}

class _WantsPageState extends State<WantsPage> {
  _WantFilter _filter = _WantFilter.all;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Wantlist'),
      actions: [
        IconButton(
          tooltip: 'Add to wantlist',
          onPressed: () => context.push<void>(const WantFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Want>(
      empty: EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Nothing on the hunt',
        message: 'Add a record with your top price and we watch for copies.',
        actionLabel: 'Add to wantlist',
        onAction: () => context.push<void>(const WantFormPage()),
      ),
      builder: (context, wants) {
        final crate = context.watchCrate();
        bool isAvailable(Want w) => crate.matchesFor(w).isNotEmpty;
        final shown =
            wants
                .where(
                  (w) => switch (_filter) {
                    _WantFilter.all => true,
                    _WantFilter.available => isAvailable(w),
                    _WantFilter.priority => w.isPriority,
                  },
                )
                .toList()
              ..sort((a, b) {
                int rank(Want w) =>
                    (isAvailable(w) ? 0 : 2) + (w.isPriority ? 0 : 1);
                final byRank = rank(a).compareTo(rank(b));
                return byRank != 0 ? byRank : a.title.compareTo(b.title);
              });
        final budget = shown.fold<int>(0, (sum, w) => sum + w.maxCents);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<_WantFilter>(
              values: _WantFilter.values,
              selected: _filter,
              labelOf: (f) => switch (f) {
                _WantFilter.all => 'All',
                _WantFilter.available => 'Within my limit',
                _WantFilter.priority => 'Priority',
              },
              onSelected: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: 14),
            Text(
              '${shown.length} wanted, up to '
              '${context.money(budget, short: true)} in all',
              style: context.text.titleSmall,
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing here right now',
                actionLabel: 'Clear filters',
                onAction: () => setState(() => _filter = _WantFilter.all),
              ),
            for (final want in shown) WantTile(crate: crate, want: want),
          ],
        );
      },
    ),
  );
}
