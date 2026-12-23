import 'package:splitly/core/core.dart';

import '../domain/group.dart';
import '../domain/people.dart';
import '../domain/tab_book.dart';
import 'cubits/preferences_cubit.dart';

extension BookContext on BuildContext {
  /// All groups and money, rebuilding the caller when anything changes.
  TabBook watchBook() => TabBook(
    people: watch<CollectionCubit<Person>>().items,
    groups: watch<CollectionCubit<Group>>().items,
    expenses: watch<CollectionCubit<Expense>>().items,
    payments: watch<CollectionCubit<Payment>>().items,
    comments: watch<CollectionCubit<Comment>>().items,
    repeating: watch<CollectionCubit<RepeatingExpense>>().items,
    userName: watch<AccountCubit>().state.user?.name ?? 'You',
  );

  TabBook readBook() => TabBook(
    people: read<CollectionCubit<Person>>().items,
    groups: read<CollectionCubit<Group>>().items,
    expenses: read<CollectionCubit<Expense>>().items,
    payments: read<CollectionCubit<Payment>>().items,
    comments: read<CollectionCubit<Comment>>().items,
    repeating: read<CollectionCubit<RepeatingExpense>>().items,
    userName: read<AccountCubit>().state.user?.name ?? 'You',
  );

  Preferences watchPreferences() => watch<PreferencesCubit>().state;
  Preferences readPreferences() => read<PreferencesCubit>().state;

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
