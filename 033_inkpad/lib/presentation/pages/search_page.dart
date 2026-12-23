import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/highlight_text.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_visuals.dart';
import '../widgets/query_sheet.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _text = TextEditingController();
  NoteQuery _query = const NoteQuery(status: null);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(NoteQuery query) => setState(() => _query = query);

  void _useRecent(String term) {
    _text.text = term;
    _set(_query.copyWith(text: term));
  }

  Future<void> _openFilters() async {
    final next = await context.sheet<NoteQuery>(
      (_) => QuerySheet(initial: _query),
    );
    if (next != null && mounted) _set(next);
  }

  void _open(Note note) {
    context.read<PrefsCubit>().rememberSearch(_query.text);
    context.openNote(note);
  }

  void _clear() {
    _text.clear();
    _set(const NoteQuery(status: null));
  }

  @override
  Widget build(BuildContext context) {
    // Searching archived notes is the default here, not a filter.
    final filters = _query.criteria - (_query.status == null ? 1 : 0);
    final idle = _query.text.trim().isEmpty && filters == 0;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: TextField(
            controller: _text,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => _set(_query.copyWith(text: v)),
            onSubmitted: context.read<PrefsCubit>().rememberSearch,
            decoration: InputDecoration(
              hintText: 'Words, titles or labels',
              suffixIcon: _query.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear text',
                      onPressed: () {
                        _text.clear();
                        _set(_query.copyWith(text: ''));
                      },
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Filters',
            onPressed: _openFilters,
            icon: Badge.count(
              count: filters,
              isLabelVisible: filters > 0,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: idle
          ? _Suggestions(onTerm: _useRecent, onQuery: _set)
          : CollectionView<Note>(
              builder: (context, all) {
                final found = _query.apply(all);
                if (found.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching notes',
                    message: 'Notes in the trash are not searched.',
                    actionLabel: 'Clear search',
                    onAction: _clear,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: found.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _ResultCard(
                    note: found[i],
                    words: _query.words,
                    onTap: () => _open(found[i]),
                  ),
                );
              },
            ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.note,
    required this.words,
    required this.onTap,
  });

  final Note note;
  final List<String> words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: note.color.tone(context),
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HighlightText(
          note.isJournal
              ? 'Journal, ${Fmt.dayMonth(note.journalDay!)}'
              : note.displayTitle,
          words: words,
          maxLines: 1,
          style: context.text.titleMedium,
        ),
        const SizedBox(height: 4),
        HighlightText(
          snippet(note.body, words),
          words: words,
          maxLines: 2,
          style: context.text.bodyMedium,
        ),
        const SizedBox(height: Gap.sm),
        Text(
          [
            Fmt.ago(note.updatedAt),
            if (note.status == NoteStatus.archived) 'archived',
            for (final label in note.labels) '#$label',
          ].join('  ·  '),
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Recent searches and shortcuts, shown before typing.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onTerm, required this.onQuery});

  final ValueChanged<String> onTerm;
  final ValueChanged<NoteQuery> onQuery;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    final recent = prefs.state.recentSearches;
    final labels = labelCounts(
      context.watch<CollectionCubit<Note>>().state.items,
    );
    const base = NoteQuery(status: null);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            'Recent',
            padding: const EdgeInsets.only(bottom: 4),
            actionLabel: 'Clear',
            onAction: () =>
                prefs.save(prefs.state.copyWith(recentSearches: const [])),
          ),
          for (final term in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(term),
              onTap: () => onTerm(term),
            ),
        ],
        const SectionHeader('Look for', padding: EdgeInsets.only(bottom: 10)),
        for (final (icon, label, query) in [
          (
            Icons.checklist_rounded,
            'Unfinished checklists',
            base.copyWith(withTasks: true),
          ),
          (
            Icons.alarm_rounded,
            'Notes with a reminder',
            base.copyWith(withReminder: true),
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.sm),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              onTap: () => onQuery(query),
              child: Row(
                children: [
                  Icon(icon, color: context.colors.primary),
                  const SizedBox(width: Gap.md),
                  Text(label, style: context.text.titleSmall),
                ],
              ),
            ),
          ),
        if (labels.isNotEmpty) const SectionHeader('Labels'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final label in labels.keys)
              ActionChip(
                label: Text('#$label'),
                onPressed: () => onQuery(base.copyWith(labels: {label})),
              ),
          ],
        ),
      ],
    );
  }
}
