import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/plant.dart';
import '../../domain/space.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/plant_art.dart';
import '../widgets/plant_needs.dart';
import '../widgets/save_button.dart';
import '../widgets/task_tile.dart';
import 'cart_page.dart';
import 'spaces_page.dart';

class PlantPage extends StatefulWidget {
  const PlantPage({super.key, required this.plantId});

  final String plantId;

  @override
  State<PlantPage> createState() => _PlantPageState();
}

class _PlantPageState extends State<PlantPage> {
  PotSize _size = PotSize.small;

  Future<void> _add(Plant plant) async {
    final isAdded = await context.read<CartCubit>().addLine(
      CartLine(
        id: '${plant.id}-${_size.name}',
        productId: plant.id,
        name: plant.name,
        variant: '${_size.label} pot, ${_size.centimetres} cm',
        unitPrice: plant.priceFor(_size),
        isPlant: true,
        potCm: _size.centimetres,
      ),
      stock: plant.stock,
    );
    if (mounted) showAddedToBasket(context, isAdded: isAdded);
  }

  @override
  Widget build(BuildContext context) {
    final plant = context.watch<CollectionCubit<Plant>>().byId(widget.plantId);
    if (plant == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.grass_rounded,
          title: 'We no longer grow this plant',
        ),
      );
    }
    final hasPets = context.watch<PreferencesCubit>().state.hasPets;
    return Scaffold(
      appBar: AppBar(
        actions: [
          SaveButton(productId: plant.id),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Container(
            height: 272,
            alignment: Alignment.bottomCenter,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.13),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(160),
                bottom: Radius.circular(28),
              ),
            ),
            child: PlantArt(plant),
          ),
          const SizedBox(height: Gap.xl),
          Text(plant.name, style: context.text.headlineMedium),
          Text(
            plant.latin,
            style: context.text.titleMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(plant.description, style: context.text.bodyLarge),
          if (hasPets && !plant.petSafe) ...[
            const SizedBox(height: Gap.md),
            const _PetWarning(),
          ],
          const SectionHeader('In your home'),
          _SpaceAdvice(plant),
          const SectionHeader('What it needs'),
          PlantNeeds(plant),
          const SectionHeader('Pot size'),
          SegmentedButton<PotSize>(
            showSelectedIcon: false,
            segments: [
              for (final size in PotSize.values)
                ButtonSegment(
                  value: size,
                  label: Text('${size.centimetres} cm'),
                ),
            ],
            selected: {_size},
            onSelectionChanged: (sizes) => setState(() => _size = sizes.first),
          ),
          if (plant.stock > 0 && plant.stock <= 3) ...[
            const SizedBox(height: Gap.md),
            Text(
              'Only ${plant.stock} left in the greenhouse',
              style: context.text.bodyMedium?.copyWith(
                color: lateColor(context),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: plant.stock == 0 ? null : () => _add(plant),
          child: Text(
            plant.stock == 0
                ? 'Growing, back soon'
                : 'Add to basket, '
                      '${Fmt.money(plant.priceFor(_size), decimals: 0)}',
          ),
        ),
      ),
    );
  }
}

/// Confirms adding to the basket, or explains why nothing was added.
void showAddedToBasket(BuildContext context, {required bool isAdded}) {
  if (!isAdded) {
    context.toast('Your basket already has everything we have in stock');
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: const Text('Added to basket'),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {
            if (context.mounted) context.push<void>(const CartPage());
          },
        ),
      ),
    );
}

class _PetWarning extends StatelessWidget {
  const _PetWarning();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Gap.sm,
    children: [
      Icon(Icons.pets_rounded, size: 20, color: context.colors.error),
      Expanded(
        child: Text(
          'Toxic when chewed. Keep it out of reach of your pets.',
          style: context.text.bodyMedium?.copyWith(color: context.colors.error),
        ),
      ),
    ],
  );
}

class _SpaceAdvice extends StatelessWidget {
  const _SpaceAdvice(this.plant);

  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final matches = SpaceMatch.rank(
      context.watch<CollectionCubit<Space>>().items,
      plant,
    );
    void manage() => context.push<void>(const SpacesPage());
    if (matches.isEmpty) {
      return AppCard(
        onTap: manage,
        child: const Text('Describe your rooms to see where it would thrive.'),
      );
    }
    return AppCard(
      onTap: manage,
      child: Column(
        spacing: Gap.md,
        children: [
          for (final match in matches.take(3))
            Row(
              spacing: Gap.md,
              children: [
                Icon(
                  switch (match.verdict) {
                    MatchVerdict.great =>
                      Icons.sentiment_very_satisfied_rounded,
                    MatchVerdict.fair => Icons.sentiment_neutral_rounded,
                    MatchVerdict.poor =>
                      Icons.sentiment_very_dissatisfied_rounded,
                  },
                  color: switch (match.verdict) {
                    MatchVerdict.great => context.colors.primary,
                    MatchVerdict.fair => const Color(0xFFC98A1B),
                    MatchVerdict.poor => context.colors.onSurfaceVariant,
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(match.space.name, style: context.text.titleSmall),
                      Text(
                        match.reason,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text('${match.score}%', style: context.text.titleSmall),
              ],
            ),
        ],
      ),
    );
  }
}
