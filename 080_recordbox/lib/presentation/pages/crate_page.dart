import 'package:recordbox/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/crate.dart';
import '../../domain/crate_query.dart';
import '../cubits/crate_actions.dart';
import '../cubits/crate_prefs.dart';
import '../widgets/record_tile.dart';
import 'inbox_page.dart';
import 'record_form_page.dart';
import 'settings_page.dart';
import 'shelves_page.dart';

class CratePage extends StatefulWidget {
  const CratePage({super.key});

  @override
  State<CratePage> createState() => _CratePageState();
}

class _CratePageState extends State<CratePage> {
  final _search = TextEditingController();
  CrateQuery _query = const CrateQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = CrateQuery(sort: _query.sort));
  }

  Future<void> _filters(Crate crate) async {
    final next = await context.sheet<CrateQuery>(
      (_) => _FilterSheet(query: _query, crate: crate),
    );
    if (next != null && mounted) setState(() => _query = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My crate'),
      actions: [
        const _InboxButton(),
        IconButton(
          tooltip: 'Shelves',
          onPressed: () => context.push<void>(const ShelvesPage()),
          icon: const Icon(Icons.shelves),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const CrateSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      heroTag: 'add_record',
      tooltip: 'Add record',
      onPressed: () => context.push<void>(const RecordFormPage()),
      child: const Icon(Icons.add_rounded),
    ),
    body: CollectionView<VinylRecord>(
      empty: EmptyState(
        icon: Icons.album_outlined,
        title: 'Your crate is empty',
        message: 'Add the record you played last and go from there.',
        actionLabel: 'Add record',
        onAction: () => context.push<void>(const RecordFormPage()),
      ),
      builder: (context, records) {
        final crate = context.watchCrate();
        final prefs = context.watch<CratePrefsCubit>();
        final shown = _query.apply(crate);
        final genres = {for (final r in records) r.genre}.toList()..sort();
        final value = shown.fold<int>(0, (sum, r) => sum + r.valueCents);
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SearchField(
                          controller: _search,
                          hint: 'Title, artist, label or song',
                          onChanged: (v) =>
                              setState(() => _query = _query.copyWith(text: v)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Badge.count(
                        count: _query.filterCount,
                        isLabelVisible: _query.filterCount > 0,
                        child: IconButton.outlined(
                          tooltip: 'Sort and filter',
                          onPressed: () => _filters(crate),
                          icon: const Icon(Icons.tune_rounded),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ChoiceChips<String?>(
                    values: [null, ...genres],
                    selected: _query.genre,
                    labelOf: (g) => g ?? 'All',
                    onSelected: (g) => setState(
                      () => _query = _query.copyWith(genre: () => g),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          [
                            shown.length == 1
                                ? '1 record'
                                : '${shown.length} records',
                            if (prefs.state.showValues)
                              context.money(value, short: true),
                          ].join(', '),
                          style: context.text.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: prefs.state.isGrid
                            ? 'Show as list'
                            : 'Show as grid',
                        onPressed: () => prefs.save(
                          prefs.state.copyWith(isGrid: !prefs.state.isGrid),
                        ),
                        icon: Icon(
                          prefs.state.isGrid
                              ? Icons.view_list_rounded
                              : Icons.grid_view_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Not in your crate',
                  message: 'No record matches. It may be safe to buy.',
                  actionLabel: 'Clear filters',
                  onAction: _clear,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
              sliver: prefs.state.isGrid
                  ? SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            childAspectRatio: 0.74,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 14,
                          ),
                      itemCount: shown.length,
                      itemBuilder: (_, i) =>
                          RecordCell(crate: crate, record: shown[i]),
                    )
                  : SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) => RecordTile(
                        record: shown[i],
                        trailing: prefs.state.showValues
                            ? Text(
                                context.money(shown[i].valueCents),
                                style: context.text.titleSmall,
                              )
                            : null,
                      ),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<CratePrefsCubit>().state;
    final count = alertsFor(
      context.watchCrate(),
      now: DateTime.now(),
      cleanEvery: prefs.cleanEvery,
      money: (cents) => context.money(cents, short: true),
      dismissed: prefs.dismissed,
    ).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.query, required this.crate});

  final CrateQuery query;
  final Crate crate;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late CrateQuery _query = widget.query;

  @override
  Widget build(BuildContext context) {
    final decades = {for (final r in widget.crate.records) r.decade}.toList()
      ..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sort by', style: context.text.titleMedium),
        const SizedBox(height: 8),
        ChoiceChips<CrateSort>(
          values: CrateSort.values,
          selected: _query.sort,
          labelOf: (s) => s.label,
          onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
        ),
        const SizedBox(height: 18),
        Text('Decade', style: context.text.titleMedium),
        const SizedBox(height: 8),
        ChoiceChips<String?>(
          values: [null, ...decades],
          selected: _query.decade,
          labelOf: (d) => d ?? 'Any',
          onSelected: (d) =>
              setState(() => _query = _query.copyWith(decade: () => d)),
        ),
        const SizedBox(height: 18),
        Text('Shelf', style: context.text.titleMedium),
        const SizedBox(height: 8),
        ChoiceChips<String?>(
          values: [null, for (final s in widget.crate.shelves) s.id],
          selected: _query.shelfId,
          labelOf: (id) => widget.crate.shelf(id)?.name ?? 'Any',
          onSelected: (id) =>
              setState(() => _query = _query.copyWith(shelfId: () => id)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Hide records on loan'),
          value: _query.homeOnly,
          onChanged: (v) =>
              setState(() => _query = _query.copyWith(homeOnly: v)),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(_query),
            child: const Text('Show records'),
          ),
        ),
      ],
    );
  }
}
