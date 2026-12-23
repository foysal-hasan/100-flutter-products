import 'package:medimate/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/care.dart';
import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../cubits/prefs_cubit.dart';

/// Live domain data for build methods.
extension MedContext on BuildContext {
  MedPrefs get prefs => watch<PrefsCubit>().state;
  List<Medication> get medications =>
      watch<CollectionCubit<Medication>>().items;
  List<DoseLog> get doseLogs => watch<CollectionCubit<DoseLog>>().items;
  List<Refill> get refills => watch<CollectionCubit<Refill>>().items;
  List<Person> get people => watch<CollectionCubit<Person>>().items;
  List<CareContact> get contacts => watch<CollectionCubit<CareContact>>().items;
  List<Visit> get visits => watch<CollectionCubit<Visit>>().items;
  List<Measurement> get measurements =>
      watch<CollectionCubit<Measurement>>().items;

  /// Schedule of the selected person.
  DoseBook get book =>
      _book(medications.where((m) => m.personId == prefs.personId).toList());

  /// Schedule of a single medication.
  DoseBook bookOf(Medication med) => _book([med]);

  DoseBook _book(List<Medication> meds) => DoseBook(
    medications: meds,
    logs: doseLogs,
    now: DateTime.now(),
    graceMinutes: prefs.graceMinutes,
  );

  /// Alerts for everyone in the family.
  List<CareAlert> get alerts => buildAlerts(
    book: _book(medications),
    visits: visits,
    people: people,
    refillDays: prefs.refillDays,
  );

  /// Name to show for a person; the account name for the user.
  String personName(String id) {
    final user = watch<AccountCubit>().state.user;
    if (id == Person.selfId) return user?.name.split(' ').first ?? 'Me';
    return people.where((p) => p.id == id).firstOrNull?.name ?? 'Removed';
  }
}

Color stateColor(BuildContext context, DoseState state) => switch (state) {
  DoseState.taken => const Color(0xFF16A34A),
  DoseState.skipped => context.colors.onSurfaceVariant,
  DoseState.missed => context.colors.error,
  DoseState.late => const Color(0xFFD97706),
  DoseState.due => context.colors.primary,
  DoseState.upcoming => context.colors.onSurfaceVariant,
};

String stateLabel(DoseState state) => switch (state) {
  DoseState.taken => 'Taken',
  DoseState.skipped => 'Skipped',
  DoseState.missed => 'Not recorded',
  DoseState.late => 'Late',
  DoseState.due => 'Due now',
  DoseState.upcoming => 'Later',
};
