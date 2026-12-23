import 'package:railmate/core/core.dart';

import '../../domain/network.dart';
import '../rail_context.dart';

/// Vertical line with its stops. [position] marks the train: 2.5 is halfway
/// between the third and fourth stop.
class StopsTimeline extends StatelessWidget {
  const StopsTimeline({
    super.key,
    required this.stops,
    required this.color,
    this.delay = 0,
    this.position,
    this.onSelected,
  });

  final List<Stop> stops;
  final Color color;
  final int delay;
  final double? position;
  final ValueChanged<String>? onSelected;

  static const _rowHeight = 58.0;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.onSurfaceVariant;
    return Stack(
      children: [
        Column(
          children: [
            for (final (i, stop) in stops.indexed)
              InkWell(
                onTap: onSelected == null
                    ? null
                    : () => onSelected!(stop.stationId),
                child: SizedBox(
                  height: _rowHeight,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 52,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clockOf(stop.minutes),
                              style: delay > 0
                                  ? context.text.bodySmall?.copyWith(
                                      color: muted,
                                      decoration: TextDecoration.lineThrough,
                                    )
                                  : context.text.titleSmall,
                            ),
                            if (delay > 0)
                              Text(
                                clockOf(stop.minutes + delay),
                                style: context.text.titleSmall?.copyWith(
                                  color: const Color(0xFFD97706),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 24,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: i == 0 ? _rowHeight / 2 : 0,
                              bottom: i == stops.length - 1
                                  ? _rowHeight / 2
                                  : 0,
                              child: Container(width: 4, color: color),
                            ),
                            CircleAvatar(
                              radius: i == 0 || i == stops.length - 1 ? 8 : 6,
                              backgroundColor: color,
                              child: CircleAvatar(
                                radius: i == 0 || i == stops.length - 1 ? 4 : 3,
                                backgroundColor: context.colors.surface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.stationName(stop.stationId),
                          style: i == 0 || i == stops.length - 1
                              ? context.text.titleSmall
                              : context.text.bodyLarge,
                        ),
                      ),
                      Text(
                        'Plat. ${stop.platform}',
                        style: context.text.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (position != null)
          Positioned(
            left: 52,
            top: position! * _rowHeight + _rowHeight / 2 - 13,
            child: Container(
              width: 24,
              height: 26,
              decoration: BoxDecoration(
                color: context.colors.onSurface,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                Icons.train_rounded,
                size: 17,
                color: context.colors.surface,
              ),
            ),
          ),
      ],
    );
  }
}
