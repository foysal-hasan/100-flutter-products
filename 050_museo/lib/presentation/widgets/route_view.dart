import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import 'floor_plan.dart';

/// Plans of every floor on the route followed by written steps.
class RouteView extends StatelessWidget {
  const RouteView({super.key, required this.route, required this.building});

  final WalkRoute route;
  final Building building;

  @override
  Widget build(BuildContext context) {
    final floors = <int>{for (final r in route.rooms) r.floor}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${route.minutes} min, ${route.metres.round()} m',
          style: context.text.headlineSmall,
        ),
        for (final floor in floors) ...[
          const SizedBox(height: Gap.lg),
          Text(floorName(floor), style: context.text.titleSmall),
          const SizedBox(height: Gap.sm),
          FloorPlan(
            rooms: building.floor(floor),
            route: route,
            selected: route.rooms.last.id,
          ),
        ],
        const SizedBox(height: Gap.lg),
        for (final (i, step) in route.steps.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.colors.tertiary.withValues(alpha: 0.2),
                  ),
                  child: Text('${i + 1}', style: context.text.labelLarge),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(step, style: context.text.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
