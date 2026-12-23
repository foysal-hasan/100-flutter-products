import 'package:fuelmate/core/core.dart';

import '../../domain/units.dart';
import '../../domain/vehicle.dart';
import 'fuel_gauge.dart';
import 'vehicle_art.dart';

/// The instrument cluster above a car, used in onboarding and sign-in.
class ClusterArt extends StatelessWidget {
  const ClusterArt({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 330,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FuelGauge(
            per100: 6.4,
            range: 512,
            fullRange: 703,
            odometer: 50620,
            fuel: FuelType.petrol,
            units: UnitSystem.metric,
          ),
          const SizedBox(height: 18),
          VehicleArt(
            kind: BodyStyle.hatchback,
            color: context.colors.primary,
            width: 210,
          ),
        ],
      ),
    ),
  );
}

/// The car alone, for the sign-in page.
class CarArt extends StatelessWidget {
  const CarArt({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: VehicleArt(
      kind: BodyStyle.hatchback,
      color: context.colors.primary,
      width: 200,
    ),
  );
}
