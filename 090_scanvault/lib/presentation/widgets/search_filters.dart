import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/search.dart';
import '../../domain/tags.dart';
import 'common.dart';

/// Tiles for every kind with the number of documents.
class KindGrid extends StatelessWidget {
  const KindGrid({
    super.key,
    required this.documents,
    required this.onSelected,
  });

  final List<ScanDocument> documents;
  final ValueChanged<DocumentKind> onSelected;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      mainAxisExtent: 60,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
    ),
    itemCount: DocumentKind.values.length,
    itemBuilder: (context, i) {
      final kind = DocumentKind.values[i];
      return AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        onTap: () => onSelected(kind),
        child: Row(
          children: [
            Icon(kindIcon(kind), size: 22, color: context.colors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                kind.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            Text(
              '${documents.where((d) => d.isVisible && d.kind == kind).length}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Filter sheet. Pops with the changed query.
class SearchFilters extends StatefulWidget {
  const SearchFilters({super.key, required this.query});

  final SearchQuery query;

  @override
  State<SearchFilters> createState() => _SearchFiltersState();
}

class _SearchFiltersState extends State<SearchFilters> {
  static const _periods = [null, 7, 30, 90, 365];

  late SearchQuery _query = widget.query;

  int? get _period => _query.since == null
      ? null
      : DateTime.now().dateOnly.difference(_query.since!).inDays;

  Set<T> _toggled<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  @override
  Widget build(BuildContext context) {
    final all = context.read<CollectionCubit<ScanDocument>>().items;
    final count = search(all, _query).length;
    Widget chip(String label, {required bool on, required VoidCallback tap}) =>
        FilterChip(
          label: Text(
            label,
            style: TextStyle(
              color: on ? context.colors.onPrimary : context.colors.onSurface,
            ),
          ),
          selected: on,
          onSelected: (_) => setState(tap),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Filters', style: context.text.titleLarge)),
            TextButton(
              onPressed: () =>
                  setState(() => _query = SearchQuery(text: _query.text)),
              child: const Text('Reset'),
            ),
          ],
        ),
        const _Label('Kind'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final kind in DocumentKind.values)
              chip(
                kind.label,
                on: _query.kinds.contains(kind),
                tap: () => _query = _query.copyWith(
                  kinds: _toggled(_query.kinds, kind),
                ),
              ),
          ],
        ),
        const _Label('Tags'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tag in countTags(all).keys.take(12))
              chip(
                tag,
                on: _query.tags.contains(tag),
                tap: () =>
                    _query = _query.copyWith(tags: _toggled(_query.tags, tag)),
              ),
          ],
        ),
        const _Label('Scanned in the last'),
        ChoiceChips<int?>(
          values: _periods,
          selected: _period,
          labelOf: (days) => days == null ? 'Any time' : '$days days',
          onSelected: (days) => setState(
            () => _query = _query.copyWith(
              since: () => days == null
                  ? null
                  : DateTime.now().dateOnly.subtract(Duration(days: days)),
            ),
          ),
        ),
        const _Label('Order'),
        ChoiceChips<SearchSort>(
          values: SearchSort.values,
          selected: _query.sort,
          labelOf: (sort) => sort.label,
          onSelected: (sort) =>
              setState(() => _query = _query.copyWith(sort: sort)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Only starred'),
          value: _query.onlyStarred,
          onChanged: (value) =>
              setState(() => _query = _query.copyWith(onlyStarred: value)),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => context.pop(_query),
          child: Text('Show $count ${count == 1 ? 'document' : 'documents'}'),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(text, style: context.text.titleSmall),
  );
}
