import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/diary_search.dart';
import '../diary_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/journal_picker.dart';

/// Full-text search with journal, mood, tag and bookmark filters.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial = const DiaryQuery()});

  final DiaryQuery initial;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late DiaryQuery _query = widget.initial;
  late final _text = TextEditingController(text: widget.initial.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(DiaryQuery query) => setState(() => _query = query);

  static Set<T> _toggle<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  @override
  Widget build(BuildContext context) {
    final entries = context.watchEntries();
    final results = _query.apply(entries);
    final tags = {
      ..._query.tags,
      for (final (tag, _) in tagCounts(entries)) tag,
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            tooltip: _query.favouritesOnly
                ? 'Show all entries'
                : 'Bookmarked only',
            onPressed: () =>
                _set(_query.copyWith(favouritesOnly: !_query.favouritesOnly)),
            icon: Icon(
              _query.favouritesOnly
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
            ),
          ),
          IconButton(
            tooltip: _query.oldestFirst ? 'Newest first' : 'Oldest first',
            onPressed: () =>
                _set(_query.copyWith(oldestFirst: !_query.oldestFirst)),
            icon: const Icon(Icons.swap_vert_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SearchField(
            controller: _text,
            hint: 'Words, places or tags',
            onChanged: (v) => _set(_query.copyWith(text: v)),
          ),
          const SizedBox(height: 12),
          JournalPicker(
            includeAll: true,
            selected: _query.journalId,
            onSelected: (id) => _set(_query.copyWith(journalId: () => id)),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final mood in Mood.values)
                IconButton(
                  tooltip: mood.label,
                  onPressed: () =>
                      _set(_query.copyWith(moods: _toggle(_query.moods, mood))),
                  icon: Icon(
                    moodIcons[mood],
                    size: 28,
                    color: _query.moods.isEmpty || _query.moods.contains(mood)
                        ? moodColors[mood]
                        : context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        '#$tag',
                        style: TextStyle(
                          color: _query.tags.contains(tag)
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: _query.tags.contains(tag),
                      onSelected: (_) => _set(
                        _query.copyWith(tags: _toggle(_query.tags, tag)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No entries found',
              actionLabel: _query.isEmpty ? null : 'Clear filters',
              onAction: () {
                _text.clear();
                _set(const DiaryQuery());
              },
            )
          else ...[
            Text(
              countLabel(results.length, 'entry', 'entries'),
              style: context.text.labelMedium,
            ),
            for (final (i, e) in results.indexed) ...[
              if (i > 0) const Divider(),
              if (i == 0 || e.date.year != results[i - 1].date.year)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    '${e.date.year}',
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
              EntryTile(entry: e, query: _query.text),
            ],
          ],
        ],
      ),
    );
  }
}
