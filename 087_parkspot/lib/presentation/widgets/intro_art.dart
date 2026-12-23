import 'package:parkspot/core/core.dart';

import '../../data/seed_lots.dart';
import '../../domain/lot.dart';
import 'lot_map.dart';

/// A tilted slice of the bay plan with the driver's car in place.
class BayArt extends StatelessWidget {
  const BayArt({super.key, this.height = 300});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: FittedBox(
      child: Transform.rotate(
        angle: -0.05,
        child: Container(
          width: 330,
          height: LotMap.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: LotMap(
            lot: seedLots.firstWhere((ParkingLot lot) => lot.id == 'harbor'),
            mine: 9,
            selected: 16,
          ),
        ),
      ),
    ),
  );
}
