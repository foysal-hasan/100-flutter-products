import 'package:volunteerly/core/core.dart';

import '../domain/commitment.dart';
import '../domain/opportunity.dart';
import '../domain/people.dart';
import 'cubits/settings_cubit.dart';
import 'field_scope.dart';

/// User actions shared by several screens.
extension FieldActions on BuildContext {
  CollectionCubit<Commitment> get _commitments => read();
  CollectionCubit<Bond> get _bonds => read();

  /// Takes a place, or joins the waiting list when the shift is full.
  void signUp(Opportunity o, Shift shift) {
    final problem = signUpProblem(shift, _commitments.items, DateTime.now());
    if (problem != null) return toast(problem);
    final isFull = shift.free == 0;
    final commitment = Commitment(
      id: newId(),
      opportunityId: o.id,
      shiftId: shift.id,
      title: o.title,
      group: readField().groupOf(o),
      cause: o.cause,
      start: shift.start,
      hours: shift.hours,
      status: isFull ? CommitmentStatus.waiting : CommitmentStatus.booked,
      waitPosition: isFull ? shift.waiting + 1 : 0,
      impact: o.impactPerHour * shift.hours,
      impactUnit: o.impactUnit,
    );
    _commitments.add(commitment);
    toast(
      isFull
          ? 'You are number ${commitment.waitPosition} on the waiting list'
          : 'See you ${Fmt.weekday(shift.start)} at ${Fmt.time(shift.start)}',
    );
  }

  void claimPlace(Commitment c) {
    final shift = readField().shift(c.opportunityId, c.shiftId);
    if (shift != null && clashWith(shift, _commitments.items) != null) {
      return toast('This clashes with another shift you booked');
    }
    _commitments.update(c.copyWith(status: CommitmentStatus.booked));
    toast('The place is yours');
  }

  /// Gives a place back. Returns true when it was cancelled.
  Future<bool> cancelShift(Commitment c) async {
    final cubit = _commitments;
    if (c.status == CommitmentStatus.waiting) {
      cubit.remove(c.id);
      showUndo(
        ScaffoldMessenger.of(this),
        'You left the waiting list',
        () => cubit.add(c),
      );
      return true;
    }
    final late = isLateCancel(c, DateTime.now());
    final confirmed = await confirm(
      title: 'Give up your place?',
      message: late
          ? 'The shift starts in less than 24 hours. A late cancellation lowers your reliability.'
          : 'Someone on the waiting list gets it. Cancelling now has no downside.',
      action: 'Give up place',
    );
    if (!confirmed || !mounted) return false;
    cubit.update(
      c.copyWith(status: CommitmentStatus.cancelled, isLateCancel: late),
    );
    showUndo(
      ScaffoldMessenger.of(this),
      'Shift cancelled',
      () => cubit.update(c),
    );
    return true;
  }

  void checkIn(Commitment c) {
    final now = DateTime.now();
    final problem = checkInProblem(c, now);
    if (problem != null) return toast(problem);
    _commitments.update(
      c.copyWith(status: CommitmentStatus.checkedIn, checkedInAt: now),
    );
    toast('Checked in. Have a good one!');
  }

  /// Hands in [hours] and tells the crew when the user shares with them.
  void submitHours(Commitment c, double hours, {String message = ''}) {
    final now = DateTime.now();
    final done = submit(c, hours, now).copyWith(note: message);
    _commitments.update(done);
    if (read<SettingsCubit>().state.shareWithCrew &&
        readField().myCrew != null) {
      read<CollectionCubit<CrewUpdate>>().add(
        CrewUpdate(
          id: newId(),
          memberId: meId,
          title: c.title,
          cause: c.cause,
          hours: hours,
          at: now,
          message: message,
        ),
      );
    }
    toast('${hoursText(hours)} hours handed in');
  }

  void deleteCommitment(Commitment c) {
    final cubit = _commitments..remove(c.id);
    showUndo(ScaffoldMessenger.of(this), 'Entry deleted', () => cubit.add(c));
  }

  void toggleSaved(Opportunity o) {
    read<CollectionCubit<Opportunity>>().update(o.copyWith(saved: !o.saved));
    toast(o.saved ? 'Removed from saved' : 'Saved');
  }

  Future<void> joinCrew(Crew crew) async {
    final cubit = read<CollectionCubit<Crew>>();
    final current = readField().myCrew;
    if (crew.joined || current != null) {
      final confirmed = await confirm(
        title: crew.joined ? 'Leave ${crew.name}?' : 'Switch crews?',
        message: crew.joined
            ? 'Your hours stay yours. The crew loses them this month.'
            : 'You leave ${current!.name} and take your hours with you.',
        action: crew.joined ? 'Leave' : 'Switch',
      );
      if (!confirmed || !mounted) return;
      if (current != null) cubit.update(current.copyWith(joined: false));
      if (crew.joined) return;
    }
    cubit.update(crew.copyWith(joined: true));
    toast('Welcome to ${crew.name}');
  }

  void setBond(Member member, BondKind kind, {required bool on}) {
    if (on) {
      if (kind == BondKind.block && readField().isMuted(member.id)) {
        _bonds.remove('mute_${member.id}');
      }
      _bonds.add(Bond(memberId: member.id, kind: kind, since: DateTime.now()));
    } else {
      _bonds.remove('${kind.name}_${member.id}');
    }
    final name = member.name;
    toast(switch ((kind, on)) {
      (BondKind.mute, true) => '$name is muted',
      (BondKind.mute, false) => '$name is no longer muted',
      (BondKind.block, true) => '$name is blocked',
      (BondKind.block, false) => '$name is unblocked',
    });
  }

  Future<void> confirmBlock(Member member) async {
    final confirmed = await confirm(
      title: 'Block ${member.name}?',
      message:
          'You will not see their updates or activities. They are not told.',
      action: 'Block',
    );
    if (confirmed && mounted) setBond(member, BondKind.block, on: true);
  }

  void fileReport(Report report) {
    read<CollectionCubit<Report>>().add(report);
    toast('Thanks. Our safety team will take a look.');
  }
}
