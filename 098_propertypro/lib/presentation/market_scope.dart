import 'package:propertypro/core/core.dart';

import '../domain/finance.dart';
import '../domain/notices.dart';
import '../domain/offer.dart';
import '../domain/property.dart';
import '../domain/search.dart';
import '../domain/viewing.dart';
import 'cubits/prefs_cubit.dart';

/// The collections joined for the pages. Use [Market.watch] in `build` and
/// [Market.read] in callbacks.
class Market {
  Market._(List<T> Function<T extends Entity>() items, this.prefs, this.myName)
    : homes = items<Property>(),
      agents = items<Agent>(),
      saved = items<SavedHome>(),
      searches = items<SavedSearch>(),
      viewings = items<Viewing>(),
      offers = items<Offer>();

  factory Market.watch(BuildContext context) => Market._(
    <T extends Entity>() => context.watch<CollectionCubit<T>>().items,
    context.watch<PrefsCubit>().state,
    context.watch<AccountCubit>().state.user?.name ?? 'You',
  );

  factory Market.read(BuildContext context) => Market._(
    <T extends Entity>() => context.read<CollectionCubit<T>>().items,
    context.read<PrefsCubit>().state,
    context.read<AccountCubit>().state.user?.name ?? 'You',
  );

  final List<Property> homes;
  final List<Agent> agents;
  final List<SavedHome> saved;
  final List<SavedSearch> searches;
  final List<Viewing> viewings;
  final List<Offer> offers;
  final Prefs prefs;
  final String myName;

  Property? home(String id) => homes.where((h) => h.id == id).firstOrNull;

  Agent? agent(String id) => agents.where((a) => a.id == id).firstOrNull;

  SavedHome? savedHome(String id) => saved.where((s) => s.id == id).firstOrNull;

  String title(String propertyId) =>
      home(propertyId)?.title ?? 'Removed listing';

  /// Interior size in the preferred unit.
  String size(int sqft) => prefs.metric
      ? '${Fmt.number(sqft * 0.092903)} m²'
      : '${Fmt.number(sqft)} sq ft';

  String perSize(double perSqft) => prefs.metric
      ? '${dollars(perSqft / 0.092903)} / m²'
      : '${dollars(perSqft)} / sq ft';

  int get budget => maxHomePrice(prefs.profile);

  MonthlyCost costOf(int price, {int fee = 0}) => MonthlyCost(
    price: price,
    deposit: prefs.profile.savings,
    rate: prefs.profile.rate,
    years: prefs.profile.years,
    fee: fee,
  );

  List<Notice> get notices => buyerNotices(
    homes: homes,
    saved: saved,
    searches: searches,
    offers: offers,
    viewings: viewings,
    now: DateTime.now(),
  );

  int get unseenNotices =>
      notices.where((n) => !prefs.seen.contains(n.id)).length;
}

extension MarketActions on BuildContext {
  void toggleSaved(Property home) {
    final cubit = read<CollectionCubit<SavedHome>>();
    final saved = cubit.byId(home.id);
    if (saved == null) {
      cubit.add(SavedHome(id: home.id, savedAt: DateTime.now()));
      toast('Saved. We will tell you if the price drops.');
    } else {
      removeWithUndo<SavedHome>(saved, 'Removed from saved');
    }
  }

  void toggleCompare(String id) {
    if (!read<PrefsCubit>().toggleCompare(id)) {
      toast('Compare up to ${Prefs.compareLimit} homes');
    }
  }

  void updateWithUndo<T extends Entity>(T next, T previous, String message) {
    final cubit = read<CollectionCubit<T>>()..update(next);
    undoable(message, () => cubit.update(previous));
  }

  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }

  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
