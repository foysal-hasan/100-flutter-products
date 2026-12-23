import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../../domain/search.dart';
import '../../domain/timeline.dart';
import '../../domain/writer.dart';
import '../cubits/reading_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_view.dart';
import '../widgets/writer_tile.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.query = ''});

  final String query;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _query = TextEditingController(text: widget.query);
  var _sort = SearchSort.top;
  var _scope = SearchScope.everyone;
  bool _onlyPolls = false;

  bool get _isFiltered => _scope != SearchScope.everyone || _onlyPolls;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search(String value) => setState(() => _query.text = value);

  void _reset() => setState(() {
    _query.clear();
    _scope = SearchScope.everyone;
    _onlyPolls = false;
  });

  @override
  Widget build(BuildContext context) {
    final query = _query.text.trim();
    final rules = context.watchRules();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Navigator.of(context).canPop() ? 0 : 16,
        title: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            onSubmitted: context.read<ReadingCubit>().rememberSearch,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Words, #tags, from:name',
              isDense: true,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: _reset,
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
            ),
          ),
        ),
        actions: [
          PopupMenuButton<SearchSort>(
            tooltip: 'Sort results',
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final sort in SearchSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ],
      ),
      body: NotesView(
        builder: (context, notes) {
          if (query.isEmpty && !_isFiltered) {
            return _Discover(notes: notes, rules: rules, onSearch: _search);
          }
          final found = searchNotes(
            notes,
            query,
            rules: rules,
            handleOf: context.handleOf,
            scope: _scope,
            sort: _sort,
            onlyPolls: _onlyPolls,
          );
          final people = query.isEmpty || query.startsWith('#') || _isFiltered
              ? const <Writer>[]
              : context
                    .read<WritersCubit>()
                    .items
                    .where((w) => w.id != me && w.matches(query))
                    .where((w) => !rules.isBlocked(w.id))
                    .take(3)
                    .toList();
          final counts = replyCounts(notes);
          return ListView(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final scope in SearchScope.values)
                      ChoiceChip(
                        label: Text(scope.label),
                        labelStyle: TextStyle(
                          color: scope == _scope
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                        selected: scope == _scope,
                        onSelected: (_) => setState(() => _scope = scope),
                      ),
                    FilterChip(
                      label: const Text('Polls'),
                      labelStyle: TextStyle(
                        color: _onlyPolls
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                      selected: _onlyPolls,
                      onSelected: (on) => setState(() => _onlyPolls = on),
                    ),
                  ],
                ),
              ),
              const Divider(),
              for (final person in people) ...[
                WriterTile(person),
                const Divider(),
              ],
              if (found.isEmpty && people.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No notes match',
                  message: 'Try fewer words, or search everyone.',
                  actionLabel: 'Clear search',
                  onAction: _reset,
                ),
              for (final note in found)
                NoteTile(note: note, replyCount: counts[note.id] ?? 0),
            ],
          );
        },
      ),
    );
  }
}

/// Recent searches, trending tags and people to follow.
class _Discover extends StatelessWidget {
  const _Discover({
    required this.notes,
    required this.rules,
    required this.onSearch,
  });

  final List<Note> notes;
  final TimelineRules rules;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<ReadingCubit>().state.recentSearches;
    final tags = trendingTags(notes.where(rules.canSee)).take(6).toList();
    final people =
        context
            .watch<WritersCubit>()
            .items
            .where((w) => w.id != me && !w.isFollowed)
            .where((w) => !rules.isBlocked(w.id))
            .toList()
          ..sort((a, b) => b.followers.compareTo(a.followers));
    const inset = EdgeInsets.symmetric(horizontal: 16);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (recent.isNotEmpty) ...[
          Padding(
            padding: inset,
            child: SectionHeader(
              'Recent',
              actionLabel: 'Clear',
              onAction: context.read<ReadingCubit>().clearSearches,
              padding: const EdgeInsets.only(top: 12, bottom: 8),
            ),
          ),
          Padding(
            padding: inset,
            child: Wrap(
              spacing: 8,
              children: [
                for (final query in recent)
                  ActionChip(
                    label: Text(query),
                    onPressed: () => onSearch(query),
                  ),
              ],
            ),
          ),
        ],
        const Padding(
          padding: inset,
          child: SectionHeader(
            'What people write about',
            padding: EdgeInsets.only(top: 16, bottom: 4),
          ),
        ),
        for (final (i, (tag, count)) in tags.indexed)
          InkWell(
            onTap: () => onSearch('#$tag'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text('#$tag', style: context.text.titleMedium),
                  ),
                  Text(
                    count == 1 ? '1 note' : '$count notes',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (people.isNotEmpty)
          const Padding(
            padding: inset,
            child: SectionHeader(
              'People worth reading',
              padding: EdgeInsets.only(top: 20, bottom: 4),
            ),
          ),
        for (final person in people) WriterTile(person),
      ],
    );
  }
}
