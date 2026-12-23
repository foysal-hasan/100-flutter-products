import 'package:starchart/core/core.dart';

import '../../domain/night.dart';
import '../../domain/site.dart';
import '../../domain/target.dart';
import '../pages/target_page.dart';
import '../sky_context.dart';
import 'target_art.dart';

/// One line about when and where to look.
String passageLabel(Site site, SkyTarget target, Passage passage) {
  if (passage.neverRises) return 'Never rises here';
  if (!passage.isVisible) return 'Not visible tonight';
  final best = passage.best!;
  final direction = compassName(
    site.look(target.positionAt(best), best).azimuth,
  );
  return 'Best at ${site.clock(best)}, ${passage.bestAltitude.round()} degrees up in the $direction';
}

class TargetTile extends StatelessWidget {
  const TargetTile({
    super.key,
    required this.target,
    required this.site,
    required this.passage,
    this.isSeen = false,
    this.trailing,
  });

  final SkyTarget target;
  final Site site;
  final Passage passage;
  final bool isSeen;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(TargetPage(targetId: target.targetId)),
      child: Row(
        children: [
          TargetArt(target: target, size: 54),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        target.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (isSeen) ...[
                      const SizedBox(width: 6),
                      Tooltip(
                        message: 'In your log',
                        child: Icon(
                          Icons.visibility_rounded,
                          size: 16,
                          color: context.glow,
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  target.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  passageLabel(site, target, passage),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: passage.isVisible
                        ? context.info
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing ??
              Text(
                target.magnitudeAt(DateTime.now()).toStringAsFixed(1),
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
        ],
      ),
    ),
  );
}
