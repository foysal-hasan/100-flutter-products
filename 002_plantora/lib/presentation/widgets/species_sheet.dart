import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import 'product_thumb.dart';

/// Searchable species list. Pops with the chosen [Plant].
class SpeciesSheet extends StatefulWidget {
  const SpeciesSheet({super.key});

  @override
  State<SpeciesSheet> createState() => _SpeciesSheetState();
}

class _SpeciesSheetState extends State<SpeciesSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = PlantFilter(
      query: _query,
      sort: PlantSort.name,
    ).apply(context.watch<CollectionCubit<Plant>>().items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Which plant is it?', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        SearchField(
          hint: 'Common or Latin name',
          onChanged: (query) => setState(() => _query = query),
        ),
        const SizedBox(height: Gap.sm),
        if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.all(Gap.xl),
            child: Text('No species found', textAlign: TextAlign.center),
          ),
        for (final plant in results)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ProductThumb(productId: plant.id, size: 48),
            title: Text(plant.name),
            subtitle: Text(plant.latin),
            onTap: () => context.pop(plant),
          ),
      ],
    );
  }
}

/// Selectable card row.
class RadioTileRow extends StatelessWidget {
  const RadioTileRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        spacing: Gap.md,
        children: [
          Icon(
            isSelected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: isSelected
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                Text(
                  subtitle,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
