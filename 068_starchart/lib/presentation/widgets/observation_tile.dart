import 'package:starchart/core/core.dart';

import '../../domain/observation.dart';
import '../../domain/sky.dart';
import '../pages/observation_form_page.dart';
import '../sky_context.dart';
import 'target_art.dart';

class ObservationTile extends StatelessWidget {
  const ObservationTile({
    super.key,
    required this.observation,
    required this.sky,
  });

  final Observation observation;
  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final o = observation;
    final target = sky.target(o.targetId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(
          ObservationFormPage(targetId: o.targetId, observation: o),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (target != null) TargetArt(target: target, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          target?.title ?? 'Unknown object',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                      ),
                      RatingStars(o.rating.toDouble(), size: 14),
                    ],
                  ),
                  Text(
                    '${Fmt.date(o.at)}, ${Fmt.time(o.at)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (o.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      o.notes,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    '${o.siteName}, ${o.instrument.label.toLowerCase()}',
                    style: context.text.labelSmall?.copyWith(
                      color: context.info,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
