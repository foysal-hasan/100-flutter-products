import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/pricing.dart';
import '../cubits/trip_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/city_map.dart';
import 'place_picker_page.dart';

/// Edits pickup, up to two stops and the destination of the planned trip.
class RoutePage extends StatefulWidget {
  const RoutePage({super.key});

  @override
  State<RoutePage> createState() => _RoutePageState();
}

class _RoutePageState extends State<RoutePage> {
  late final List<Place> _points = [...context.read<TripCubit>().state.route];

  Future<Place?> _pick(String title, {bool allowCurrent = false}) => context
      .push<Place>(PlacePickerPage(title: title, allowCurrent: allowCurrent));

  Future<void> _change(int i) async {
    final place = await _pick(
      i == 0
          ? 'Pickup'
          : i == _points.length - 1
          ? 'Destination'
          : 'Stop $i',
      allowCurrent: i == 0,
    );
    if (place != null && mounted) setState(() => _points[i] = place);
  }

  Future<void> _addStop() async {
    final place = await _pick('Add a stop');
    if (place != null && mounted) {
      setState(() => _points.insert(_points.length - 1, place));
    }
  }

  /// Consecutive points on the same corner make no sense.
  bool get _valid {
    for (var i = 1; i < _points.length; i++) {
      if (_points[i].sameSpot(_points[i - 1])) return false;
    }
    return true;
  }

  void _save() {
    final trip = context.read<TripCubit>();
    trip.plan(
      pickup: _points.first,
      destination: _points.last,
      stops: _points.sublist(1, _points.length - 1),
      paymentId: trip.state.paymentId,
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your route'),
      actions: [
        IconButton(
          tooltip: 'Reverse route',
          onPressed: () => setState(() {
            final reversed = _points.reversed.toList();
            _points
              ..clear()
              ..addAll(reversed);
          }),
          icon: const Icon(Icons.swap_vert_rounded),
        ),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: FilledButton(
          onPressed: _valid ? _save : null,
          child: Text(_valid ? 'Update route' : 'Two points are the same'),
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(height: 220, child: CityMap(route: [..._points])),
        ),
        const SizedBox(height: Gap.lg),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (final (i, p) in _points.indexed) ...[
                if (i > 0) const Divider(indent: 28),
                RowTile(
                  leading: RouteDot(isStart: i == 0),
                  title: p.name,
                  subtitle: p.address,
                  trailing: i > 0 && i < _points.length - 1
                      ? IconButton(
                          tooltip: 'Remove stop',
                          onPressed: () => setState(() => _points.removeAt(i)),
                          icon: const Icon(Icons.close_rounded),
                        )
                      : const Icon(Icons.edit_outlined, size: 20),
                  onTap: () => _change(i),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        if (_points.length - 2 < TripCubit.maxStops)
          OutlinedButton.icon(
            onPressed: _addStop,
            icon: const Icon(Icons.add_rounded),
            label: Text('Add a stop, ${cents(Fare.stopCents)}'),
          ),
        const SizedBox(height: Gap.md),
        Text(
          '${CityGrid.length(_points).toStringAsFixed(1)} km in total. '
          'Drivers wait up to three minutes at each stop.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
