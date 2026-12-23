import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';

/// Filmography of a director or actor, with the user's completion.
class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final diary = context.diary;
    final films = context.all<Film>().where((f) => f.involves(name)).toList()
      ..sort((a, b) => b.releasedOn.compareTo(a.releasedOn));
    final released = films.where((f) => f.isReleased(now)).toList();
    final seen = released.where((f) => diary.hasSeen(f.id)).toList();
    final stars = [for (final f in seen) diary.starsFor(f.id)!];
    final isDirector = films.any((f) => f.director == name);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Avatar(name, size: 84),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: context.text.headlineSmall),
                    Text(
                      '${isDirector ? 'Director' : 'Actor'} · '
                      '${films.length} films',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  released.isNotEmpty && seen.length == released.length
                      ? 'You have seen everything'
                      : 'You have seen ${seen.length} of ${released.length}',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: Gap.sm),
                LinearProgressIndicator(
                  value: released.isEmpty ? 0 : seen.length / released.length,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: context.colors.outlineVariant,
                ),
                if (stars.isNotEmpty) ...[
                  const SizedBox(height: Gap.md),
                  Text(
                    'Your average: '
                    '${(stars.reduce((a, b) => a + b) / stars.length).toStringAsFixed(1)} stars',
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Filmography'),
          for (final film in films)
            FilmRow(
              film,
              caption: film.director == name
                  ? '${film.year} · Director'
                  : '${film.year} · ${film.cast.firstWhere((c) => c.name == name).role}',
              trailing: diary.starsFor(film.id) == null
                  ? null
                  : RatingStars(diary.starsFor(film.id)!, size: 13),
            ),
        ],
      ),
    );
  }
}
