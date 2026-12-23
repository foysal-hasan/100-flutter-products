import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/deal.dart';
import '../../domain/deal_filter.dart';
import '../../domain/deal_health.dart';
import '../../domain/forecast.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/deal_card.dart';
import '../widgets/deal_filter_sheet.dart';
import '../widgets/lookups.dart';
import '../widgets/stage_color.dart';
import 'deal_form_page.dart';

class PipelinePage extends StatefulWidget {
  const PipelinePage({super.key});

  @override
  State<PipelinePage> createState() => _PipelinePageState();
}

class _PipelinePageState extends State<PipelinePage> {
  final _pages = PageController(viewportFraction: 0.88);
  final _search = TextEditingController();
  var _stage = DealStage.lead;
  var _filter = const DealFilter();

  @override
  void dispose() {
    _pages.dispose();
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = const DealFilter());
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<DealFilter>(
      (_) => DealFilterSheet(_filter),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>();
    final isBoard = preferences.state.boardView;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pipeline'),
        actions: [
          IconButton(
            tooltip: isBoard ? 'Show as list' : 'Show as board',
            onPressed: () => preferences.set(
              preferences.state.copyWith(boardView: !isBoard),
            ),
            icon: Icon(
              isBoard ? Icons.view_list_rounded : Icons.view_kanban_outlined,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Filter and sort',
              onPressed: _openFilters,
              icon: Badge.count(
                count: _filter.count,
                isLabelVisible: _filter.count > 0,
                child: const Icon(Icons.tune_rounded),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: preferences.state.access.canCreate
          ? FloatingActionButton.extended(
              heroTag: 'new_deal',
              onPressed: () => context.push<void>(const DealFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Deal'),
            )
          : null,
      body: CollectionView<Deal>(
        builder: (context, all) {
          final deals = _filter.apply(
            all,
            companyName: (d) => context.company(d.companyId)?.name ?? '',
            activities: context.watch<CollectionCubit<Activity>>().items,
            now: DateTime.now(),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: SearchField(
                  controller: _search,
                  hint: 'Deal or company',
                  onChanged: (q) =>
                      setState(() => _filter = _filter.withQuery(q)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${context.money(openValue(deals))} open · ${context.money(weightedOpenValue(deals))} weighted',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              const SizedBox(height: 10),
              if (deals.isEmpty)
                Expanded(
                  child: EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: 'No deals match',
                    message: 'Try fewer filters or another search.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  ),
                )
              else if (isBoard)
                ..._board(context, deals)
              else
                Expanded(child: _DealList(deals)),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _board(BuildContext context, List<Deal> deals) => [
    ChoiceChips<DealStage>(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      values: DealStage.values,
      selected: _stage,
      labelOf: (s) => '${s.label} ${deals.where((d) => d.stage == s).length}',
      onSelected: (s) => _pages.animateToPage(
        s.index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    ),
    const SizedBox(height: 12),
    Expanded(
      child: PageView(
        controller: _pages,
        onPageChanged: (i) => setState(() => _stage = DealStage.values[i]),
        children: [
          for (final stage in DealStage.values)
            _StageColumn(stage, deals.where((d) => d.stage == stage).toList()),
        ],
      ),
    ),
  ];
}

class _StageColumn extends StatelessWidget {
  const _StageColumn(this.stage, this.deals);

  final DealStage stage;
  final List<Deal> deals;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(6, 0, 6, 12),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: stage.color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      children: [
        Container(height: 4, color: stage.color),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(stage.label, style: context.text.titleSmall),
              ),
              Text(
                context.money(deals.fold<double>(0, (s, d) => s + d.value)),
                style: context.text.titleSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: deals.isEmpty
              ? EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'No ${stage.label.toLowerCase()} deals',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(10, 12, 10, 84),
                  itemCount: deals.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => DealCard(deals[i]),
                ),
        ),
      ],
    ),
  );
}

class _DealList extends StatelessWidget {
  const _DealList(this.deals);

  final List<Deal> deals;

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<CollectionCubit<Activity>>().items;
    final now = DateTime.now();
    final open = deals.where((d) => d.stage.isOpen).toList();
    final closed = deals.where((d) => !d.stage.isOpen).toList()
      ..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        for (final (title, group) in [('Open', open), ('Closed', closed)])
          if (group.isNotEmpty) ...[
            SectionHeader(
              '$title (${group.length})',
              padding: const EdgeInsets.only(top: 8, bottom: 10),
            ),
            RowGroup(
              children: [
                for (final d in group)
                  DealRow(d, issues: healthIssues(d, activities, now)),
              ],
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
