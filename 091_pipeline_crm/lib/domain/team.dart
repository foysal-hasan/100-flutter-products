import 'package:pipeline_crm/core/core.dart';

import 'deal.dart';

/// Team member id of the signed-in user.
const currentMemberId = 'me';

enum Role {
  rep('Sales rep', 'Works own deals, asks for large discounts'),
  manager('Sales manager', 'Edits every deal, approves discounts'),
  viewer('Read only', 'Sees everything, changes nothing');

  const Role(this.label, this.description);

  final String label;
  final String description;
}

/// What the current user may do.
class Access extends Equatable {
  const Access(this.role, {this.memberId = currentMemberId});

  final Role role;
  final String memberId;

  bool get canCreate => role != Role.viewer;
  bool get isManager => role == Role.manager;

  bool canEdit(Deal deal) =>
      isManager || (role == Role.rep && deal.ownerId == memberId);

  @override
  List<Object?> get props => [role, memberId];
}

class Member extends Entity {
  const Member({required this.id, required this.name, required this.target});

  @override
  final String id;
  final String name;

  /// Quarterly target for won value.
  final double target;

  @override
  List<Object?> get props => [id, name, target];
}

class MemberResult {
  const MemberResult(this.member, this.won, this.weighted, this.openCount);

  final Member member;
  final double won;
  final double weighted;
  final int openCount;

  double get attainment => member.target <= 0 ? 0 : won / member.target;
}

DateTime quarterStart(DateTime date) =>
    DateTime(date.year, (date.month - 1) ~/ 3 * 3 + 1);

/// Quarter results per member, best attainment first.
List<MemberResult> leaderboard(
  Iterable<Member> members,
  Iterable<Deal> deals,
  DateTime now,
) {
  final start = quarterStart(now);
  final end = DateTime(start.year, start.month + 3);
  return [
    for (final member in members)
      () {
        final own = deals.where((d) => d.ownerId == member.id);
        final open = own.where((d) => d.stage.isOpen);
        return MemberResult(
          member,
          own
              .where(
                (d) =>
                    d.stage == DealStage.won &&
                    d.closedAt != null &&
                    !d.closedAt!.isBefore(start) &&
                    d.closedAt!.isBefore(end),
              )
              .fold(0, (sum, d) => sum + d.value),
          open.fold(0, (sum, d) => sum + d.weightedValue),
          open.length,
        );
      }(),
  ]..sort((a, b) => b.attainment.compareTo(a.attainment));
}
