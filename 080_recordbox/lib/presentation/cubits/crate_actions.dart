import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import 'crate_prefs.dart';

extension CrateContext on BuildContext {
  /// Teal for gains and good news, lightened on dark backgrounds.
  Color get positive => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFF4FD1C0)
      : colors.tertiary;

  /// Rebuilds the caller whenever any joined collection changes.
  Crate watchCrate() => Crate(
    records: watch<CollectionCubit<VinylRecord>>().items,
    shelves: watch<CollectionCubit<Shelf>>().items,
    spins: watch<CollectionCubit<Spin>>().items,
    loans: watch<CollectionCubit<Loan>>().items,
    wants: watch<CollectionCubit<Want>>().items,
    listings: watch<CollectionCubit<Listing>>().items,
    sales: watch<CollectionCubit<Sale>>().items,
    styli: watch<CollectionCubit<Stylus>>().items,
  );

  /// Formats [cents] in the preferred currency; whole amounts when [short].
  String money(int cents, {bool short = false}) => Fmt.money(
    cents / 100,
    symbol: watch<CratePrefsCubit>().state.symbol,
    decimals: short ? 0 : 2,
  );

  void markReturned(Loan loan) {
    final loans = read<CollectionCubit<Loan>>()
      ..update(loan.copyWith(returnedAt: DateTime.now));
    undoable('Back in the crate', () => loans.update(loan));
  }

  void markCleaned(VinylRecord record) {
    final records = read<CollectionCubit<VinylRecord>>()
      ..update(record.copyWith(cleanedAt: DateTime.now()));
    undoable('Marked as cleaned', () => records.update(record));
  }

  /// Snack bar with an Undo action.
  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
