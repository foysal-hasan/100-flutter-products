import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/matching.dart';
import '../cubits/preferences_cubit.dart';

class Refinement extends Equatable {
  const Refinement({this.sort = GadgetSort.match, this.maxPrice});

  static const ceiling = 2500.0;

  final GadgetSort sort;
  final double? maxPrice;

  @override
  List<Object?> get props => [sort, maxPrice];
}

/// Priorities, sorting and price limit. Priorities are saved for next time;
/// the rest pops as a [Refinement].
class RefineSheet extends StatefulWidget {
  const RefineSheet({super.key, required this.initial});

  final Refinement initial;

  @override
  State<RefineSheet> createState() => _RefineSheetState();
}

class _RefineSheetState extends State<RefineSheet> {
  late GadgetSort _sort = widget.initial.sort;
  late double _maxPrice = widget.initial.maxPrice ?? Refinement.ceiling;

  @override
  Widget build(BuildContext context) {
    final priorities = context.watch<PreferencesCubit>().state.priorities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('What matters most?', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'These count three times in the match score.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final trait in Trait.values)
              FilterChip(
                label: Text(
                  trait.label,
                  style: TextStyle(
                    color: priorities.contains(trait)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: priorities.contains(trait),
                onSelected: (isOn) =>
                    context.read<PreferencesCubit>().setPriorities(
                      isOn
                          ? {...priorities, trait}
                          : priorities.where((t) => t != trait).toSet(),
                    ),
              ),
          ],
        ),
        const SectionHeader('Sort by'),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final sort in GadgetSort.values)
              ChoiceChip(
                label: Text(
                  sort.label,
                  style: TextStyle(
                    color: sort == _sort
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: sort == _sort,
                onSelected: (_) => setState(() => _sort = sort),
              ),
          ],
        ),
        SectionHeader(
          _maxPrice == Refinement.ceiling
              ? 'Any price'
              : 'Up to ${Fmt.money(_maxPrice, decimals: 0)}',
        ),
        Slider(
          value: _maxPrice,
          min: 100,
          max: Refinement.ceiling,
          divisions: 24,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          onChanged: (value) => setState(() => _maxPrice = value),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: () => context.pop(
            Refinement(
              sort: _sort,
              maxPrice: _maxPrice == Refinement.ceiling ? null : _maxPrice,
            ),
          ),
          child: const Text('Show devices'),
        ),
      ],
    );
  }
}
