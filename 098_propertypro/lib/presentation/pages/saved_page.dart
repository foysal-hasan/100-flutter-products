import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../../domain/search.dart';
import '../market_scope.dart';
import '../widgets/home_card.dart';
import '../widgets/tone.dart';
import 'compare_page.dart';
import 'search_page.dart';

/// Saved homes and searches.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  void _open(BuildContext context, SavedSearch search) {
    context.read<CollectionCubit<SavedSearch>>().update(
      search.checked(DateTime.now()),
    );
    context.push<void>(SearchPage(initial: search.filter, title: search.name));
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final comparing = market.prefs.compare;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Saved'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Homes'),
              Tab(text: 'Searches'),
            ],
          ),
        ),
        bottomNavigationBar: comparing.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: () => context.push<void>(const ComparePage()),
                  icon: const Icon(Icons.compare_arrows_rounded),
                  label: Text('Compare ${comparing.length} side by side'),
                ),
              ),
        body: TabBarView(
          children: [
            market.saved.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_outline_rounded,
                    title: 'No saved homes',
                    message:
                        'Tap the heart on a home. We watch the price for you.',
                    actionLabel: 'Browse homes',
                    onAction: () => AppShell.goTo(context, 0),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 24),
                    children: [
                      for (final s in market.saved)
                        if (market.home(s.id) case final home?)
                          _SavedRow(
                            home,
                            note: s.note,
                            comparing: comparing.contains(home.id),
                          ),
                    ],
                  ),
            market.searches.isEmpty
                ? const EmptyState(
                    icon: Icons.manage_search_rounded,
                    title: 'No saved searches',
                    message:
                        'Set filters and choose "Save search" to hear about '
                        'new homes.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: market.searches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
                    itemBuilder: (context, i) {
                      final s = market.searches[i];
                      final fresh = s.newMatches(market.homes).length;
                      return AppCard(
                        onTap: () => _open(context, s),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4,
                                children: [
                                  Text(s.name, style: context.text.titleMedium),
                                  Text(
                                    s.filter.summary,
                                    style: context.text.bodySmall,
                                  ),
                                  Text(
                                    '${s.filter.apply(market.homes).length} homes'
                                    '${fresh > 0 ? ' · $fresh new' : ''}',
                                    style: context.text.labelLarge?.copyWith(
                                      color: context.colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete search',
                              onPressed: () =>
                                  context.removeWithUndo<SavedSearch>(
                                    s,
                                    'Search deleted',
                                  ),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow(this.home, {required this.note, required this.comparing});

  final Property home;
  final String note;
  final bool comparing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeRow(
          home,
          trailing: Checkbox(
            semanticLabel: 'Compare ${home.title}',
            value: comparing,
            onChanged: (_) => context.toggleCompare(home.id),
          ),
        ),
        if (home.lastDrop > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Pill(
              '${dollars(home.lastDrop)} cheaper since '
              '${Fmt.dayMonth(home.prices.last.at)}',
              icon: Icons.trending_down_rounded,
              color: context.tone(const Color(0xFF15803D)),
            ),
          ),
        if (note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6, right: 8),
            child: Text(
              note,
              style: context.text.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        const Divider(),
      ],
    ),
  );
}
