import 'package:cinelog/core/core.dart';

import '../../domain/film_list.dart';
import '../film_context.dart';
import 'list_form.dart';

class AddToListSheet extends StatelessWidget {
  const AddToListSheet({super.key, required this.filmId});

  final String filmId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Add to a list', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final list in context.all<FilmList>())
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(list.name),
          subtitle: Text('${list.filmIds.length} films'),
          value: list.filmIds.contains(filmId),
          onChanged: (_) =>
              context.store<FilmList>().update(list.toggled(filmId)),
        ),
      const SizedBox(height: Gap.sm),
      OutlinedButton.icon(
        onPressed: () =>
            context.sheet<void>((_) => ListForm(firstFilmId: filmId)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New list'),
      ),
    ],
  );
}
