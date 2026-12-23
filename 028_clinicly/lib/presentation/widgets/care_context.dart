import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/billing.dart';
import '../../domain/doctor.dart';
import '../../domain/notices.dart';
import '../../domain/patient.dart';
import '../../domain/record.dart';
import '../../domain/slot_finder.dart';
import '../cubits/prefs_cubit.dart';

/// Live domain data for build methods.
extension CareContext on BuildContext {
  CarePrefs get prefs => watch<PrefsCubit>().state;
  List<Doctor> get doctors => watch<CollectionCubit<Doctor>>().items;
  List<Clinic> get clinics => watch<CollectionCubit<Clinic>>().items;
  List<Review> get reviews => watch<CollectionCubit<Review>>().items;
  List<Patient> get patients => watch<CollectionCubit<Patient>>().items;
  List<Appointment> get appointments =>
      watch<CollectionCubit<Appointment>>().items;
  List<Bill> get bills => watch<CollectionCubit<Bill>>().items;
  List<MedicalRecord> get records =>
      watch<CollectionCubit<MedicalRecord>>().items;
  List<CareMessage> get messages => watch<CollectionCubit<CareMessage>>().items;

  Doctor? doctor(String id) => watch<CollectionCubit<Doctor>>().byId(id);

  Clinic? clinicOf(Doctor doctor) =>
      watch<CollectionCubit<Clinic>>().byId(doctor.clinicId);

  Patient? patient(String id) => watch<CollectionCubit<Patient>>().byId(id);

  SlotFinder get finder => SlotFinder(
    busy: watch<CollectionCubit<BusyBlock>>().items,
    appointments: appointments,
    now: DateTime.now(),
  );

  List<Notice> get notices => buildNotices(
    appointments: appointments,
    doctors: doctors,
    bills: bills,
    records: records,
    reviews: reviews,
    finder: finder,
    reminderHours: prefs.reminderHours,
  );

  /// Name to show for a patient; the account name for the user.
  String patientName(String id) {
    final user = watch<AccountCubit>().state.user;
    if (id == Patient.selfId) return user?.name.split(' ').first ?? 'Me';
    return patient(id)?.name ?? 'Removed';
  }
}

IconData specialtyIcon(Specialty specialty) => switch (specialty) {
  Specialty.general => Icons.medical_services_outlined,
  Specialty.cardiology => Icons.monitor_heart_outlined,
  Specialty.dermatology => Icons.spa_outlined,
  Specialty.pediatrics => Icons.child_care_rounded,
  Specialty.dentistry => Icons.masks_outlined,
  Specialty.neurology => Icons.psychology_outlined,
};

Color specialtyColor(Specialty specialty) => switch (specialty) {
  Specialty.general => const Color(0xFF0D9488),
  Specialty.cardiology => const Color(0xFFDC4B5F),
  Specialty.dermatology => const Color(0xFFD9803C),
  Specialty.pediatrics => const Color(0xFF4F7BE0),
  Specialty.dentistry => const Color(0xFF2D9CB8),
  Specialty.neurology => const Color(0xFF8460CF),
};

(IconData, Color) recordStyle(RecordKind kind) => switch (kind) {
  RecordKind.summary => (Icons.description_outlined, const Color(0xFF0D9488)),
  RecordKind.prescription => (
    Icons.medication_outlined,
    const Color(0xFF8460CF),
  ),
  RecordKind.lab => (Icons.science_outlined, const Color(0xFF4F7BE0)),
  RecordKind.referral => (Icons.alt_route_rounded, const Color(0xFFD9803C)),
};

/// `Today 14:00`, `Tomorrow 09:30` or `Mon, 4 May 10:00`.
String friendlyTime(DateTime at) {
  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final day = at.isSameDay(now)
      ? 'Today'
      : at.isSameDay(tomorrow)
      ? 'Tomorrow'
      : Fmt.weekday(at);
  return '$day ${Fmt.time(at)}';
}
