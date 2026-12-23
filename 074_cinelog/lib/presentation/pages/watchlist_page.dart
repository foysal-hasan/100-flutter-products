import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import 'tonight_page.dart';

enum _Order { added, shortest, best }

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  _Order _order = _Order.added;

  void _remove(Film film) {
    final cubit = context.store<Film>()
      ..update(film.toggledWatchlist(DateTime.now()));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${film.title} removed'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.update(film),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Watchlist')),
    body: CollectionView<Film>(
      builder: (context, films) {
        final list = films.where((f) => f.onWatchlist).toList()
          ..sort(
            (a, b) => switch (_order) {
              _Order.added => b.watchlistedAt!.compareTo(a.watchlistedAt!),
              _Order.shortest => a.minutes.compareTo(b.minutes),
              _Order.best => b.communityStars.compareTo(a.communityStars),
            },
          );
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.bookmark_outline_rounded,
            title: 'Nothing to watch',
            message: 'Bookmark films you want to see.',
            actionLabel: 'Browse films',
            onAction: () => AppShell.goTo(context, 1),
          );
        }
        final now = DateTime.now();
        final minutes = list
            .where((f) => f.isReleased(now))
            .fold<int>(0, (sum, f) => sum + f.minutes);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              color: context.colors.primary,
              onTap: () => context.push<void>(const TonightPage()),
              child: Row(
                children: [
                  Icon(
                    Icons.casino_outlined,
                    size: 34,
                    color: context.colors.onPrimary,
                  ),
                  const SizedBox(width: Gap.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What are we watching tonight?',
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                        Text(
                          'Let CineLog choose from your list',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<_Order>(
              values: _Order.values,
              selected: _order,
              labelOf: (o) => switch (o) {
                _Order.added => 'Recently added',
                _Order.shortest => 'Shortest',
                _Order.best => 'Best rated',
              },
              onSelected: (o) => setState(() => _order = o),
            ),
            const SizedBox(height: Gap.md),
            Text(
              '${list.length} films · ${minutes ~/ 60} h ${minutes % 60} min '
              'ready to watch',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xs),
            for (final film in list)
              Dismissible(
                key: ValueKey(film.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _remove(film),
                child: FilmRow(
                  film,
                  caption: film.isReleased(now)
                      ? '${film.minutes} min · ${film.genre.label}'
                            '${film.services.isEmpty ? '' : ' · ${film.services.first}'}'
                      : 'Opens ${Fmt.dayMonth(film.releasedOn)}',
                  trailing: IconButton(
                    tooltip: 'Remove ${film.title}',
                    onPressed: () => _remove(film),
                    icon: Icon(
                      Icons.bookmark_rounded,
                      color: context.colors.tertiary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
