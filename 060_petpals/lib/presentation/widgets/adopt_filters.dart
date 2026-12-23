import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';

/// Filter sheet. Pops with the new filter and sort order.
class AdoptFilters extends StatefulWidget {
  const AdoptFilters({super.key, required this.filter, required this.sort});

  final PetFilter filter;
  final PetSort sort;

  @override
  State<AdoptFilters> createState() => _AdoptFiltersState();
}

class _AdoptFiltersState extends State<AdoptFilters> {
  late PetFilter _filter = widget.filter;
  late PetSort _sort = widget.sort;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text('Filters', style: context.text.titleLarge)),
          TextButton(
            onPressed: () => context.pop((
              PetFilter(
                species: _filter.species,
                text: _filter.text,
                favouritesOnly: _filter.favouritesOnly,
              ),
              _sort,
            )),
            child: const Text('Reset'),
          ),
        ],
      ),
      const SizedBox(height: Gap.sm),
      Text('Sort by', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<PetSort>(
        values: PetSort.values,
        selected: _sort,
        labelOf: (s) => s.label,
        onSelected: (s) => setState(() => _sort = s),
      ),
      const SizedBox(height: Gap.lg),
      Text('Size', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<PetSize?>(
        values: const [null, ...PetSize.values],
        selected: _filter.size,
        labelOf: (s) => s?.label ?? 'Any',
        onSelected: (s) =>
            setState(() => _filter = _filter.copyWith(size: () => s)),
      ),
      const SizedBox(height: Gap.lg),
      Text('Energy', style: context.text.labelLarge),
      const SizedBox(height: Gap.sm),
      ChoiceChips<Energy?>(
        values: const [null, ...Energy.values],
        selected: _filter.energy,
        labelOf: (e) => e?.label ?? 'Any',
        onSelected: (e) =>
            setState(() => _filter = _filter.copyWith(energy: () => e)),
      ),
      const SizedBox(height: Gap.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Good with children'),
        value: _filter.kidsOnly,
        onChanged: (on) =>
            setState(() => _filter = _filter.copyWith(kidsOnly: on)),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Seniors, seven years and up'),
        value: _filter.seniorsOnly,
        onChanged: (on) =>
            setState(() => _filter = _filter.copyWith(seniorsOnly: on)),
      ),
      const SizedBox(height: Gap.md),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: () => context.pop((_filter, _sort)),
          child: const Text('Show pets'),
        ),
      ),
    ],
  );
}
