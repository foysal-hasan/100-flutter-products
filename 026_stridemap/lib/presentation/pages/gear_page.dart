import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../widgets/metric.dart';
import '../widgets/route_map.dart';
import '../widgets/run_context.dart';
import '../widgets/shoe_card.dart';
import 'route_page.dart';
import 'shoe_form_page.dart';

class GearPage extends StatefulWidget {
  const GearPage({super.key});

  @override
  State<GearPage> createState() => _GearPageState();
}

class _GearPageState extends State<GearPage> {
  bool _showShoes = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Shoes and routes'),
      actions: [
        if (_showShoes)
          IconButton(
            tooltip: 'Add shoes',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push<void>(const ShoeFormPage()),
          ),
        const SizedBox(width: 6),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Shoes')),
                ButtonSegment(value: false, label: Text('Routes')),
              ],
              selected: {_showShoes},
              onSelectionChanged: (value) =>
                  setState(() => _showShoes = value.first),
            ),
          ),
        ),
        Expanded(child: _showShoes ? const _ShoeList() : const _RouteList()),
      ],
    ),
  );
}

class _ShoeList extends StatelessWidget {
  const _ShoeList();

  @override
  Widget build(BuildContext context) => CollectionView<Shoe>(
    empty: EmptyState(
      icon: Icons.ice_skating_outlined,
      title: 'No shoes yet',
      message: 'Track distance per pair and know when to replace them.',
      actionLabel: 'Add shoes',
      onAction: () => context.push<void>(const ShoeFormPage()),
    ),
    builder: (context, shoes) {
      final active = shoes.where((s) => !s.retired).toList();
      final retired = shoes.where((s) => s.retired).toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          for (final shoe in active)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ShoeCard(shoe: shoe),
            ),
          if (retired.isNotEmpty) const SectionHeader('Retired'),
          for (final shoe in retired)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Opacity(opacity: 0.65, child: ShoeCard(shoe: shoe)),
            ),
        ],
      );
    },
  );
}

class _RouteList extends StatelessWidget {
  const _RouteList();

  @override
  Widget build(BuildContext context) => CollectionView<SavedRoute>(
    empty: const EmptyState(
      icon: Icons.route_outlined,
      title: 'No saved routes',
      message: 'Open a recorded run and choose Save this route.',
    ),
    builder: (context, routes) {
      final unit = context.prefs.unit;
      final runs = context.runs;
      final sorted = [...routes]
        ..sort((a, b) {
          if (a.favorite != b.favorite) return a.favorite ? -1 : 1;
          return a.name.compareTo(b.name);
        });
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final route = sorted[i];
          final count = runs.where((r) => r.routeId == route.id).length;
          return InfoRow(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox.square(
                dimension: 72,
                child: RouteMap(seed: route.seed),
              ),
            ),
            title: route.name,
            subtitle:
                '${unit.distance(route.distanceKm)}, ${route.elevationGain} m climb\n${count == 0
                    ? 'Not run yet'
                    : count == 1
                    ? 'Run once'
                    : 'Run $count times'}',
            trailing: Icon(
              route.favorite ? Icons.star_rounded : Icons.chevron_right_rounded,
              color: route.favorite ? const Color(0xFFF5A524) : null,
            ),
            onTap: () => context.push<void>(RoutePage(routeId: route.id)),
          );
        },
      );
    },
  );
}
