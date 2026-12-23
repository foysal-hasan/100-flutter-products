import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/ride.dart';
import '../pages/receipt_page.dart';
import '../pages/reservation_page.dart';
import 'bits.dart';

/// A past trip in a list, opening its receipt.
class RideRow extends StatelessWidget {
  const RideRow({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) => RowTile(
    leading: IconBadge(
      ride.isCompleted ? rideIcon(ride.type) : Icons.block_rounded,
    ),
    title: ride.destination.name,
    subtitle: '${Fmt.weekday(ride.date)}, ${Fmt.time(ride.date)}',
    trailing: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(cents(ride.total), style: context.text.titleMedium),
        const SizedBox(height: 3),
        if (!ride.isCompleted)
          Text('Cancelled', style: context.text.bodySmall)
        else if (ride.needsRating && ride.canRate(DateTime.now()))
          Text(
            'Rate trip',
            style: context.text.labelMedium?.copyWith(
              color: const Color(0xFF15803D),
              fontWeight: FontWeight.w700,
            ),
          )
        else if (ride.business)
          Text(
            'Business',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          )
        else if (ride.rating > 0)
          RatingStars(ride.rating.toDouble(), size: 13),
      ],
    ),
    onTap: () => context.push<void>(ReceiptPage(rideId: ride.id)),
  );
}

class ReservationCard extends StatelessWidget {
  const ReservationCard({super.key, required this.item});

  final Reservation item;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.push<void>(ReservationPage(id: item.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Fmt.time(item.at), style: context.text.headlineSmall),
                  Text(
                    Fmt.pattern('EEEE, d MMMM', item.at),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconBadge(rideIcon(item.type)),
          ],
        ),
        const SizedBox(height: Gap.lg),
        RouteSummary(
          points: [item.pickup, item.destination],
          showAddress: false,
        ),
        const Divider(height: 28),
        Row(
          children: [
            Expanded(
              child: Text(item.type.label, style: context.text.titleSmall),
            ),
            Text(cents(item.fare.total), style: context.text.titleMedium),
          ],
        ),
      ],
    ),
  );
}
