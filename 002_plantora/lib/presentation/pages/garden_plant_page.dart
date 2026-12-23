import 'package:plantora/core/core.dart';

import '../../domain/care_schedule.dart';
import '../../domain/garden.dart';
import '../../domain/plant.dart';
import '../garden_desk.dart';
import '../widgets/growth_card.dart';
import '../widgets/plant_art.dart';
import '../widgets/task_tile.dart';
import 'doctor_page.dart';
import 'garden_plant_form_page.dart';
import 'insights_page.dart';
import 'plant_page.dart';

/// One plant at home: next care, growth and history.
class GardenPlantPage extends StatelessWidget {
  const GardenPlantPage({super.key, required this.plantId});

  final String plantId;

  Future<void> _remove(BuildContext context, GardenPlant plant) async {
    final desk = GardenDesk.of(context);
    context.pop<void>();
    await desk.removePlant(plant);
  }

  @override
  Widget build(BuildContext context) {
    final plant = context.watch<CollectionCubit<GardenPlant>>().byId(plantId);
    final schedule = watchSchedule(context);
    final species = plant == null ? null : schedule.speciesOf(plant);
    if (plant == null || species == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.yard_outlined,
          title: 'This plant left the garden',
        ),
      );
    }
    final space = schedule.spaceOf(plant);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: () =>
                context.push<void>(GardenPlantFormPage(existing: plant)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => context.push<void>(PlantPage(plantId: species.id)),
                child: const Text('About this species'),
              ),
              PopupMenuItem(
                value: () => _remove(context, plant),
                child: const Text('Remove from garden'),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          _Portrait(species),
          const SizedBox(height: Gap.lg),
          Text(plant.nickname, style: context.text.headlineMedium),
          Text(
            [
              species.name,
              if (space != null) space.name.toLowerCase(),
              '${plant.potCm} cm pot',
            ].join(', '),
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Care'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final kind in CareKind.values)
                  if (schedule.dueOn(plant, kind) case final due?)
                    _CareRow(plant, kind, due, schedule.lastDone(plant, kind)),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            _why(schedule, plant, species),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          GrowthSection(plant: plant),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(DoctorPage(plantId: plant.id)),
                  child: const Text('Looks unwell?'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(InsightsPage(plantId: plant.id)),
                  child: const Text('Care log'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _why(CareSchedule schedule, GardenPlant plant, Plant species) {
    final interval = schedule.waterInterval(plant, DateTime.now());
    if (interval == species.waterDays) {
      return 'Water every $interval days in this spot. ${species.tip}';
    }
    return 'Normally every ${species.waterDays} days. Every $interval days '
        'right now, adjusted for season, light and pot.';
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait(this.species);

  final Plant species;

  @override
  Widget build(BuildContext context) => Container(
    height: 240,
    alignment: Alignment.bottomCenter,
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          context.colors.primary.withValues(alpha: 0.06),
          context.colors.primary.withValues(alpha: 0.22),
        ],
      ),
      borderRadius: BorderRadius.circular(32),
    ),
    child: PlantArt(species),
  );
}

class _CareRow extends StatelessWidget {
  const _CareRow(this.plant, this.kind, this.due, this.last);

  final GardenPlant plant;
  final CareKind kind;
  final DateTime due;
  final DateTime? last;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = daysBetween(now, due);
    final color = careColor(kind);
    return ListTile(
      leading: Icon(careIcon(kind), color: color),
      title: Text(
        days <= 14
            ? '${kind.label}, ${dueLabel(days).toLowerCase()}'
            : '${kind.label} ${Fmt.dayMonth(due)}',
        style: context.text.titleSmall?.copyWith(
          color: days < 0 ? lateColor(context) : null,
        ),
      ),
      subtitle: Text(
        last == null
            ? 'Not logged yet'
            : 'Last ${Fmt.dayMonth(last!)}, ${daysBetween(last!, now)} days ago',
      ),
      trailing: TextButton(
        onPressed: () => GardenDesk.of(context).log([plant], kind),
        child: const Text('Done'),
      ),
    );
  }
}
