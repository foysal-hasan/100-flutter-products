import 'package:newswire/core/core.dart';

import '../../domain/archive_query.dart';
import '../../domain/article.dart';

/// Edits the filters of an [ArchiveQuery] and pops with the new query.
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({super.key, required this.query});

  final ArchiveQuery query;

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late ArchiveQuery _query = widget.query;

  void _toggle(NewsCategory section) => setState(() {
    final next = {..._query.sections};
    if (!next.remove(section)) next.add(section);
    _query = _query.copyWith(sections: next);
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Filters', style: context.text.titleLarge),
      const SectionHeader(
        'Sections',
        padding: EdgeInsets.only(top: 16, bottom: 8),
      ),
      Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final section in NewsCategory.values)
            FilterChip(
              label: Text(
                section.label,
                style: TextStyle(
                  color: _query.sections.contains(section)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _query.sections.contains(section),
              onSelected: (_) => _toggle(section),
            ),
        ],
      ),
      const SectionHeader(
        'Published',
        padding: EdgeInsets.only(top: 16, bottom: 8),
      ),
      ChoiceChips<Period>(
        values: Period.values,
        selected: _query.period,
        labelOf: (p) => p.label,
        onSelected: (p) => setState(() => _query = _query.copyWith(period: p)),
      ),
      const SectionHeader(
        'Sort by',
        padding: EdgeInsets.only(top: 16, bottom: 8),
      ),
      ChoiceChips<ArticleSort>(
        values: ArticleSort.values,
        selected: _query.sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Only stories I have not read'),
        value: _query.unreadOnly,
        onChanged: (v) =>
            setState(() => _query = _query.copyWith(unreadOnly: v)),
      ),
      const SizedBox(height: Gap.sm),
      Row(
        spacing: Gap.md,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _query = _query.clearFilters()),
              child: const Text('Reset'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () => context.pop(_query),
              child: const Text('Show results'),
            ),
          ),
        ],
      ),
    ],
  );
}
