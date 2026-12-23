import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import 'bits.dart';
import 'city_map.dart';

const _home = Place(
  id: 'a',
  name: 'Home',
  address: '27 Linden Avenue',
  x: 0.14,
  y: 0.8,
);
const _airport = Place(
  id: 'b',
  name: r'$14.93 to Office',
  address: 'Northgate Tower',
  x: 0.7,
  y: 0.26,
);

class _Frame extends StatelessWidget {
  const _Frame({required this.child}) : height = 220;

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: 320, maxHeight: height),
    child: ClipRRect(borderRadius: BorderRadius.circular(28), child: child),
  );
}

/// A map with a priced route.
class RouteArtwork extends StatelessWidget {
  const RouteArtwork({super.key});

  @override
  Widget build(BuildContext context) =>
      const _Frame(child: CityMap(route: [_home, _airport], car: 0.55));
}

/// A reservation ticket.
class ReservationArtwork extends StatelessWidget {
  const ReservationArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: _Frame(
      child: ColoredBox(
        color: const Color(0xFF111827),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '05:45',
                style: context.text.displayMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
              Text(
                'Tomorrow, Van XL',
                style: context.text.bodyLarge?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 18),
              const Pill(
                'Free cancellation until 04:45',
                icon: Icons.check_circle_rounded,
                color: Color(0xFF4ADE80),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A favourite driver card.
class DriverArtwork extends StatelessWidget {
  const DriverArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: _Frame(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const RowTile(
                leading: Avatar('Ibrahim Noor', size: 56),
                title: 'Ibrahim Noor',
                subtitle: 'Solano Arc, RW 4827',
                trailing: Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFE5484D),
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const RatingStars(5, size: 22),
                  Text('6,240 trips', style: context.text.titleSmall),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
