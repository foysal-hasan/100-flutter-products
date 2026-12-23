import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';

/// Release calendar. Films on the watchlist announce their opening.
class UpcomingPage extends StatelessWidget {
  const UpcomingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final films = context.all<Film>().where((f) => !f.isReleased(now)).toList()
      ..sort((a, b) => a.releasedOn.compareTo(b.releasedOn));
    return Scaffold(
      appBar: AppBar(title: const Text('Coming soon')),
      body: films.isEmpty
          ? const EmptyState(
              icon: Icons.event_available_rounded,
              title: 'Nothing announced',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Text(
                  'Turn on the bell and we will tell you when a film opens.',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                for (final (i, film) in films.indexed) ...[
                  if (i == 0 ||
                      films[i - 1].releasedOn.month != film.releasedOn.month)
                    SectionHeader(Fmt.pattern('MMMM y', film.releasedOn)),
                  FilmRow(
                    film,
                    caption:
                        '${Fmt.weekday(film.releasedOn)} · ${film.director}',
                    trailing: IconButton(
                      tooltip: film.onWatchlist
                          ? 'Stop reminder'
                          : 'Remind me about ${film.title}',
                      onPressed: () => context.store<Film>().update(
                        film.toggledWatchlist(now),
                      ),
                      icon: Icon(
                        film.onWatchlist
                            ? Icons.notifications_active_rounded
                            : Icons.notification_add_outlined,
                        color: film.onWatchlist
                            ? context.colors.tertiary
                            : null,
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
