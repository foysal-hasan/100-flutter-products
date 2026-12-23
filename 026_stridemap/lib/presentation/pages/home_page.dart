import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/race.dart';
import '../../domain/run.dart';
import '../../domain/run_query.dart';
import '../../domain/workout.dart';
import '../cubits/live_run_cubit.dart';
import '../widgets/home_cards.dart';
import '../widgets/route_map.dart';
import '../widgets/run_card.dart';
import '../widgets/run_context.dart';
import 'inbox_page.dart';
import 'run_setup_sheet.dart';
import 'stride_settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select(
      (AccountCubit c) => c.state.user?.name.split(' ').first ?? 'runner',
    );
    final greeting = switch (DateTime.now().hour) {
      < 12 => 'Morning',
      < 18 => 'Afternoon',
      _ => 'Evening',
    };
    return Scaffold(
      appBar: AppBar(
        title: Text('$greeting, $name'),
        actions: [
          IconButton(
            tooltip: 'Activity',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: unreadActivity(context),
              isLabelVisible: unreadActivity(context) > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const StrideSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Run>(builder: (_, runs) => _HomeBody(runs: runs)),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.runs});

  final List<Run> runs;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final workouts = context.workouts;
    final matches = matchWorkouts(workouts, runs);
    final today = workouts
        .where(
          (w) => workoutStatus(w, matches[w.id], now) == WorkoutStatus.today,
        )
        .firstOrNull;
    final race = nextRace(context.races, now);
    final worn = context.shoes
        .where(
          (s) => !s.retired && shoeWear(s, shoeKm(s, runs)) != ShoeWear.fresh,
        )
        .firstOrNull;
    final latest = const RunQuery().apply(runs).firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _StartCard(runs: runs, today: today),
        const SizedBox(height: 14),
        WeekCard(runs: runs),
        if (race != null) ...[
          const SizedBox(height: 14),
          RaceCountdownCard(race: race),
        ],
        if (worn != null) ...[
          const SizedBox(height: 14),
          ShoeAlertCard(shoe: worn, km: shoeKm(worn, runs)),
        ],
        if (latest != null) ...[
          SectionHeader(
            'Latest run',
            actionLabel: 'All runs',
            onAction: () => AppShell.goTo(context, 2),
          ),
          RunCard(run: latest),
        ],
      ],
    );
  }
}

/// Map preview with today's workout or a free run, and the start button.
class _StartCard extends StatefulWidget {
  const _StartCard({required this.runs, required this.today});

  final List<Run> runs;
  final Workout? today;

  @override
  State<_StartCard> createState() => _StartCardState();
}

class _StartCardState extends State<_StartCard> {
  RunSetup? _chosen;

  RunSetup _setup(BuildContext context) {
    final chosen = _chosen;
    if (chosen != null) return chosen;
    final today = widget.today;
    return RunSetup(
      type: today?.type ?? RunType.easy,
      goalKm: today?.distanceKm,
      targetPace: today?.targetPace,
      shoeId: defaultShoe(context.shoes, widget.runs)?.id,
    );
  }

  Future<void> _edit(RunSetup setup) async {
    final next = await context.sheet<RunSetup>(
      (_) => RunSetupSheet(setup: setup),
    );
    if (next != null) setState(() => _chosen = next);
  }

  Future<void> _start(RunSetup setup) async {
    await context.startRun(setup);
    if (mounted) setState(() => _chosen = null);
  }

  @override
  Widget build(BuildContext context) {
    final setup = _setup(context);
    final unit = context.prefs.unit;
    final shoe = context.shoes.where((s) => s.id == setup.shoeId).firstOrNull;
    final details = [
      if (setup.goalKm != null) unit.distance(setup.goalKm!) else 'Open ended',
      if (setup.targetPace != null) unit.pace(setup.targetPace!.toDouble()),
      ?shoe?.name,
    ].join('  ·  ');
    return Card(
      child: Column(
        children: [
          SizedBox(
            height: 210,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RouteMap(seed: setup.route?.seed ?? 47),
                Center(
                  child: SizedBox.square(
                    dimension: 112,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: CircleBorder(
                          side: BorderSide(
                            width: 6,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        elevation: 8,
                        textStyle: context.text.titleLarge,
                      ),
                      onPressed: () => _start(setup),
                      child: const Text('START'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => _edit(setup),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  RunTypeBadge(setup.type),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.today != null && _chosen == null
                              ? "Today's ${setup.type.label.toLowerCase()} run"
                              : setup.route?.name ?? '${setup.type.label} run',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          details,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Change',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
