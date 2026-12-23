import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run.dart';
import '../cubits/live_run_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/metric.dart';
import '../widgets/route_map.dart';
import '../widgets/run_context.dart';
import 'run_detail_page.dart';

const _surfaces = ['Paved', 'Mixed', 'Trail'];

class RoutePage extends StatelessWidget {
  const RoutePage({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context) {
    final route = context.savedRoutes.where((r) => r.id == routeId).firstOrNull;
    if (route == null) return const Scaffold();
    final unit = context.prefs.unit;
    final runs = context.runs;
    final shoes = context.shoes;
    final leaderboard = routeLeaderboard(route, runs);
    final cubit = context.read<CollectionCubit<SavedRoute>>();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: route.favorite ? 'Remove favourite' : 'Add favourite',
            icon: Icon(
              route.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: route.favorite ? const Color(0xFFF5A524) : null,
            ),
            onPressed: () =>
                cubit.update(route.copyWith(favorite: !route.favorite)),
          ),
          IconButton(
            tooltip: 'Edit route',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.sheet<void>((_) => _RouteForm(route: route)),
          ),
          IconButton(
            tooltip: 'Delete route',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => context
              ..removeWithUndo<SavedRoute>(route, 'Route deleted')
              ..pop<void>(),
          ),
        ],
      ),
      bottomNavigationBar: BottomAction(
        label: leaderboard.isEmpty ? 'Run this route' : 'Race your best',
        onPressed: () => context.startRun(
          RunSetup(
            route: route,
            goalKm: route.distanceKm,
            shoeId: defaultShoe(shoes, runs)?.id,
            ghost: leaderboard.firstOrNull,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SizedBox(height: 250, child: RouteMap(seed: route.seed)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(route.name, style: context.text.headlineMedium),
                Text(
                  '${route.area}, ${route.surface.toLowerCase()}',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: MetricGrid(
                    metrics: [
                      Metric(
                        label: 'Distance',
                        value: unit.distance(route.distanceKm),
                      ),
                      Metric(label: 'Climb', value: '${route.elevationGain} m'),
                      Metric(
                        label: 'Times run',
                        value: '${leaderboard.length}',
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Your best times'),
                if (leaderboard.isEmpty)
                  const Text('Run the full route to set a time.'),
                for (final (i, run) in leaderboard.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoRow(
                      leading: CircleAvatar(
                        backgroundColor: i == 0
                            ? const Color(0xFFF5A524)
                            : context.colors.outlineVariant,
                        child: Text(
                          '${i + 1}',
                          style: context.text.titleMedium?.copyWith(
                            color: i == 0 ? Colors.black : null,
                          ),
                        ),
                      ),
                      title: Fmt.clock(Duration(seconds: run.seconds)),
                      subtitle:
                          '${Fmt.date(run.startedAt)}, ${unit.pace(run.paceSeconds)}',
                      trailing: i == 0
                          ? const Text('Best')
                          : Text(
                              '+${run.seconds - leaderboard.first.seconds}s',
                              style: context.text.labelLarge,
                            ),
                      onTap: () =>
                          context.push<void>(RunDetailPage(runId: run.id)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for a name and saves the route of [run], linking the run to it.
Future<void> saveRouteOf(BuildContext context, Run run) => context.sheet<void>(
  (_) => _RouteForm(
    run: run,
    route: SavedRoute(
      id: newId(),
      name: run.title,
      area: 'My routes',
      distanceKm: run.distanceKm,
      elevationGain: run.elevationGain,
      surface: _surfaces.first,
      seed: run.routeSeed,
    ),
  ),
);

class _RouteForm extends StatefulWidget {
  const _RouteForm({required this.route, this.run});

  final SavedRoute route;

  /// Source of a new route; null while editing.
  final Run? run;

  @override
  State<_RouteForm> createState() => _RouteFormState();
}

class _RouteFormState extends State<_RouteForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.route.name);
  late String _surface = widget.route.surface;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final route = widget.route.copyWith(
      name: _name.text.trim(),
      surface: _surface,
    );
    final routes = context.read<CollectionCubit<SavedRoute>>();
    final runs = context.read<CollectionCubit<Run>>();
    final run = widget.run;
    context.pop<void>();
    if (run == null) {
      await routes.update(route);
    } else if (await routes.add(route)) {
      await runs.update(run.onRoute(route.id));
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.run == null ? 'Edit route' : 'Save route',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const FieldLabel('Surface'),
        ChoiceChips<String>(
          values: _surfaces,
          selected: _surface,
          onSelected: (value) => setState(() => _surface = value),
        ),
        const SizedBox(height: 22),
        FilledButton(onPressed: _save, child: const Text('Save route')),
      ],
    ),
  );
}
