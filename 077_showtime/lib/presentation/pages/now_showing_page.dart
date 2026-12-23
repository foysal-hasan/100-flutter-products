import 'package:showtime/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';
import '../widgets/film_carousel.dart';
import '../widgets/office_view.dart';
import '../widgets/poster.dart';
import '../widgets/showtime_chip.dart';
import 'cinema_page.dart';
import 'inbox_page.dart';
import 'movie_page.dart';
import 'settings_page.dart';
import 'ticket_page.dart';

class NowShowingPage extends StatelessWidget {
  const NowShowingPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('ShowTime'),
      actions: [
        const _InboxButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const ViewerSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: OfficeView(
      builder: (context, office) {
        final now = DateTime.now();
        final home = office.cinema(
          context.watch<ViewerPrefsCubit>().state.homeCinemaId,
        );
        final next = office.upcoming(now).firstOrNull;
        final soon = office.comingSoon(now);
        return ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            FilmCarousel(office: office, films: office.nowShowing(now)),
            if (next != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _NextVisit(office: office, ticket: next),
              ),
            if (home != null) _TonightAt(office: office, cinema: home),
            if (soon.isNotEmpty) ...[
              const SectionHeader(
                'Coming soon',
                padding: EdgeInsets.fromLTRB(20, 28, 20, 12),
              ),
              SizedBox(
                height: 236,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: soon.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _SoonCard(film: soon[i]),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<ViewerPrefsCubit>().state;
    final count = alertsFor(
      context.watchOffice(),
      now: DateTime.now(),
      reminderHours: prefs.reminderHours,
      rewards: context.watch<CollectionCubit<Reward>>().items,
      dismissed: prefs.dismissed,
    ).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _NextVisit extends StatelessWidget {
  const _NextVisit({required this.office, required this.ticket});

  final BoxOffice office;
  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final movie = office.movie(ticket.movieId);
    if (movie == null) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(TicketPage(id: ticket.id)),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            height: 74,
            child: Poster(movie: movie, radius: 10),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your next visit',
                  style: context.text.labelMedium?.copyWith(
                    color: context.amber,
                  ),
                ),
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  '${Fmt.weekday(ticket.startsAt)} at '
                  '${Fmt.time(ticket.startsAt)}, seats '
                  '${ticket.seats.join(', ')}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.qr_code_2_rounded),
        ],
      ),
    );
  }
}

/// What still starts today at the home cinema, or tomorrow once it is late.
class _TonightAt extends StatelessWidget {
  const _TonightAt({required this.office, required this.cinema});

  final BoxOffice office;
  final Cinema cinema;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = office
        .schedule(now, cinemaId: cinema.id)
        .where((s) => s.isOnSale(now))
        .toList();
    final shows = today.isNotEmpty
        ? today
        : office.schedule(
            DateTime(now.year, now.month, now.day + 1),
            cinemaId: cinema.id,
          );
    final byFilm = <String, List<Screening>>{};
    for (final show in shows) {
      byFilm.putIfAbsent(show.movieId, () => []).add(show);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          '${today.isEmpty ? 'Tomorrow' : 'Today'} at ${cinema.name}',
          actionLabel: 'Programme',
          onAction: () => context.push<void>(CinemaPage(id: cinema.id)),
          padding: const EdgeInsets.fromLTRB(20, 28, 14, 8),
        ),
        for (final entry in byFilm.entries)
          if (office.movie(entry.key) case final movie?)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                    child: InkWell(
                      onTap: () => context.push<void>(MoviePage(id: movie.id)),
                      child: Text(
                        '${movie.title}, ${movie.runtime}',
                        style: context.text.titleSmall,
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final show in entry.value)
                          ShowtimeChip(office: office, screening: show),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _SoonCard extends StatelessWidget {
  const _SoonCard({required this.film});

  final Movie film;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: () => context.push<void>(MoviePage(id: film.id)),
    child: SizedBox(
      width: 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Poster(movie: film, showTitle: true)),
          const SizedBox(height: 8),
          Text(
            'From ${Fmt.dayMonth(film.releaseDate)}',
            style: context.text.labelLarge,
          ),
          Text(
            film.genre,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
