import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/film_list.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';

/// Adds films to a list, with search.
class FilmPickerPage extends StatefulWidget {
  const FilmPickerPage({super.key, required this.listId});

  final String listId;

  @override
  State<FilmPickerPage> createState() => _FilmPickerPageState();
}

class _FilmPickerPageState extends State<FilmPickerPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<FilmList>>();
    final list = cubit.byId(widget.listId);
    final films = context.all<Film>().where((f) => f.matches(_query)).toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add films'),
        actions: [
          TextButton(
            onPressed: () => context.pop<void>(),
            child: Text('Done (${list?.filmIds.length ?? 0})'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SearchField(
            hint: 'Title, director or actor',
            onChanged: (q) => setState(() => _query = q),
          ),
          const SizedBox(height: Gap.sm),
          if (films.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No film by that name',
            ),
          if (list != null)
            for (final film in films)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                secondary: SizedBox(width: 34, child: Poster(film, radius: 3)),
                title: Text(film.title),
                subtitle: Text('${film.year} · ${film.director}'),
                value: list.filmIds.contains(film.id),
                onChanged: (_) => cubit.update(list.toggled(film.id)),
              ),
        ],
      ),
    );
  }
}
