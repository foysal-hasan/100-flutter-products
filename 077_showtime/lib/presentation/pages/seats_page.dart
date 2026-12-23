import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/booking_cubit.dart';
import '../cubits/viewer_prefs.dart';
import '../widgets/office_view.dart';
import '../widgets/seat_grid.dart';
import 'order_page.dart';

class SeatsPage extends StatelessWidget {
  const SeatsPage({super.key});

  void _pickBest(BuildContext context, SeatMap map, int count) {
    final seats = map.best(count, context.read<ViewerPrefsCubit>().state.seats);
    if (seats.isEmpty) {
      context.toast('No row has $count seats together');
    } else {
      context.read<BookingCubit>().selectSeats(seats);
    }
  }

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final state = context.watch<BookingCubit>().state;
    final screening = state.screening;
    final map = office.seatMap(screening);
    final stranded = map.strandedBy(state.seats);
    final clash = office.clashWith(screening, DateTime.now());
    return Scaffold(
      appBar: AppBar(title: Text(state.movie.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          Text(
            '${office.cinema(screening.cinemaId)?.name}, screen '
            '${screening.screen}\n${Fmt.weekday(screening.startsAt)} at '
            '${Fmt.time(screening.startsAt)}, ${screening.format.label}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SeatGrid(
            map: map,
            selected: state.seats,
            onTap: (seat) {
              if (!context.read<BookingCubit>().toggleSeat(seat)) {
                context.toast('You can book up to ${SeatMap.maxSeats} seats');
              }
            },
          ),
          const SizedBox(height: 16),
          const _Legend(),
          const SizedBox(height: 18),
          Text('Pick the best seats for', style: context.text.titleSmall),
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              for (final count in [1, 2, 3, 4, 5])
                Expanded(
                  child: OutlinedButton(
                    key: ValueKey('best_$count'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => _pickBest(context, map, count),
                    child: Text('$count'),
                  ),
                ),
            ],
          ),
          if (stranded != null)
            _Notice(
              icon: Icons.info_outline_rounded,
              text:
                  'Seat $stranded would be left on its own. Moving one seat '
                  'over helps the next person.',
            ),
          if (clash != null)
            _Notice(
              icon: Icons.schedule_rounded,
              text:
                  'This overlaps your ${office.movie(clash.movieId)?.title} '
                  'booking at ${Fmt.time(clash.startsAt)}.',
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton(
            onPressed: state.seats.isEmpty
                ? null
                : () => context.push<void>(
                    BlocProvider<BookingCubit>.value(
                      value: context.read<BookingCubit>(),
                      child: const OrderPage(),
                    ),
                  ),
            child: Text(
              state.seats.isEmpty
                  ? 'Select seats'
                  : 'Continue with ${sortSeats(state.seats).join(', ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: context.amber),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 16,
    runSpacing: 6,
    children: [
      _Key(color: context.colors.primary, label: 'Standard'),
      _Key(
        color: context.amber,
        label: 'Premium +${Fmt.money(Pricing.premiumCents / 100, decimals: 0)}',
      ),
      _Key(color: context.colors.outlineVariant, label: 'Taken'),
      const _Key(icon: Icons.accessible_rounded, label: 'Wheelchair'),
    ],
  );
}

class _Key extends StatelessWidget {
  const _Key({required this.label, this.color, this.icon});

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null)
        Icon(icon, size: 16)
      else
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      const SizedBox(width: 6),
      Text(label, style: context.text.bodySmall),
    ],
  );
}
