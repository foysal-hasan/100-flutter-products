import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';
import 'care_context.dart';
import 'portrait.dart';

/// Grid of illustrated doctors.
class DoctorsArt extends StatelessWidget {
  const DoctorsArt({super.key, this.columns = 3, this.rows = 4});

  final int columns;
  final int rows;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Column(
      spacing: 12,
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(
            child: Row(
              spacing: 12,
              children: [
                for (var col = 0; col < columns; col++)
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: FittedBox(
                        fit: BoxFit.cover,
                        clipBehavior: Clip.hardEdge,
                        child: SizedBox.square(
                          dimension: 100,
                          child: CustomPaint(
                            painter: PortraitPainter(
                              seed: row * columns + col,
                              accent: specialtyColor(
                                Specialty.values[(row * columns + col) %
                                    Specialty.values.length],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
