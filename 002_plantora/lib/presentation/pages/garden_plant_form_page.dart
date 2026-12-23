import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/garden.dart';
import '../../domain/order.dart';
import '../../domain/plant.dart';
import '../../domain/space.dart';
import '../garden_desk.dart';
import '../widgets/plant_art.dart';
import '../widgets/species_sheet.dart';

/// Adds a plant to the garden, optionally from a delivered order line, or
/// edits [existing].
class GardenPlantFormPage extends StatefulWidget {
  const GardenPlantFormPage({super.key, this.existing, this.order, this.line});

  final GardenPlant? existing;
  final Order? order;
  final CartLine? line;

  @override
  State<GardenPlantFormPage> createState() => _GardenPlantFormPageState();
}

class _GardenPlantFormPageState extends State<GardenPlantFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.nickname);
  late String? _speciesId =
      widget.existing?.speciesId ?? widget.line?.productId;
  late String? _spaceId = widget.existing?.spaceId;
  late int _potCm = widget.existing?.potCm ?? widget.line?.potCm ?? 12;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickSpecies() async {
    final plant = await context.sheet<Plant>((_) => const SpeciesSheet());
    if (plant != null && mounted) setState(() => _speciesId = plant.id);
  }

  Future<void> _save() async {
    final speciesId = _speciesId;
    if (!_form.currentState!.validate() || speciesId == null) return;
    final garden = context.read<CollectionCubit<GardenPlant>>();
    final desk = GardenDesk.of(context);
    final existing = widget.existing;
    final plant = GardenPlant(
      id: existing?.id ?? newId(),
      speciesId: speciesId,
      nickname: _name.text.trim(),
      potCm: _potCm,
      acquiredAt: existing?.acquiredAt ?? DateTime.now(),
      spaceId: _spaceId,
      snoozedUntil: existing?.snoozedUntil ?? const {},
    );
    final isSaved = existing == null
        ? await garden.add(plant)
        : await garden.update(plant);
    if (!isSaved) return;
    if (widget.order != null && widget.line != null) {
      await desk.markPlanted(widget.order!, widget.line!);
    }
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast(
        existing == null
            ? '${plant.nickname} is in your garden'
            : 'Changes saved',
      );
  }

  @override
  Widget build(BuildContext context) {
    final species = context.watch<CollectionCubit<Plant>>().byId(
      _speciesId ?? '',
    );
    final spaces = context.watch<CollectionCubit<Space>>().items;
    final matches = species == null
        ? const <SpaceMatch>[]
        : SpaceMatch.rank(spaces, species);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add a plant' : 'Edit plant'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            AppCard(
              onTap: _pickSpecies,
              child: Row(
                spacing: Gap.lg,
                children: [
                  SizedBox(
                    width: 64,
                    height: 84,
                    child: species == null
                        ? Icon(
                            Icons.search_rounded,
                            size: 32,
                            color: context.colors.primary,
                          )
                        : PlantArt(species),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          species?.name ?? 'Choose the species',
                          style: context.text.titleMedium,
                        ),
                        Text(
                          species?.latin ?? 'It sets the care schedule',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              key: const ValueKey('nickname'),
              controller: _name,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nickname'),
            ),
            SectionHeader('Pot, $_potCm cm wide'),
            Slider(
              value: _potCm.toDouble(),
              min: 6,
              max: 40,
              divisions: 34,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              onChanged: (value) => setState(() => _potCm = value.round()),
            ),
            const SectionHeader('Where does it live?'),
            if (spaces.isEmpty)
              const Text('Add spaces from the garden page to get advice.'),
            if (species == null && spaces.isNotEmpty)
              const Text('Choose a species to see which spots suit it.'),
            for (final match in matches)
              RadioTileRow(
                title: match.space.name,
                subtitle: '${match.verdict.label}. ${match.reason}.',
                isSelected: match.space.id == _spaceId,
                onTap: () => setState(() => _spaceId = match.space.id),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: species == null ? null : _save,
          child: Text(
            species == null
                ? 'Choose a species first'
                : widget.existing == null
                ? 'Add to garden'
                : 'Save changes',
          ),
        ),
      ),
    );
  }
}
