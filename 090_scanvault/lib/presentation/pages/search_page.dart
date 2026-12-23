import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/search.dart';
import '../../domain/tags.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/document_list.dart';
import '../widgets/search_filters.dart';
import 'document_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _field = TextEditingController();
  SearchQuery _query = const SearchQuery();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _setText(String text) {
    _field.text = text;
    setState(() => _query = _query.copyWith(text: text));
  }

  void _clear() {
    _field.clear();
    setState(() => _query = const SearchQuery());
  }

  Future<void> _filter() async {
    final query = await context.sheet<SearchQuery>(
      (_) => SearchFilters(query: _query),
    );
    if (query != null && mounted) setState(() => _query = query);
  }

  void _open(ScanDocument document) {
    context.read<PrefsCubit>().rememberSearch(_query.text);
    context.push<void>(DocumentPage(documentId: document.id));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search')),
    body: CollectionView<ScanDocument>(
      builder: (context, all) {
        final hits = _query.isEmpty ? const <SearchHit>[] : search(all, _query);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 10),
              child: Row(
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _field,
                      hint: 'Any word on any page',
                      onChanged: (text) =>
                          setState(() => _query = _query.copyWith(text: text)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Filters',
                    onPressed: _filter,
                    icon: Badge.count(
                      count: _query.filterCount,
                      isLabelVisible: _query.filterCount > 0,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _query.isEmpty
                  ? _Suggestions(
                      documents: all,
                      onText: _setText,
                      onKind: (kind) => setState(
                        () => _query = _query.copyWith(kinds: {kind}),
                      ),
                      onTag: (tag) =>
                          setState(() => _query = _query.copyWith(tags: {tag})),
                    )
                  : hits.isEmpty
                  ? EmptyState(
                      icon: Icons.find_in_page_outlined,
                      title: 'Nothing found',
                      message: 'Locked and deleted papers are not searched.',
                      actionLabel: 'Clear search',
                      onAction: _clear,
                    )
                  : _Results(query: _query, hits: hits, onOpen: _open),
            ),
          ],
        );
      },
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.hits,
    required this.onOpen,
  });

  final SearchQuery query;
  final List<SearchHit> hits;
  final ValueChanged<ScanDocument> onOpen;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          '${hits.length} ${hits.length == 1 ? 'document' : 'documents'}, '
          '${query.sort.label.toLowerCase()} first',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      Card(
        child: Column(
          children: [
            for (final (i, hit) in hits.indexed) ...[
              if (i > 0) const Divider(indent: 72),
              DocumentTile(
                document: hit.document,
                onTap: () => onOpen(hit.document),
                subtitle: hit.snippet == null
                    ? null
                    : _Highlighted(text: hit.snippet!, words: query.words),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _Highlighted extends StatelessWidget {
  const _Highlighted({required this.text, required this.words});

  final String text;
  final List<String> words;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final part in highlight(text, words))
          TextSpan(
            text: part.text,
            style: part.isMatch
                ? TextStyle(
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.18,
                    ),
                  )
                : null,
          ),
      ],
    ),
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.documents,
    required this.onText,
    required this.onKind,
    required this.onTag,
  });

  final List<ScanDocument> documents;
  final ValueChanged<String> onText;
  final ValueChanged<DocumentKind> onKind;
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context) {
    final recent = context.prefs.recentSearches;
    final tags = countTags(documents);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (recent.isNotEmpty) ...[
          SectionHeader(
            'Recent searches',
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            actionLabel: 'Clear',
            onAction: () => context.read<PrefsCubit>().save(
              context.read<PrefsCubit>().state.copyWith(
                recentSearches: const [],
              ),
            ),
          ),
          for (final text in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(text),
              onTap: () => onText(text),
            ),
        ],
        const SectionHeader(
          'By kind',
          padding: EdgeInsets.only(top: 12, bottom: 12),
        ),
        KindGrid(documents: documents, onSelected: onKind),
        if (tags.isNotEmpty) ...[
          const SectionHeader('By tag'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final MapEntry(key: tag, value: count) in tags.entries)
                ActionChip(
                  label: Text('$tag  $count'),
                  onPressed: () => onTag(tag),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
