import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/planet.dart';
import '../widgets/fact_table.dart';
import '../widgets/planet_globe.dart';
import '../sky_context.dart';

/// Two planets side by side at the same scale.
class SizesPage extends StatefulWidget {
  const SizesPage({super.key});

  @override
  State<SizesPage> createState() => _SizesPageState();
}

class _SizesPageState extends State<SizesPage> {
  String _left = 'earth';
  String _right = 'jupiter';

  /// `11.2 times`, or the inverse when [value] is below one.
  static String _times(double value) => value >= 1
      ? '${value.toStringAsFixed(value < 10 ? 1 : 0)} times'
      : '1/${(1 / value).toStringAsFixed(1 / value < 10 ? 1 : 0)}';

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Planet>>();
    final a = cubit.byId(_left);
    final b = cubit.byId(_right);
    final settings = context.settings;
    if (a == null || b == null) return Scaffold(appBar: AppBar());
    final big = max(a.diameterKm, b.diameterKm);
    final volume = pow(b.diameterKm / a.diameterKm, 3).toDouble();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare planets'),
        actions: [
          IconButton(
            tooltip: 'Swap',
            onPressed: () => setState(() {
              final left = _left;
              _left = _right;
              _right = left;
            }),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final unit = box.maxWidth * 0.56;
              return SizedBox(
                height: unit * 1.1,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final p in [a, b])
                      _DiscAt(planet: p, disc: unit * p.diameterKm / big),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          for (final (label, value, onSelected) in [
            ('First', _left, (String v) => _left = v),
            ('Second', _right, (String v) => _right = v),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.text.labelMedium),
                  const SizedBox(height: 6),
                  ChoiceChips<String>(
                    values: [for (final p in cubit.items) p.id],
                    selected: value,
                    labelOf: (id) => cubit.byId(id)?.name ?? id,
                    onSelected: (v) => setState(() => onSelected(v)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            volume >= 1
                ? '${a.name} would fit into ${b.name} ${Fmt.number(volume)} times'
                : '${b.name} would fit into ${a.name} ${Fmt.number(1 / volume)} times',
            style: context.text.titleLarge,
          ),
          const SizedBox(height: 12),
          FactTable([
            (
              'Diameter',
              '${settings.distance(a.diameterKm)} / ${settings.distance(b.diameterKm)}',
            ),
            (
              'Width of ${b.name}',
              '${_times(b.diameterKm / a.diameterKm)} ${a.name}',
            ),
            (
              'Gravity of ${b.name}',
              '${_times(b.gravity / a.gravity)} ${a.name}',
            ),
            (
              'Temperature',
              '${settings.temperature(a.temperature)} / ${settings.temperature(b.temperature)}',
            ),
            ('Moons', '${a.moons} / ${b.moons}'),
          ]),
        ],
      ),
    );
  }
}

/// Planet whose disc, without glow and rings, is [disc] wide.
class _DiscAt extends StatelessWidget {
  const _DiscAt({required this.planet, required this.disc});

  final Planet planet;
  final double disc;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: disc,
    height: disc,
    child: OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: PlanetImage(
        planet: planet,
        size: disc / (planet.hasRings ? 0.62 : 0.84),
      ),
    ),
  );
}
