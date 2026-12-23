import 'package:loanlens/core/core.dart';

import '../domain/debt.dart';
import 'cubits/prefs_cubit.dart';

/// Shortcuts to app state. `watch` variants belong in build methods.
extension Lens on BuildContext {
  Prefs get prefs => watch<PrefsCubit>().state;

  String money(num value, {int decimals = 2}) =>
      prefs.money(value, decimals: decimals);

  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  List<DebtView> watchDebts() {
    final payments = watchAll<DebtPayment>();
    final now = DateTime.now();
    return [for (final d in watchAll<Debt>()) DebtView(d, payments, now)];
  }

  /// Removes [item] and offers to bring it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}

IconData debtIcon(DebtKind kind) => switch (kind) {
  DebtKind.home => Icons.home_rounded,
  DebtKind.car => Icons.directions_car_rounded,
  DebtKind.student => Icons.school_rounded,
  DebtKind.personal => Icons.handyman_rounded,
  DebtKind.card => Icons.credit_card_rounded,
};

Color debtColor(BuildContext context, DebtKind kind) {
  final color = Color(kind.color);
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness(hsl.lightness.clamp(0.64, 1.0)).toColor();
}

/// "Due in 3 days", "2 days overdue" and so on.
String dueText(DebtView view) => switch (view.daysUntilDue) {
  null => 'Paid off',
  0 => 'Due today',
  1 => 'Due tomorrow',
  -1 => '1 day overdue',
  final days when days < 0 => '${-days} days overdue',
  final days => 'Due in $days days',
};
