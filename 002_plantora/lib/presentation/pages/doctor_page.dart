import 'package:plantora/core/core.dart';

import '../../domain/doctor.dart';
import '../../domain/garden.dart';
import '../../domain/product.dart';
import '../garden_desk.dart';
import '../widgets/plant_art.dart';
import 'supply_page.dart';

/// Ranks what could be wrong, using the plant's own care log and spot.
class DoctorPage extends StatefulWidget {
  const DoctorPage({super.key, this.plantId});

  final String? plantId;

  @override
  State<DoctorPage> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<DoctorPage> {
  late String? _plantId = widget.plantId;
  Symptom? _symptom;

  @override
  Widget build(BuildContext context) {
    final schedule = watchSchedule(context);
    final garden = context.watch<CollectionCubit<GardenPlant>>();
    final plant = garden.byId(_plantId ?? '');
    final symptom = _symptom;
    final results = plant == null || symptom == null
        ? const <Diagnosis>[]
        : diagnose(
            symptom: symptom,
            plant: plant,
            schedule: schedule,
            now: DateTime.now(),
          );
    return Scaffold(
      appBar: AppBar(title: const Text('Plant doctor')),
      body: garden.items.isEmpty
          ? const EmptyState(
              icon: Icons.healing_outlined,
              title: 'No patients',
              message: 'Add a plant to your garden first.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                const _Title('Who is unwell?'),
                SizedBox(
                  height: 116,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: garden.items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final item = garden.items[index];
                      return _Patient(
                        item,
                        isSelected: item.id == _plantId,
                        onTap: () => setState(() => _plantId = item.id),
                      );
                    },
                  ),
                ),
                const _Title('What do you see?'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final option in Symptom.values)
                        ChoiceChip(
                          label: Text(
                            option.label,
                            style: TextStyle(
                              color: option == symptom
                                  ? context.colors.onPrimary
                                  : context.colors.onSurface,
                            ),
                          ),
                          selected: option == symptom,
                          onSelected: (_) => setState(() => _symptom = option),
                        ),
                    ],
                  ),
                ),
                if (results.isNotEmpty) ...[
                  const _Title('Most likely'),
                  for (final result in results)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                      child: _DiagnosisCard(result),
                    ),
                ] else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: Text(
                      'Pick a plant and a symptom. We compare it with your '
                      'care log, the season and the light in its spot.',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      SectionHeader(text, padding: const EdgeInsets.fromLTRB(20, 20, 20, 12));
}

class _Patient extends StatelessWidget {
  const _Patient(this.plant, {required this.isSelected, required this.onTap});

  final GardenPlant plant;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final species = watchSchedule(context).speciesOf(plant);
    return SizedBox(
      width: 88,
      child: Card(
        color: isSelected
            ? context.colors.primary.withValues(alpha: 0.16)
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            width: isSelected ? 2 : 1,
            color: isSelected
                ? context.colors.primary
                : context.colors.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              spacing: 4,
              children: [
                Expanded(
                  child: species == null
                      ? const Icon(Icons.grass_rounded)
                      : PlantArt(species),
                ),
                Text(
                  plant.nickname,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard(this.result);

  final Diagnosis result;

  @override
  Widget build(BuildContext context) {
    final supply = context.watch<CollectionCubit<Supply>>().byId(
      result.cause.supplyId ?? '',
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  result.cause.title,
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                '${result.likelihood}%',
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          LinearProgressIndicator(
            value: result.likelihood / 100,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: Gap.md),
          Text('${result.evidence}.', style: context.text.titleSmall),
          const SizedBox(height: 4),
          Text(result.cause.advice, style: context.text.bodyMedium),
          if (supply != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () =>
                    context.push<void>(SupplyPage(supplyId: supply.id)),
                child: Text('${supply.name}, ${Fmt.money(supply.price)}'),
              ),
            ),
        ],
      ),
    );
  }
}
