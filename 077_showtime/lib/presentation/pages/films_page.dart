import 'package:showtime/core/core.dart';

import '../../domain/film_query.dart';
import '../widgets/film_grid.dart';
import '../widgets/office_view.dart';

class FilmsPage extends StatefulWidget {
  const FilmsPage({super.key});

  @override
  State<FilmsPage> createState() => _FilmsPageState();
}

class _FilmsPageState extends State<FilmsPage> {
  final _search = TextEditingController();
  FilmQuery _query = const FilmQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = FilmQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Films'),
      actions: [
        PopupMenuButton<FilmSort>(
          tooltip: 'Sort films',
          icon: const Icon(Icons.swap_vert_rounded),
          initialValue: _query.sort,
          onSelected: (sort) =>
              setState(() => _query = _query.copyWith(sort: sort)),
          itemBuilder: (_) => [
            for (final sort in FilmSort.values)
              PopupMenuItem(value: sort, child: Text(sort.label)),
          ],
        ),
      ],
    ),
    body: OfficeView(
      builder: (context, office) {
        final shown = _query.apply(office);
        final genres = {for (final m in office.movies) m.genre}.toList()
          ..sort();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            SearchField(
              controller: _search,
              hint: 'Film, director or actor',
              onChanged: (v) =>
                  setState(() => _query = _query.copyWith(text: v)),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  _FilterToggle(
                    label: 'Saved',
                    icon: Icons.bookmark_rounded,
                    value: _query.savedOnly,
                    onChanged: (v) =>
                        setState(() => _query = _query.copyWith(savedOnly: v)),
                  ),
                  _FilterToggle(
                    label: 'Family friendly',
                    icon: Icons.family_restroom_rounded,
                    value: _query.familyOnly,
                    onChanged: (v) =>
                        setState(() => _query = _query.copyWith(familyOnly: v)),
                  ),
                  for (final genre in genres)
                    _FilterToggle(
                      label: genre,
                      value: _query.genre == genre,
                      onChanged: (v) => setState(
                        () => _query = _query.copyWith(
                          genre: () => v ? genre : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '${shown.length} films, ${_query.sort.label.toLowerCase()} first',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No films match',
                message: _query.savedOnly
                    ? 'Save a film from its page to find it here.'
                    : 'Try another name or fewer filters.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              )
            else
              FilmGrid(office: office, films: shown),
          ],
        );
      },
    ),
  );
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle({
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final foreground = value ? context.colors.onPrimary : null;
    return FilterChip(
      avatar: icon == null ? null : Icon(icon, size: 18, color: foreground),
      label: Text(label, style: TextStyle(color: foreground)),
      selected: value,
      onSelected: onChanged,
    );
  }
}
