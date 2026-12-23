import 'package:parcelo/core/core.dart';

import '../../domain/shipment.dart';

/// Tracking events, newest first.
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.events, required this.color});

  final List<TrackingEvent> events;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, event) in events.reversed.indexed)
        _TimelineRow(
          event: event,
          color: i == 0 ? color : context.colors.outline,
          isLatest: i == 0,
          isLast: i == events.length - 1,
        ),
    ],
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.color,
    required this.isLatest,
    required this.isLast,
  });

  final TrackingEvent event;
  final Color color;
  final bool isLatest;
  final bool isLast;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 22,
          child: Column(
            children: [
              const SizedBox(height: 3),
              Container(
                width: isLatest ? 18 : 12,
                height: isLatest ? 18 : 12,
                decoration: BoxDecoration(
                  color: isLatest ? color : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.only(top: 3),
                    color: context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.status.label, style: context.text.titleSmall),
                Text(
                  [
                    event.place,
                    if (event.detail.isNotEmpty) event.detail,
                  ].join('. '),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${Fmt.dayMonth(event.time)}\n${Fmt.time(event.time)}',
          textAlign: TextAlign.end,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
