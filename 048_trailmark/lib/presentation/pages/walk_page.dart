import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';
import '../../domain/plan.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/walk_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/elevation_chart.dart';
import '../widgets/topo_map.dart';
import 'hike_page.dart';

/// Follows the active walk on the map.
class WalkPage extends StatelessWidget {
  const WalkPage({super.key});

  Future<void> _finish(BuildContext context, WalkState walk) async {
    final cubit = context.read<WalkCubit>()..pause();
    final trail = walk.trail!;
    if (!walk.isFinished) {
      final confirmed = await context.confirm(
        title: 'End the hike here?',
        message: 'Only the distance you walked is logged.',
        action: 'End hike',
      );
      if (!confirmed) return cubit.resume();
    }
    if (!context.mounted) return;
    if (walk.km < 0.1) {
      cubit.stop();
      context
        ..pop<void>()
        ..toast('Too short to log');
      return;
    }
    final hike = Hike(
      id: newId(),
      trailId: trail.id,
      trailName: trail.name,
      km: (walk.km * 10).round() / 10,
      gain: trail.gainUntil(walk.km).roundToDouble(),
      summit: [
        for (var i = 0; i <= 20; i++) trail.altitudeAt(walk.km * i / 20),
      ].reduce((a, b) => a > b ? a : b),
      minutes: walk.elapsed.inMinutes,
      date: DateTime.now(),
      finished: walk.isFinished,
    );
    final plans = context.read<CollectionCubit<PlannedHike>>();
    final navigator = Navigator.of(context);
    if (!await context.read<CollectionCubit<Hike>>().add(hike)) return;
    if (walk.planId != null) await plans.remove(walk.planId!);
    cubit.stop();
    await navigator.pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => HikePage(hikeId: hike.id, celebrate: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<WalkCubit, WalkState>(
    builder: (context, walk) {
      final trail = walk.trail;
      if (trail == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const EmptyState(
            icon: Icons.hiking_rounded,
            title: 'No active hike',
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text(trail.name)),
        body: Column(
          children: [
            Expanded(
              flex: 6,
              child: TopoMap(trail: trail, km: walk.km),
            ),
            Expanded(
              flex: 7,
              child: _WalkPanel(
                walk: walk,
                trail: trail,
                onFinish: () => _finish(context, walk),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _WalkPanel extends StatelessWidget {
  const _WalkPanel({
    required this.walk,
    required this.trail,
    required this.onFinish,
  });

  final WalkState walk;
  final Trail trail;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final cubit = context.read<WalkCubit>();
    final next = trail.nextWaypoint(walk.km);
    final total = trail.estimate(settings.pace);
    final left = total - walk.elapsed;
    final sunset = daylight(DateTime.now()).sunset;
    final arrival = DateTime.now().add(left.isNegative ? Duration.zero : left);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (label, value) in [
              ('Walked', settings.distance(walk.km)),
              ('Time', Fmt.clock(walk.elapsed)),
              ('Altitude', settings.height(trail.altitudeAt(walk.km))),
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: context.text.headlineSmall),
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
        ElevationChart(trail: trail, km: walk.km, height: 90),
        const SizedBox(height: Gap.sm),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: RowTile(
            leading: IconBadge(
              walk.isFinished
                  ? Icons.flag_rounded
                  : next?.kind.icon ?? Icons.flag_rounded,
              color: next?.kind == WaypointKind.hazard && !walk.isFinished
                  ? const Color(0xFFD97706)
                  : context.colors.primary,
            ),
            title: walk.isFinished
                ? 'You made it'
                : next?.name ?? 'Finish line',
            subtitle: walk.isFinished
                ? 'Save the hike to your log'
                : 'in ${settings.distance((next?.km ?? trail.km) - walk.km)}',
            trailing: walk.isFinished
                ? null
                : Text(
                    'Done ${Fmt.time(arrival)}',
                    style: context.text.labelLarge,
                  ),
          ),
        ),
        if (!walk.isFinished && arrival.isAfter(sunset)) ...[
          const SizedBox(height: Gap.sm),
          Pill(
            'Finishes after sunset at ${Fmt.time(sunset)}',
            icon: Icons.wb_twilight_rounded,
            color: const Color(0xFFD97706),
          ),
        ],
        const SizedBox(height: Gap.lg),
        Row(
          spacing: 10,
          children: [
            if (!walk.isFinished)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: walk.running ? cubit.pause : cubit.resume,
                  icon: Icon(
                    walk.running
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(walk.running ? 'Pause' : 'Resume'),
                ),
              ),
            Expanded(
              child: FilledButton(
                onPressed: onFinish,
                child: Text(walk.isFinished ? 'Save hike' : 'End hike'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
