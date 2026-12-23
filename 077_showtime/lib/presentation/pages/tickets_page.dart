import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../widgets/office_view.dart';
import '../widgets/poster.dart';
import 'film_year_page.dart';
import 'ticket_page.dart';

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  bool _showPast = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tickets'),
      actions: [
        IconButton(
          tooltip: 'Your year in film',
          onPressed: () => context.push<void>(const FilmYearPage()),
          icon: const Icon(Icons.insights_rounded),
        ),
      ],
    ),
    body: OfficeView(
      builder: (context, office) {
        final now = DateTime.now();
        final upcoming = office.upcoming(now);
        final past = office.tickets.where((t) => !upcoming.contains(t)).toList()
          ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
        final shown = _showPast ? past : upcoming;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text('Upcoming (${upcoming.length})'),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Past (${past.length})'),
                ),
              ],
              selected: {_showPast},
              onSelectionChanged: (v) => setState(() => _showPast = v.first),
            ),
            const SizedBox(height: 18),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.confirmation_number_outlined,
                title: _showPast ? 'No visits yet' : 'Nothing booked',
                message: _showPast
                    ? 'Films you have seen are kept here.'
                    : 'Find a film and your ticket appears here.',
                actionLabel: _showPast ? null : 'See what is on',
                onAction: () => AppShell.goTo(context, 0),
              ),
            for (final ticket in shown)
              if (office.movie(ticket.movieId) case final movie?)
                _TicketRow(
                  ticket: ticket,
                  movie: movie,
                  cinema: office.cinema(ticket.cinemaId),
                  stars: office.myReview(movie.id)?.stars,
                ),
          ],
        );
      },
    ),
  );
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.ticket,
    required this.movie,
    required this.cinema,
    required this.stars,
  });

  final Ticket ticket;
  final Movie movie;
  final Cinema? cinema;
  final int? stars;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(TicketPage(id: ticket.id)),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            height: 90,
            child: Poster(movie: movie, radius: 10),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${Fmt.weekday(ticket.startsAt)} at '
                  '${Fmt.time(ticket.startsAt)}\n${cinema?.name ?? ''}, '
                  '${ticket.seats.join(', ')}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                if (ticket.isCancelled)
                  Pill('Cancelled', color: context.colors.error)
                else if (stars != null && ticket.isWatched(DateTime.now()))
                  RatingStars(stars!.toDouble()),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
