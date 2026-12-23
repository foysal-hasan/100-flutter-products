import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/film_query.dart';
import '../film_context.dart';

/// Edits filters and sorting; pops with the new query.
class FilmFilterSheet extends StatefulWidget {
  const FilmFilterSheet(this.query, {super.key});

  final FilmQuery query;

  @override
  State<FilmFilterSheet> createState() => _FilmFilterSheetState();
}

class _FilmFilterSheetState extends State<FilmFilterSheet> {
  late FilmQuery _query = widget.query;

  static const _padding = EdgeInsets.only(top: Gap.lg, bottom: Gap.sm);

  @override
  Widget build(BuildContext context) {
    final decades = {for (final f in context.all<Film>()) f.decade}.toList()
      ..sort((a, b) => b.compareTo(a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Filters', style: context.text.titleLarge),
        const SectionHeader('Sort by', padding: _padding),
        ChoiceChips<FilmSort>(
          values: FilmSort.values,
          selected: _query.sort,
          labelOf: (s) => s.label,
          onSelected: (s) => setState(() => _query = _query.copyWith(sort: s)),
        ),
        const SectionHeader('In your diary', padding: _padding),
        ChoiceChips<SeenFilter>(
          values: SeenFilter.values,
          selected: _query.seen,
          labelOf: (s) => switch (s) {
            SeenFilter.any => 'Any',
            SeenFilter.unseen => 'Not seen',
            SeenFilter.seen => 'Seen',
          },
          onSelected: (s) => setState(() => _query = _query.copyWith(seen: s)),
        ),
        const SectionHeader('Decade', padding: _padding),
        ChoiceChips<int?>(
          values: [null, ...decades],
          selected: _query.decade,
          labelOf: (d) => d == null ? 'Any' : '${d}s',
          onSelected: (d) =>
              setState(() => _query = _query.copyWith(decade: () => d)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('On my services'),
          subtitle: Text(context.prefs.services.join(', ')),
          value: _query.onMyServices,
          onChanged: (v) =>
              setState(() => _query = _query.copyWith(onMyServices: v)),
        ),
        const SizedBox(height: Gap.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(_query),
            child: const Text('Show films'),
          ),
        ),
      ],
    );
  }
}
