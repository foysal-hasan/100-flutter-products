import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../../domain/matching.dart';
import '../cubits/preferences_cubit.dart';

/// Scores of a gadget within its category; chosen priorities stand out.
class TraitBars extends StatelessWidget {
  const TraitBars(this.gadget, {super.key});

  final Gadget gadget;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Gadget>>().items;
    final priorities = context.watch<PreferencesCubit>().state.priorities;
    final scores = traitScores(gadget, all);
    final match = matchScore(gadget, all, priorities);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.md,
        children: [
          if (match != null)
            Text('$match% match for you', style: context.text.titleMedium),
          for (final MapEntry(key: trait, value: score) in scores.entries)
            Semantics(
              label: '${trait.label}: $score of 100',
              child: Row(
                spacing: Gap.md,
                children: [
                  SizedBox(
                    width: 124,
                    child: Text(
                      trait.label,
                      style: context.text.bodyMedium?.copyWith(
                        fontWeight: priorities.contains(trait)
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (score / 100).clamp(0.02, 1),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(2),
                      color: priorities.contains(trait)
                          ? context.colors.primary
                          : context.colors.onSurfaceVariant,
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text(
                      '$score',
                      textAlign: TextAlign.end,
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
