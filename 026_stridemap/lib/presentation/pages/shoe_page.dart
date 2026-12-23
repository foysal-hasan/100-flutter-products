import 'package:stridemap/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/run_query.dart';
import '../../domain/run_stats.dart';
import '../widgets/metric.dart';
import '../widgets/run_card.dart';
import '../widgets/run_context.dart';
import '../widgets/shoe_card.dart';
import 'shoe_form_page.dart';

class ShoePage extends StatelessWidget {
  const ShoePage({super.key, required this.shoeId});

  final String shoeId;

  @override
  Widget build(BuildContext context) {
    final shoe = context.shoes.where((s) => s.id == shoeId).firstOrNull;
    if (shoe == null) return const Scaffold();
    final unit = context.prefs.unit;
    final all = context.runs;
    final runs = RunQuery(shoeId: shoe.id).apply(all);
    final km = shoeKm(shoe, all);
    final wear = shoeWear(shoe, km);
    final left = shoe.limitKm - km;
    final recent = totalKm(
      runs.where(
        (r) =>
            DateTime.now().difference(r.startedAt) < const Duration(days: 28),
      ),
    );
    final weeksLeft = recent == 0 ? null : (left / (recent / 4)).ceil();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit shoes',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push<void>(ShoeFormPage(shoe: shoe)),
          ),
          IconButton(
            tooltip: 'Delete shoes',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => context
              ..removeWithUndo<Shoe>(shoe, '${shoe.name} deleted')
              ..pop<void>(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Container(
            height: 180,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Color(shoe.color).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: AspectRatio(
                aspectRatio: 72 / 46,
                child: CustomPaint(painter: ShoePainter(Color(shoe.color))),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(shoe.name, style: context.text.headlineMedium),
          Text(shoe.brand, style: context.text.bodyLarge),
          const SizedBox(height: 18),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MetricGrid(
                  metrics: [
                    Metric(
                      label: 'Used',
                      value: unit.distance(km, decimals: 0),
                    ),
                    Metric(
                      label: left >= 0 ? 'Left' : 'Over limit',
                      value: unit.distance(left.abs(), decimals: 0),
                    ),
                    Metric(label: 'Runs', value: '${runs.length}'),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: (km / shoe.limitKm).clamp(0.0, 1.0),
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  color: wearColor(context, wear),
                ),
                if (!shoe.retired && left > 0 && weeksLeft != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'About $weeksLeft weeks left at your recent mileage',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => context.read<CollectionCubit<Shoe>>().update(
              shoe.copyWith(retired: !shoe.retired),
            ),
            icon: Icon(
              shoe.retired
                  ? Icons.unarchive_outlined
                  : Icons.inventory_2_outlined,
            ),
            label: Text(shoe.retired ? 'Use again' : 'Retire these shoes'),
          ),
          const SectionHeader('Runs in these shoes'),
          if (runs.isEmpty) const Text('None yet.'),
          for (final run in runs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RunCard(run: run),
            ),
        ],
      ),
    );
  }
}
