import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';
import 'beverage_style.dart';
import 'drink_sheet.dart';

/// Logged drink: tap to edit, cross to remove with undo.
class DrinkTile extends StatelessWidget {
  const DrinkTile(this.drink, {super.key});

  final Drink drink;

  Future<void> _edit(BuildContext context) async {
    final drinks = context.read<CollectionCubit<Drink>>();
    final edited = await context.sheet<Drink>(
      (_) => DrinkSheet(initial: drink),
    );
    if (edited != null) await drinks.update(edited);
  }

  void _delete(BuildContext context) {
    final drinks = context.read<CollectionCubit<Drink>>()..remove(drink.id);
    context.undoToast('Drink removed', () => drinks.add(drink));
  }

  @override
  Widget build(BuildContext context) {
    final beverage =
        context.watch<CollectionCubit<Beverage>>().byId(drink.beverageId) ??
        Beverage.unknown;
    final caffeine = beverage.caffeineIn(drink.millilitres);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => _edit(context),
      leading: BeverageBadge(beverage, size: 42),
      title: Text(beverage.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${Fmt.time(drink.at)}${caffeine > 0 ? ' · $caffeine mg caffeine' : ''}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.unit.format(drink.millilitres),
            style: context.text.titleMedium,
          ),
          IconButton(
            tooltip: 'Remove drink',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
