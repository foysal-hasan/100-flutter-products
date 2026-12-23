import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../pages/run_detail_page.dart';
import 'route_map.dart';
import 'run_context.dart';

class RunCard extends StatelessWidget {
  const RunCard({super.key, required this.run});

  final Run run;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(RunDetailPage(runId: run.id)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(
              dimension: 76,
              child: run.isManual
                  ? ColoredBox(
                      color: context.colors.outlineVariant,
                      child: const Icon(Icons.edit_note_rounded, size: 32),
                    )
                  : RouteMap(seed: run.routeSeed),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  run.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Row(
                  spacing: 6,
                  children: [
                    Icon(
                      runTypeIcon(run.type),
                      size: 15,
                      color: runTypeColor(run.type),
                    ),
                    Expanded(
                      child: Text(
                        '${run.type.label}, ${Fmt.weekday(run.startedAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  spacing: 12,
                  children: [
                    for (final value in [
                      unit.distance(run.distanceKm),
                      Fmt.clock(Duration(seconds: run.seconds)),
                      unit.pace(run.paceSeconds),
                    ])
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(value, style: context.text.labelLarge),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
