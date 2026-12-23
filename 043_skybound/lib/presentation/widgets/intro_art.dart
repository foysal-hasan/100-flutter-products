import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import 'globe.dart';

class GlobeArtwork extends StatelessWidget {
  const GlobeArtwork({super.key, this.from = 'DAC', this.to = 'LHR'});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: RouteGlobe(
      from: Airport.of(from),
      to: Airport.of(to),
      progress: 0.55,
    ),
  );
}

/// Onboarding: a month of fares with the cheap days marked.
class FaresArtwork extends StatelessWidget {
  const FaresArtwork({super.key});

  static const _fares = [412, 398, 341, 336, 420, 512, 488, 405, 329, 318, 397];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1E40AF), Color(0xFF0B1B4D)],
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Center(
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dhaka to Tokyo', style: context.text.titleMedium),
            Text(r'Thursday is $94 cheaper', style: context.text.bodyMedium),
            const SizedBox(height: 16),
            BarChart(
              height: 130,
              points: [
                for (final (i, fare) in _fares.indexed)
                  ChartPoint(
                    '${i + 3}',
                    fare.toDouble(),
                    color: fare < 345
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFCBD5E1),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
