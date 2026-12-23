import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../../domain/job_filter.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/job_card.dart';
import 'saved_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial = const JobFilter()});

  final JobFilter initial;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _search = TextEditingController(text: widget.initial.query);
  late var _filter = widget.initial;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<JobFilter>((_) => FilterSheet(_filter));
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = JobFilter(sort: _filter.sort));
  }

  void _save() {
    context.read<CollectionCubit<SavedSearch>>().add(
      SavedSearch(
        id: newId(),
        name: _filter.summary,
        filter: _filter,
        lastSeen: DateTime.now(),
      ),
    );
    context.toast('Search saved. New matches appear in your inbox.');
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = context.watch<CollectionCubit<SavedSearch>>().items.any(
      (s) => s.filter.summary == _filter.summary,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jobs'),
        actions: [
          IconButton(
            tooltip: 'Saved jobs and searches',
            onPressed: () => context.push<void>(const SavedPage()),
            icon: const Icon(Icons.bookmarks_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Job>(
        builder: (context, jobs) {
          final found = _filter.apply(jobs, context.profile, DateTime.now());
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _search,
                        hint: 'Title, skill, company or city',
                        onChanged: (q) =>
                            setState(() => _filter = _filter.withQuery(q)),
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
                  ],
                ),
              ),
              ChoiceChips<JobField?>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: const [null, ...JobField.values],
                selected: _filter.field,
                labelOf: (f) => f?.label ?? 'All fields',
                onSelected: (f) => setState(
                  () => _filter = JobFilter(
                    query: _filter.query,
                    type: _filter.type,
                    field: f,
                    level: _filter.level,
                    remoteOnly: _filter.remoteOnly,
                    minSalary: _filter.minSalary,
                    sort: _filter.sort,
                  ),
                ),
              ),
              Expanded(
                child: found.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No matching jobs',
                        message:
                            'Save this search to hear about the next one, or loosen the filters.',
                        actionLabel: 'Clear filters',
                        onAction: _clear,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: found.length + 1,
                        separatorBuilder: (_, i) =>
                            SizedBox(height: i == 0 ? 6 : 12),
                        itemBuilder: (_, i) => i > 0
                            ? JobCard(found[i - 1])
                            : Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${plural(found.length, 'open role')} · ${_filter.sort.label.toLowerCase()}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.titleSmall,
                                    ),
                                  ),
                                  if (!_filter.isEmpty)
                                    TextButton(
                                      onPressed: isSaved ? null : _save,
                                      child: Text(
                                        isSaved ? 'Saved' : 'Save search',
                                      ),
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
}
