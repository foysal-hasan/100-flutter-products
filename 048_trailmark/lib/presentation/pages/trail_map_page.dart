import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/elevation_chart.dart';
import '../widgets/topo_map.dart';

/// Map linked to a draggable elevation profile and the waypoint list.
class TrailMapPage extends StatefulWidget {
  const TrailMapPage({super.key, required this.trail});

  final Trail trail;

  @override
  State<TrailMapPage> createState() => _TrailMapPageState();
}

class _TrailMapPageState extends State<TrailMapPage> {
  late double _km = widget.trail.km * 0.35;

  @override
  Widget build(BuildContext context) {
    final trail = widget.trail;
    final settings = context.watch<SettingsCubit>().state;
    final grade = trail.gradeAt(_km);
    return Scaffold(
      appBar: AppBar(title: Text(trail.name)),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: TopoMap(trail: trail, km: _km),
          ),
          Expanded(
            flex: 6,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (label, value) in [
                      ('Distance', settings.distance(_km)),
                      ('Altitude', settings.height(trail.altitudeAt(_km))),
                      (
                        'Slope',
                        '${grade >= 0 ? '+' : ''}${Fmt.percent(grade)}',
                      ),
                    ])
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value, style: context.text.titleLarge),
                          Text(
                            label,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: Gap.md),
                ElevationChart(
                  trail: trail,
                  km: _km,
                  height: 120,
                  onChanged: (v) => setState(() => _km = v),
                ),
                const SizedBox(height: 4),
                Text(
                  'Drag along the profile to move the marker.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SectionHeader(
                  'Waypoints',
                  padding: EdgeInsets.only(top: 20, bottom: 4),
                ),
                for (final w in trail.waypoints)
                  RowTile(
                    leading: IconBadge(
                      w.kind.icon,
                      color: w.kind == WaypointKind.hazard
                          ? const Color(0xFFD97706)
                          : context.colors.primary,
                    ),
                    title: w.name,
                    subtitle:
                        '${w.kind.label}, '
                        '${settings.height(trail.altitudeAt(w.km))}',
                    trailing: Text(
                      settings.distance(w.km),
                      style: context.text.titleSmall,
                    ),
                    onTap: () => setState(() => _km = w.km),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
