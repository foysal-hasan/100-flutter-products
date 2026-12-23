import 'package:clinicly/core/core.dart';

import '../../domain/patient.dart';

class CarePrefs extends Equatable {
  const CarePrefs({
    this.patientId = Patient.selfId,
    this.reminderHours = 48,
    this.onlyInsured = false,
    this.noticesSeenAt,
  });

  /// Preselected when booking.
  final String patientId;

  /// How long before a visit the reminder appears.
  final int reminderHours;

  /// Start searches with doctors who accept the patient's plan.
  final bool onlyInsured;
  final DateTime? noticesSeenAt;

  @override
  List<Object?> get props => [
    patientId,
    reminderHours,
    onlyInsured,
    noticesSeenAt,
  ];
}

/// Product preferences, persisted on the device.
class PrefsCubit extends Cubit<CarePrefs> {
  PrefsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static CarePrefs _read(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.$name';
    const defaults = CarePrefs();
    return CarePrefs(
      patientId: store.getString(key('patient')) ?? defaults.patientId,
      reminderHours:
          store.getInt(key('reminderHours')) ?? defaults.reminderHours,
      onlyInsured: store.getBool(key('onlyInsured')) ?? defaults.onlyInsured,
      noticesSeenAt: DateTime.tryParse(
        store.getString(key('noticesSeen')) ?? '',
      ),
    );
  }

  String _key(String name) => '${_services.namespace}.$name';

  void _refresh() => emit(_read(_services));

  void setPatient(String id) {
    _services.preferences.setString(_key('patient'), id);
    _refresh();
  }

  void setReminderHours(int hours) {
    _services.preferences.setInt(_key('reminderHours'), hours);
    _refresh();
  }

  void setOnlyInsured({required bool enabled}) {
    _services.preferences.setBool(_key('onlyInsured'), enabled);
    _refresh();
  }

  void markNoticesSeen() {
    _services.preferences.setString(
      _key('noticesSeen'),
      DateTime.now().toIso8601String(),
    );
    _refresh();
  }
}
