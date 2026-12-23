import 'package:museo/core/core.dart';

import '../../domain/visit.dart';
import '../pages/events_page.dart';

class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event});

  final MuseumEvent event;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(EventPage(eventId: event.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 54,
            child: Column(
              children: [
                Text(
                  '${event.start.day}',
                  style: context.text.headlineSmall?.copyWith(
                    color: context.colors.primary,
                    height: 1.1,
                  ),
                ),
                Text(
                  Fmt.pattern('MMM', event.start),
                  style: context.text.labelMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${event.kind}, ${Fmt.time(event.start)}, ${event.place}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (event.going)
            const Pill('Going', icon: Icons.check_rounded)
          else if (event.left == 0)
            Pill('Full', color: context.colors.onSurfaceVariant)
          else if (event.left <= 5)
            Pill('${event.left} left', color: const Color(0xFFB45309)),
        ],
      ),
    ),
  );
}
