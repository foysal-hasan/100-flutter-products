import 'package:skybound/core/core.dart';

import '../../domain/flight.dart';
import '../flyer_context.dart';

/// Departure and arrival joined by a flight path.
class RouteLine extends StatelessWidget {
  const RouteLine(this.flight, {super.key});

  final Flight flight;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Row(
      children: [
        _Stop(code: flight.from, time: clockOf(flight.departs)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Text(durationOf(flight.duration), style: muted),
                const SizedBox(height: 4),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 3,
                      backgroundColor: context.colors.primary,
                    ),
                    const Expanded(child: Divider(thickness: 1.5)),
                    if (flight.stops > 0)
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: context.colors.tertiary,
                      ),
                    Transform.rotate(
                      angle: 1.5708,
                      child: Icon(
                        Icons.flight_rounded,
                        size: 18,
                        color: context.colors.primary,
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 1.5)),
                    CircleAvatar(
                      radius: 3,
                      backgroundColor: context.colors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  flight.stops == 0 ? 'Nonstop' : '1 stop, ${flight.via}',
                  maxLines: 1,
                  style: muted,
                ),
              ],
            ),
          ),
        ),
        _Stop(
          code: flight.to,
          time: '${clockOf(flight.arrives)}${shiftLabel(flight)}',
          isEnd: true,
        ),
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.code, required this.time, this.isEnd = false});

  final String code;
  final String time;
  final bool isEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: isEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      Text(time, style: context.text.titleLarge),
      Text(
        code,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
