import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/film_list.dart';
import '../film_context.dart';
import '../pages/list_page.dart';
import 'film_widgets.dart';

/// List with overlapping posters and the share already seen.
class ListCard extends StatelessWidget {
  const ListCard(this.list, {super.key});

  final FilmList list;

  @override
  Widget build(BuildContext context) {
    final films = list.resolve(context.all<Film>()).take(5).toList();
    final progress = list.progress(context.diary);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: const EdgeInsets.all(Gap.md),
        onTap: () => context.push<void>(ListPage(listId: list.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (films.isNotEmpty) ...[
              SizedBox(
                height: 96,
                child: Stack(
                  children: [
                    for (final (i, film) in films.indexed.toList().reversed)
                      Positioned(
                        left: i * 48,
                        width: 64,
                        height: 96,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x66000000),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Poster(film, radius: 5),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
            ],
            Text(list.name, style: context.text.titleMedium),
            Text(
              '${list.filmIds.length} films · ${Fmt.percent(progress)} seen'
              '${list.isRanked ? ' · ranked' : ''}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
