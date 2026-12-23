import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';
import 'beverage_style.dart';

/// One-tap logging from the saved cups, two per row.
class QuickCups extends StatelessWidget {
  const QuickCups({super.key, required this.onOther});

  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final cups = context.watch<CollectionCubit<Cup>>().items;
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final cup in cups)
              SizedBox(width: width, child: _CupButton(cup)),
            SizedBox(
              width: cups.length.isEven ? box.maxWidth : width,
              child: cups.length.isEven
                  ? OutlinedButton.icon(
                      onPressed: onOther,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Other drink or amount'),
                    )
                  : AppCard(
                      onTap: onOther,
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        height: 42,
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: context.colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Other drink',
                                style: context.text.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CupButton extends StatelessWidget {
  const _CupButton(this.cup);

  final Cup cup;

  @override
  Widget build(BuildContext context) {
    final beverage =
        context.watch<CollectionCubit<Beverage>>().byId(cup.beverageId) ??
        Beverage.unknown;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.logDrink(
        Drink(
          id: newId(),
          beverageId: cup.beverageId,
          millilitres: cup.millilitres,
          at: DateTime.now(),
        ),
        cup.name,
      ),
      child: Row(
        children: [
          BeverageBadge(beverage, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cup.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '+${context.unit.format(cup.millilitres)}',
                  maxLines: 1,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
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
