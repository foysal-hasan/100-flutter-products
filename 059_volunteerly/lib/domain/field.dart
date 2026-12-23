import 'package:volunteerly/core/core.dart';

import 'commitment.dart';
import 'impact.dart';
import 'matching.dart';
import 'opportunity.dart';
import 'people.dart';

/// Read-only snapshot of everything the signed-in volunteer can see.
class Field {
  Field({
    required this.meId,
    this.organisations = const [],
    this.opportunities = const [],
    this.commitments = const [],
    this.members = const [],
    this.crews = const [],
    this.updates = const [],
    this.signups = const [],
    this.bonds = const [],
    this.reports = const [],
    this.profile = const VolunteerProfile(),
  });

  final String meId;
  final List<Organisation> organisations;
  final List<Opportunity> opportunities;
  final List<Commitment> commitments;
  final List<Member> members;
  final List<Crew> crews;
  final List<CrewUpdate> updates;
  final List<Signup> signups;
  final List<Bond> bonds;
  final List<Report> reports;
  final VolunteerProfile profile;

  late final _organisations = {for (final o in organisations) o.id: o};
  late final _opportunities = {for (final o in opportunities) o.id: o};
  late final _members = {for (final m in members) m.id: m};
  late final _bonds = {for (final b in bonds) b.id};
  late final _reported = {for (final r in reports) r.targetId};

  Organisation? organisation(String? id) => _organisations[id];
  Opportunity? opportunity(String? id) => _opportunities[id];
  Member? member(String? id) => _members[id];

  bool isBlocked(String id) => _bonds.contains('block_$id');
  bool isMuted(String id) => _bonds.contains('mute_$id');
  bool isQuiet(String id) => isBlocked(id) || isMuted(id);
  bool isReported(String id) => _reported.contains(id);

  Shift? shift(String? opportunityId, String? shiftId) => opportunity(
    opportunityId,
  )?.shifts.where((s) => s.id == shiftId).firstOrNull;

  /// Organisation or member in charge of [o].
  String groupOf(Opportunity o) =>
      organisation(o.organisationId)?.name ??
      member(o.hostId)?.name ??
      'Neighbourhood';

  Iterable<Opportunity> get visibleOpportunities => opportunities.where(
    (o) => !isReported(o.id) && (o.hostId == null || !isBlocked(o.hostId!)),
  );

  Iterable<Opportunity> get hosted =>
      opportunities.where((o) => o.hostId == meId);

  /// The user's entry for a shift, without cancelled ones.
  Commitment? commitmentFor(String shiftId) => commitments
      .where(
        (c) => c.shiftId == shiftId && c.status != CommitmentStatus.cancelled,
      )
      .firstOrNull;

  Crew? get myCrew => crews.where((c) => c.joined).firstOrNull;

  List<Signup> rosterOf(String shiftId) =>
      signups.where((s) => s.shiftId == shiftId).toList();

  List<CrewUpdate> updatesOf(Crew crew) => [
    for (final u in updates)
      if ((u.memberId == meId || crew.memberIds.contains(u.memberId)) &&
          !isQuiet(u.memberId) &&
          !isReported(u.id))
        u,
  ]..sort((a, b) => b.at.compareTo(a.at));

  /// Hours this month per member, most first. The user is included when they
  /// belong to [crew]; blocked members are left out.
  List<({String memberId, double hours})> standings(Crew crew, DateTime now) {
    bool thisMonth(DateTime d) => d.year == now.year && d.month == now.month;
    return [
      for (final id in crew.memberIds)
        if (!isBlocked(id))
          (
            memberId: id,
            hours: updates
                .where((u) => u.memberId == id && thisMonth(u.at))
                .fold<double>(0, (sum, u) => sum + u.hours),
          ),
      if (crew.joined)
        (
          memberId: meId,
          hours: totalHours(commitments.where((c) => thisMonth(c.start))),
        ),
    ]..sort((a, b) => b.hours.compareTo(a.hours));
  }
}

enum NoticeKind {
  placeOpen('A place opened for you', Icons.celebration_rounded),
  confirmHours('How did it go?', Icons.task_alt_rounded),
  shiftSoon('Shift coming up', Icons.alarm_rounded),
  approved('Hours reviewed', Icons.verified_rounded),
  newShifts('New from a group you follow', Icons.campaign_rounded),
  attendance('Record attendance', Icons.fact_check_rounded),
  crewUpdate('gave time', Icons.groups_rounded);

  const NoticeKind(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Waits for the user to do something.
  bool get isTask =>
      this == placeOpen || this == confirmHours || this == attendance;
}

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.at,
    required this.text,
    this.commitmentId,
    this.opportunityId,
    this.memberId,
  });

  final String id;
  final NoticeKind kind;
  final DateTime at;
  final String text;
  final String? commitmentId;
  final String? opportunityId;
  final String? memberId;

  @override
  List<Object?> get props => [
    id,
    kind,
    at,
    text,
    commitmentId,
    opportunityId,
    memberId,
  ];
}

/// Tasks first, then news, each newest first.
List<Notice> buildNotices(Field field, DateTime now) {
  final items = <Notice>[];
  for (final c in field.commitments) {
    void add(NoticeKind kind, DateTime at, String text) => items.add(
      Notice(
        id: '${kind.name}_${c.id}',
        kind: kind,
        at: at,
        text: text,
        commitmentId: c.id,
      ),
    );
    if (canClaim(c, field.shift(c.opportunityId, c.shiftId), now)) {
      add(
        NoticeKind.placeOpen,
        now.subtract(const Duration(minutes: 40)),
        '${c.title}, ${Fmt.weekday(c.start)}. Take it before someone else does.',
      );
    }
    if (c.isActive && !c.end.isAfter(now)) {
      add(NoticeKind.confirmHours, c.end, 'Confirm your hours for ${c.title}');
    }
    final left = c.start.difference(now);
    if (c.isActive && !left.isNegative && left.inHours < 48) {
      add(
        NoticeKind.shiftSoon,
        c.start.subtract(const Duration(hours: 48)),
        '${c.title}, ${Fmt.weekday(c.start)} at ${Fmt.time(c.start)}',
      );
    }
    if (c.isApproved(now) && !c.isManual) {
      final at = c.submittedAt!.add(reviewPeriod);
      if (now.difference(at).inDays < 21) {
        add(
          NoticeKind.approved,
          at,
          '${hoursText(c.hours)} hours with ${c.group} now count for your certificate',
        );
      }
    }
  }
  for (final o in field.opportunities) {
    if (field.isReported(o.id)) continue;
    final next = o.upcoming(now).firstOrNull;
    final announced = next?.start.subtract(const Duration(days: 14));
    if (announced != null &&
        !announced.isAfter(now) &&
        (field.organisation(o.organisationId)?.followed ?? false) &&
        !field.commitments.any((c) => c.opportunityId == o.id)) {
      items.add(
        Notice(
          id: 'new_${o.id}',
          kind: NoticeKind.newShifts,
          at: announced,
          text:
              '${field.organisation(o.organisationId)!.name}: ${o.title}, from ${Fmt.weekday(next!.start)}',
          opportunityId: o.id,
        ),
      );
    }
    if (o.hostId != field.meId) continue;
    for (final s in o.shifts) {
      final open = field.rosterOf(s.id).where((x) => x.attended == null).length;
      if (s.end.isBefore(now) && open > 0) {
        items.add(
          Notice(
            id: 'attendance_${s.id}',
            kind: NoticeKind.attendance,
            at: s.end,
            text:
                '$open ${open == 1 ? 'person' : 'people'} to check for ${o.title}',
            opportunityId: o.id,
          ),
        );
      }
    }
  }
  final crew = field.myCrew;
  if (crew != null) {
    for (final u in field.updatesOf(crew)) {
      if (u.memberId == field.meId) continue;
      if (now.difference(u.at).inDays >= 14) continue;
      items.add(
        Notice(
          id: 'update_${u.id}',
          kind: NoticeKind.crewUpdate,
          at: u.at,
          text: '${hoursText(u.hours)} hours: ${u.title}',
          memberId: u.memberId,
        ),
      );
    }
  }
  return items..sort((a, b) {
    if (a.kind.isTask != b.kind.isTask) return a.kind.isTask ? -1 : 1;
    return b.at.compareTo(a.at);
  });
}
