import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../widgets/office_view.dart';
import '../widgets/ticket_stub.dart';
import 'cinema_page.dart';
import 'movie_page.dart';
import 'review_form_page.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.id, this.isNew = false});

  final String id;

  /// Shown right after paying.
  final bool isNew;

  Future<void> _cancel(BuildContext context, Ticket ticket) async {
    final tickets = context.read<CollectionCubit<Ticket>>();
    final refund = ticket.refundIfCancelled(DateTime.now());
    final confirmed = await context.confirm(
      title: 'Cancel this booking?',
      message: refund > 0
          ? '${Fmt.money(refund / 100)} goes back to ${ticket.cardLabel}. The '
                'booking fee is not refunded.'
          : 'The film starts in less than two hours, so there is no refund.',
      action: 'Cancel booking',
    );
    if (!confirmed) return;
    final isSaved = await tickets.update(ticket.cancel(DateTime.now()));
    if (isSaved && context.mounted) context.toast('Booking cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final ticket = office.tickets.where((t) => t.id == id).firstOrNull;
    final movie = ticket == null ? null : office.movie(ticket.movieId);
    if (ticket == null || movie == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.confirmation_number_outlined,
          title: 'Ticket not found',
        ),
      );
    }
    final now = DateTime.now();
    final cinema = office.cinema(ticket.cinemaId);
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'You are going!' : 'Your ticket')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          TicketStub(ticket: ticket, movie: movie, cinema: cinema),
          const SizedBox(height: 18),
          if (ticket.isCancelled)
            Text(
              ticket.refundCents > 0
                  ? 'Cancelled ${Fmt.date(ticket.cancelledAt!)}. '
                        '${Fmt.money(ticket.refundCents / 100)} refunded to '
                        '${ticket.cardLabel}.'
                  : 'Cancelled ${Fmt.date(ticket.cancelledAt!)} without a '
                        'refund.',
              style: context.text.bodyLarge,
            )
          else
            _Receipt(ticket: ticket),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.movie_outlined),
            title: const Text('About the film'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push<void>(MoviePage(id: movie.id)),
          ),
          if (cinema != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(cinema.name),
              subtitle: Text(cinema.address),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(CinemaPage(id: cinema.id)),
            ),
          const SizedBox(height: 14),
          if (ticket.isUpcoming(now))
            OutlinedButton(
              onPressed: () => _cancel(context, ticket),
              child: const Text('Cancel booking'),
            )
          else if (ticket.isWatched(now))
            FilledButton(
              onPressed: () =>
                  context.push<void>(ReviewFormPage(movieId: movie.id)),
              child: Text(
                office.myReview(movie.id) == null
                    ? 'Write a review'
                    : 'Edit your review',
              ),
            ),
        ],
      ),
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Text(
        [
          for (final e in {...ticket.fares, ...ticket.snacks}.entries)
            '${e.value} x ${e.key}',
        ].join('\n'),
        style: context.text.bodyLarge?.copyWith(height: 1.5),
      ),
      Text(
        'Paid ${Fmt.money(ticket.totalCents / 100)} with ${ticket.cardLabel}',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      Text(
        'Earned ${ticket.pointsEarned} points'
        '${ticket.pointsSpent > 0 ? ', used ${ticket.pointsSpent}' : ''}',
        style: context.text.bodyMedium?.copyWith(color: context.amber),
      ),
    ],
  );
}
