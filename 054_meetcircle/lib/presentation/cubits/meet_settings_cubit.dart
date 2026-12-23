import 'package:meetcircle/core/core.dart';

const reminderLeads = <(String, Duration)>[
  ('2 hours before', Duration(hours: 2)),
  ('1 day before', Duration(days: 1)),
  ('2 days before', Duration(days: 2)),
];

class MeetSettings extends Equatable {
  const MeetSettings({
    this.isMetric = true,
    this.startsOnMonday = true,
    this.warnsAboutClashes = true,
    this.reminderLead = const Duration(days: 2),
    this.inboxSeenAt,
  });

  final bool isMetric;
  final bool startsOnMonday;
  final bool warnsAboutClashes;
  final Duration reminderLead;
  final DateTime? inboxSeenAt;

  @override
  List<Object?> get props => [
    isMetric,
    startsOnMonday,
    warnsAboutClashes,
    reminderLead,
    inboxSeenAt,
  ];
}

/// Planning preferences stored on this device.
class MeetSettingsCubit extends Cubit<MeetSettings> {
  MeetSettingsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static MeetSettings _read(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return MeetSettings(
      isMetric: p.getBool('$n.isMetric') ?? true,
      startsOnMonday: p.getBool('$n.startsOnMonday') ?? true,
      warnsAboutClashes: p.getBool('$n.warnsAboutClashes') ?? true,
      reminderLead: Duration(hours: p.getInt('$n.reminderHours') ?? 48),
      inboxSeenAt: DateTime.tryParse(p.getString('$n.inboxSeen') ?? ''),
    );
  }

  void setMetric({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('isMetric'), on));

  void setStartsOnMonday({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('startsOnMonday'), on));

  void setWarnsAboutClashes({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('warnsAboutClashes'), on));

  void setReminderLead(Duration lead) => _save(
    () => _services.preferences.setInt(_key('reminderHours'), lead.inHours),
  );

  void markInboxSeen() => _save(
    () => _services.preferences.setString(
      _key('inboxSeen'),
      DateTime.now().toIso8601String(),
    ),
  );

  String _key(String name) => '${_services.namespace}.$name';

  /// Preferences update their in-memory copy synchronously.
  void _save(Future<bool> Function() write) {
    write();
    emit(_read(_services));
  }
}
