import 'package:starchart/core/core.dart';

import '../../domain/events.dart';
import '../../domain/site.dart';
import '../pages/shower_page.dart';
import '../pages/target_page.dart';

class EventTile extends StatelessWidget {
  const EventTile({super.key, required this.event, required this.site});

  final SkyEvent event;
  final Site site;

  static IconData iconOf(EventKind kind) => switch (kind) {
    EventKind.meteors => Icons.auto_awesome_rounded,
    EventKind.eclipse => Icons.contrast_rounded,
    EventKind.moon => Icons.nightlight_rounded,
    EventKind.planet => Icons.public_rounded,
    EventKind.season => Icons.wb_twilight_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final target = event.targetId;
    final date =
        event.kind == EventKind.eclipse || event.kind == EventKind.meteors
        ? event.at
        : site.local(event.at);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: target == null
            ? null
            : () => context.push<void>(
                event.kind == EventKind.meteors
                    ? ShowerPage(showerId: target, peak: event.at)
                    : TargetPage(targetId: target),
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  Text('${date.day}', style: context.text.headlineSmall),
                  Text(
                    Fmt.pattern('MMM', date),
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    event.body,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(iconOf(event.kind), size: 20, color: context.colors.tertiary),
          ],
        ),
      ),
    );
  }
}
