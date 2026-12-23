import 'package:petpals/core/core.dart';

import 'application.dart';
import 'care.dart';
import 'home_match.dart';
import 'people.dart';
import 'pet.dart';

/// Read-only snapshot of pets, care and neighbours for the signed-in user.
class PetView {
  PetView({
    required this.meId,
    this.pets = const [],
    this.shelters = const [],
    this.applications = const [],
    this.tasks = const [],
    this.records = const [],
    this.weights = const [],
    this.alerts = const [],
    this.sightings = const [],
    this.members = const [],
    this.bonds = const [],
    this.reports = const [],
    this.home = const HomeProfile(),
  });

  final String meId;
  final List<Pet> pets;
  final List<Shelter> shelters;
  final List<AdoptionApplication> applications;
  final List<CareTask> tasks;
  final List<CareRecord> records;
  final List<WeighIn> weights;
  final List<PetAlert> alerts;
  final List<Sighting> sightings;
  final List<Member> members;
  final List<Bond> bonds;
  final List<Report> reports;
  final HomeProfile home;

  late final _pets = {for (final p in pets) p.id: p};
  late final _shelters = {for (final s in shelters) s.id: s};
  late final _members = {for (final m in members) m.id: m};
  late final _bonds = {for (final b in bonds) b.id};
  late final _reported = {for (final r in reports) r.targetId};

  Pet? pet(String? id) => _pets[id];
  Shelter? shelter(String? id) => _shelters[id];
  Member? member(String? id) => _members[id];

  bool isBlocked(String id) => _bonds.contains('block_$id');
  bool isMuted(String id) => _bonds.contains('mute_$id');
  bool isQuiet(String id) => isBlocked(id) || isMuted(id);
  bool isReported(String id) => _reported.contains(id);

  List<Pet> get family => pets.where((p) => p.owned).toList();

  double distanceOf(Pet pet) => shelter(pet.shelterId)?.distanceKm ?? 999;

  /// Latest application for [petId] that was not withdrawn.
  AdoptionApplication? applicationFor(String petId) => applications
      .where((a) => a.petId == petId && (a.closedAt == null || a.isAdopted))
      .firstOrNull;

  /// Tasks of family pets, most urgent first.
  List<CareTask> tasksOf([String? petId]) => [
    for (final t in tasks)
      if (pet(t.petId)?.owned ?? false)
        if (petId == null || t.petId == petId) t,
  ]..sort((a, b) => a.due.compareTo(b.due));

  List<CareRecord> recordsOf(String petId) =>
      records.where((r) => r.petId == petId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  /// Oldest first, for charts.
  List<WeighIn> weightsOf(String petId) =>
      weights.where((w) => w.petId == petId).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<PetAlert> get visibleAlerts => [
    for (final a in alerts)
      if (!isQuiet(a.authorId) && !isReported(a.id)) a,
  ];

  List<Sighting> sightingsOf(String alertId) => [
    for (final s in sightings)
      if (s.alertId == alertId && !isBlocked(s.authorId) && !isReported(s.id))
        s,
  ]..sort((a, b) => b.at.compareTo(a.at));

  PetAlert? activeAlertFor(String petId) =>
      alerts.where((a) => a.petId == petId && a.isActive).firstOrNull;
}

enum NoticeKind {
  overdue('Care is overdue', Icons.warning_amber_rounded),
  dueSoon('Care is due', Icons.event_repeat_rounded),
  visitOffered('A shelter wants to meet you', Icons.handshake_rounded),
  visitSoon('Your visit is coming up', Icons.directions_walk_rounded),
  approved('Good news from the shelter', Icons.celebration_rounded),
  sighting('has news about your pet', Icons.visibility_rounded),
  nearbyAlert('Pet missing near you', Icons.campaign_rounded),
  birthday('Birthday', Icons.cake_rounded);

  const NoticeKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.at,
    required this.text,
    this.petId,
    this.applicationId,
    this.alertId,
    this.memberId,
  });

  final String id;
  final NoticeKind kind;
  final DateTime at;
  final String text;
  final String? petId;
  final String? applicationId;
  final String? alertId;
  final String? memberId;

  @override
  List<Object?> get props => [
    id,
    kind,
    at,
    text,
    petId,
    applicationId,
    alertId,
    memberId,
  ];
}

/// Reminders and news, newest first. Alerts count when they are active and
/// within [radiusKm].
List<Notice> buildNotices(
  PetView view,
  DateTime now, {
  int remindDays = 3,
  double radiusKm = 5,
}) {
  final items = <Notice>[];
  for (final t in view.tasksOf()) {
    final days = t.due.dateOnly.difference(now.dateOnly).inDays;
    if (days > remindDays) continue;
    final name = view.pet(t.petId)!.name;
    items.add(
      Notice(
        id: 'task_${t.id}_${t.due.toIso8601String()}',
        kind: days < 0 ? NoticeKind.overdue : NoticeKind.dueSoon,
        at: days < 0
            ? t.due
            : DateTime(t.due.year, t.due.month, t.due.day - remindDays),
        text: '$name: ${t.title}. ${dueLabel(t.due, now)}.',
        petId: t.petId,
      ),
    );
  }
  for (final a in view.applications) {
    final name = view.pet(a.petId)?.name;
    if (name == null) continue;
    void add(NoticeKind kind, DateTime at, String text) => items.add(
      Notice(
        id: '${kind.name}_${a.id}',
        kind: kind,
        at: at,
        text: text,
        applicationId: a.id,
      ),
    );
    switch (a.stage(now)) {
      case ApplicationStage.visitOffered:
        add(
          NoticeKind.visitOffered,
          a.sentAt.add(reviewTime),
          'Choose a time to meet $name',
        );
      case ApplicationStage.visitBooked
          when a.visitAt!.difference(now).inHours < 48:
        add(
          NoticeKind.visitSoon,
          a.visitAt!.subtract(const Duration(hours: 48)),
          '$name expects you ${Fmt.weekday(a.visitAt!)} at ${Fmt.time(a.visitAt!)}',
        );
      case ApplicationStage.approved:
        add(
          NoticeKind.approved,
          a.visitAt!.add(visitLength),
          '$name is ready to come home',
        );
      default:
    }
  }
  final alerts = {for (final a in view.alerts) a.id: a};
  for (final s in view.sightings) {
    final alert = alerts[s.alertId];
    if (alert?.authorId != view.meId || s.authorId == view.meId) continue;
    if (view.isQuiet(s.authorId) || view.isReported(s.id)) continue;
    items.add(
      Notice(
        id: 'sighting_${s.id}',
        kind: NoticeKind.sighting,
        at: s.at,
        text: s.text,
        alertId: s.alertId,
        memberId: s.authorId,
      ),
    );
  }
  for (final a in view.visibleAlerts) {
    if (a.authorId == view.meId || !a.isActive || !a.isLost) continue;
    if (a.distanceKm > radiusKm || now.difference(a.at).inDays > 14) continue;
    items.add(
      Notice(
        id: 'alert_${a.id}',
        kind: NoticeKind.nearbyAlert,
        at: a.at,
        text: '${a.title}, last seen at ${a.place}',
        alertId: a.id,
      ),
    );
  }
  for (final p in view.family) {
    if (p.born.month == now.month && p.born.day == now.day) {
      items.add(
        Notice(
          id: 'birthday_${p.id}_${now.year}',
          kind: NoticeKind.birthday,
          at: now.dateOnly,
          text: '${p.name} turns ${now.year - p.born.year} today',
          petId: p.id,
        ),
      );
    }
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}
