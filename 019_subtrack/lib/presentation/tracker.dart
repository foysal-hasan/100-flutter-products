import 'package:subtrack/core/core.dart';

import '../domain/alerts.dart';
import '../domain/money.dart';
import '../domain/subscription.dart';
import '../domain/wallet.dart';
import 'cubits/prefs_cubit.dart';

/// Shortcuts to app state. `watch` variants belong in build methods.
extension Tracker on BuildContext {
  Prefs get prefs => watch<PrefsCubit>().state;

  String money(num value, {int decimals = 2}) =>
      prefs.money(value, decimals: decimals);

  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  /// Alerts the user has not dismissed.
  List<SubAlert> watchAlerts() {
    final settings = prefs;
    return subscriptionAlerts(
      watchAll<Subscription>(),
      watchAll<PaymentCard>(),
      DateTime.now(),
      remindDays: settings.remindDays,
      monthlyLimit: settings.monthlyLimit,
    ).where((a) => !settings.dismissed.contains(a.id)).toList();
  }

  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );

  /// Removes [item] and offers to bring it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }
}

/// "today", "tomorrow", "in 5 days" or a date further away.
String inDays(DateTime date) {
  final days = daysBetween(DateTime.now(), date);
  return switch (days) {
    0 => 'today',
    1 => 'tomorrow',
    > 1 && < 15 => 'in $days days',
    _ => 'on ${Fmt.dayMonth(date)}',
  };
}

IconData categoryIcon(SubscriptionCategory category) => switch (category) {
  SubscriptionCategory.video => Icons.play_circle_fill_rounded,
  SubscriptionCategory.music => Icons.graphic_eq_rounded,
  SubscriptionCategory.work => Icons.work_rounded,
  SubscriptionCategory.fitness => Icons.fitness_center_rounded,
  SubscriptionCategory.news => Icons.newspaper_rounded,
  SubscriptionCategory.cloud => Icons.cloud_rounded,
  SubscriptionCategory.games => Icons.sports_esports_rounded,
  SubscriptionCategory.food => Icons.restaurant_rounded,
};

/// Category colour, lifted in dark mode so it stays legible.
Color categoryTone(BuildContext context, SubscriptionCategory category) {
  final color = Color(category.color);
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness(hsl.lightness.clamp(0.62, 1.0)).toColor();
}
