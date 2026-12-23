import 'package:vaultbank/core/core.dart';

import '../domain/account.dart';
import '../domain/bank.dart';
import '../domain/bank_card.dart';
import '../domain/notice.dart';
import '../domain/payment.dart';
import '../domain/schedule.dart';
import '../domain/transaction.dart';
import 'cubits/preferences_cubit.dart';

extension BankContext on BuildContext {
  /// All products, rebuilding the caller when any of them changes.
  Bank watchBank() => Bank(
    accounts: watch<CollectionCubit<Account>>().items,
    cards: watch<CollectionCubit<BankCard>>().items,
    transactions: watch<CollectionCubit<BankTransaction>>().items,
    payees: watch<CollectionCubit<Payee>>().items,
    vaults: watch<CollectionCubit<Vault>>().items,
    scheduled: watch<CollectionCubit<ScheduledPayment>>().items,
    disputes: watch<CollectionCubit<Dispute>>().items,
  );

  Bank readBank() => Bank(
    accounts: read<CollectionCubit<Account>>().items,
    cards: read<CollectionCubit<BankCard>>().items,
    transactions: read<CollectionCubit<BankTransaction>>().items,
    payees: read<CollectionCubit<Payee>>().items,
    vaults: read<CollectionCubit<Vault>>().items,
    scheduled: read<CollectionCubit<ScheduledPayment>>().items,
    disputes: read<CollectionCubit<Dispute>>().items,
  );

  Preferences watchPreferences() => watch<PreferencesCubit>().state;

  List<Notice> watchNotices() => buildNotices(
    watchBank(),
    now: DateTime.now(),
    largePayment: watchPreferences().largePayment,
  );

  /// Snack bar offering to revert the last action. Survives closing the page.
  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}

extension PreferencesContext on BuildContext {
  Preferences readPreferences() => read<PreferencesCubit>().state;
}
