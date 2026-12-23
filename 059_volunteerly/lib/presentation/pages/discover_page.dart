import 'package:volunteerly/core/core.dart';

import '../../domain/matching.dart';
import '../../domain/opportunity.dart';
import '../cubits/settings_cubit.dart';
import '../field_scope.dart';
import '../widgets/discover_filters.dart';
import '../widgets/opportunity_card.dart';
import 'organise_page.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  final _search = TextEditingController();
  Cause? _cause;
  OpportunityQuery _filters = const OpportunityQuery();
  late OpportunitySort _sort = context.read<SettingsCubit>().state.defaultSort;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  OpportunityQuery get _query => OpportunityQuery(
    text: _search.text.trim(),
    cause: _cause,
    maxDistanceKm: _filters.maxDistanceKm,
    weekendOnly: _filters.weekendOnly,
    openOnly: _filters.openOnly,
    savedOnly: _filters.savedOnly,
  );

  Future<void> _openFilters() async {
    final result = await context.sheet<(OpportunityQuery, OpportunitySort)>(
      (_) => DiscoverFilters(query: _filters, sort: _sort),
    );
    if (result == null || !mounted) return;
    setState(() {
      _filters = result.$1;
      _sort = result.$2;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SettingsCubit, VolunteerSettings>(
    listenWhen: (a, b) => a.defaultSort != b.defaultSort,
    listener: (_, s) => setState(() => _sort = s.defaultSort),
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Organise something',
            onPressed: () => context.push<void>(const OrganisePage()),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          Badge.count(
            count: _filters.filterCount,
            isLabelVisible: _filters.filterCount > 0,
            offset: const Offset(-4, 4),
            child: IconButton(
              tooltip: 'Filters',
              onPressed: _openFilters,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Opportunity>(
        builder: (context, _) {
          final now = DateTime.now();
          final field = context.watchField();
          final shown = sortOpportunities(
            field.visibleOpportunities.where(
              (o) =>
                  o.hostId != field.meId &&
                  _query.matches(o, field.groupOf(o), now),
            ),
            _sort,
            field.profile,
            now,
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SearchField(
                controller: _search,
                hint: 'Activity, group or place',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: Gap.md),
              ChoiceChips<Cause?>(
                values: const [null, ...Cause.values],
                selected: _cause,
                labelOf: (c) => c?.label ?? 'All causes',
                onSelected: (c) => setState(() => _cause = c),
              ),
              const SizedBox(height: Gap.lg),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Nothing matches',
                  message: 'Try a wider distance or another cause.',
                  actionLabel: 'Clear search and filters',
                  onAction: () => setState(() {
                    _search.clear();
                    _cause = null;
                    _filters = const OpportunityQuery();
                  }),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: Gap.md),
                  child: Text(
                    '${shown.length} ${shown.length == 1 ? 'activity' : 'activities'} · ${_sort.label}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final o in shown)
                OpportunityCard(
                  key: ValueKey(o.id),
                  opportunity: o,
                  field: field,
                ),
            ],
          );
        },
      ),
    ),
  );
}
