import 'package:skycast/core/core.dart';

import '../../domain/air.dart';
import 'looks.dart';

/// Coloured scale with a marker at [index].
class AirGauge extends StatelessWidget {
  const AirGauge(this.index, {super.key});

  final int index;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final x = (index / 300).clamp(0.0, 1.0) * (box.maxWidth - 18);
      return SizedBox(
        height: 18,
        child: Stack(
          children: [
            Center(
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [for (final band in AirBand.values) airColor(band)],
                    stops: const [0.08, 0.25, 0.42, 0.6, 0.9],
                  ),
                ),
              ),
            ),
            Positioned(
              left: x,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: airColor(AirBand.of(index)),
                    width: 5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
