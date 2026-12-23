import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run.dart';
import '../cubits/live_run_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/run_context.dart';

/// Chooses type, route, goal and shoes. Returns the new [RunSetup].
class RunSetupSheet extends StatefulWidget {
  const RunSetupSheet({super.key, required this.setup});

  final RunSetup setup;

  @override
  State<RunSetupSheet> createState() => _RunSetupSheetState();
}

class _RunSetupSheetState extends State<RunSetupSheet> {
  late RunType _type = widget.setup.type;
  late double _goalKm = widget.setup.goalKm ?? 0;
  late SavedRoute? _route = widget.setup.route;
  late String? _shoeId = widget.setup.shoeId;
  late bool _raceGhost = widget.setup.ghost != null;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final routes = context.savedRoutes;
    final route = _route;
    final best = route == null
        ? null
        : routeLeaderboard(route, context.runs).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Set up your run', style: context.text.headlineSmall),
        const FieldLabel('Type'),
        RunTypePicker(
          value: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        const FieldLabel('Route'),
        ChoiceChips<SavedRoute?>(
          values: [null, ...routes],
          selected: _route,
          labelOf: (r) => r?.name ?? 'Free run',
          onSelected: (r) => setState(() {
            _route = r;
            if (r != null) _goalKm = r.distanceKm;
          }),
        ),
        if (best != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Race your best'),
            subtitle: Text(
              '${Fmt.clock(Duration(seconds: best.seconds))} on ${Fmt.dayMonth(best.startedAt)}',
            ),
            value: _raceGhost,
            onChanged: (value) => setState(() => _raceGhost = value),
          ),
        FieldLabel(
          _goalKm == 0
              ? 'No distance goal'
              : 'Distance goal: ${unit.distance(_goalKm)}',
        ),
        Slider(
          value: _goalKm.clamp(0, 42).toDouble(),
          max: 42,
          divisions: 84,
          label: unit.distance(_goalKm),
          onChanged: (value) => setState(() => _goalKm = value),
        ),
        const SizedBox(height: 8),
        ShoeField(
          value: _shoeId,
          onChanged: (id) => setState(() => _shoeId = id),
        ),
        const SizedBox(height: 20),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => context.pop(
            RunSetup(
              type: _type,
              goalKm: _goalKm == 0 ? null : _goalKm,
              targetPace: _type == widget.setup.type
                  ? widget.setup.targetPace
                  : null,
              route: route,
              shoeId: _shoeId,
              ghost: _raceGhost ? best : null,
            ),
          ),
          child: const Text('Use this setup'),
        ),
      ],
    );
  }
}
