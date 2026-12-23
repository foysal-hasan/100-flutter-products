import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/route_view.dart';

/// Directions between two rooms.
class RoomRoutePage extends StatefulWidget {
  const RoomRoutePage({super.key, required this.toRoom, this.fromRoom});

  final String toRoom;
  final String? fromRoom;

  @override
  State<RoomRoutePage> createState() => _RoomRoutePageState();
}

class _RoomRoutePageState extends State<RoomRoutePage> {
  late String _from = widget.fromRoom ?? 'hall';
  late String _to = widget.toRoom;

  Widget _picker(
    List<Room> rooms,
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) => DropdownButtonFormField<String>(
    key: ValueKey('$label$value'),
    isExpanded: true,
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final r in rooms)
        if (r.kind != RoomKind.stairs && r.kind != RoomKind.lift)
          DropdownMenuItem(value: r.id, child: Text(r.name)),
    ],
    onChanged: (v) => setState(() => onChanged(v!)),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Directions'),
      actions: [
        IconButton(
          tooltip: 'Reverse',
          onPressed: () => setState(() {
            final previous = _from;
            _from = _to;
            _to = previous;
          }),
          icon: const Icon(Icons.swap_vert_rounded),
        ),
      ],
    ),
    body: CollectionView<Room>(
      builder: (context, rooms) {
        final settings = context.watch<SettingsCubit>();
        final stepFree = settings.state.stepFree;
        final building = Building(rooms);
        final route = building.route(_from, _to, stepFree: stepFree);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            _picker(rooms, 'You are in', _from, (v) => _from = v),
            const SizedBox(height: Gap.md),
            _picker(rooms, 'Going to', _to, (v) => _to = v),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Step-free route'),
              value: stepFree,
              onChanged: (v) =>
                  settings.change(settings.state.copyWith(stepFree: v)),
            ),
            const SizedBox(height: Gap.sm),
            if (_from == _to)
              Text('You are already here.', style: context.text.titleLarge)
            else if (route == null)
              const Text('There is no way between these rooms.')
            else
              RouteView(route: route, building: building),
          ],
        );
      },
    ),
  );
}
