import 'package:packlight/core/core.dart';

import '../domain/gear.dart';
import '../domain/reminders.dart';
import '../domain/trip.dart';
import '../domain/weight.dart';
import 'cubits/preferences_cubit.dart';

typedef TripCubit = CollectionCubit<Trip>;
typedef GearCubit = CollectionCubit<Gear>;
typedef TemplateCubit = CollectionCubit<PackTemplate>;

String plural(int count, String noun) => '$count $noun${count == 1 ? '' : 's'}';

extension CategoryStyle on ItemCategory {
  String get label => switch (this) {
    ItemCategory.clothing => 'Clothing',
    ItemCategory.toiletries => 'Toiletries',
    ItemCategory.health => 'Health',
    ItemCategory.tech => 'Tech',
    ItemCategory.documents => 'Documents',
    ItemCategory.gear => 'Gear',
  };

  IconData get icon => switch (this) {
    ItemCategory.clothing => Icons.checkroom_rounded,
    ItemCategory.toiletries => Icons.soap_rounded,
    ItemCategory.health => Icons.medical_services_outlined,
    ItemCategory.tech => Icons.cable_rounded,
    ItemCategory.documents => Icons.badge_outlined,
    ItemCategory.gear => Icons.backpack_outlined,
  };

  Color get color => const [
    Color(0xFF4D7C0F),
    Color(0xFF0E9AA7),
    Color(0xFFD9485F),
    Color(0xFF4A63C9),
    Color(0xFFB7791F),
    Color(0xFF8A5A3B),
  ][index];
}

IconData tripIcon(String type) => switch (type) {
  'Beach' => Icons.beach_access_rounded,
  'Business' => Icons.business_center_rounded,
  'Hiking' => Icons.hiking_rounded,
  'Winter' => Icons.ac_unit_rounded,
  _ => Icons.location_city_rounded,
};

IconData bagIcon(LuggageKind kind) => switch (kind) {
  LuggageKind.personal => Icons.shopping_bag_outlined,
  LuggageKind.carryOn => Icons.luggage_rounded,
  LuggageKind.checked => Icons.work_outline_rounded,
};

String dateRange(Trip t) =>
    '${Fmt.dayMonth(t.departs)} to ${Fmt.dayMonth(t.returns)}';

extension PackActions on BuildContext {
  WeightUnit get unit => select((PreferencesCubit c) => c.state.unit);

  Trip? watchTrip(String id) => select((TripCubit c) => c.byId(id));

  List<Reminder> watchReminders() {
    final prefs = watch<PreferencesCubit>().state;
    return remindersFor(
      watch<TripCubit>().items,
      now: DateTime.now(),
      leadDays: prefs.leadDays,
    ).where((r) => !prefs.dismissed.contains(r.id)).toList();
  }

  /// Applies [change] to the latest version of the trip.
  Future<void> updateTrip(String id, Trip Function(Trip trip) change) async {
    final cubit = read<TripCubit>();
    final trip = cubit.byId(id);
    if (trip != null) await cubit.update(change(trip));
  }

  void undoable(String message, Future<void> Function() undo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 4),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: undo),
          ),
        );

  Future<void> removeItem(String tripId, PackItem item) async {
    final cubit = read<TripCubit>();
    undoable('${item.name} removed', () async {
      final trip = cubit.byId(tripId);
      if (trip != null) await cubit.update(trip.withItem(item));
    });
    await updateTrip(tripId, (t) => t.withoutItem(item.id));
  }

  /// Saves a trip that was changed as a whole, with a way back.
  Future<void> applyFix(Trip before, Trip after, String message) async {
    final cubit = read<TripCubit>();
    undoable(message, () => cubit.update(before));
    await cubit.update(after);
  }
}
