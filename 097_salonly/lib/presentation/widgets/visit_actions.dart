import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/visit.dart';
import '../pages/checkout_page.dart';
import '../salon.dart';
import 'slot_picker.dart';

/// Buttons a guest or the front desk may use on a visit right now.
class VisitActions extends StatelessWidget {
  const VisitActions(this.visit, {super.key});

  final Visit visit;

  Future<void> _move(BuildContext context, {required bool staff}) async {
    final artist = Salon.read(context).artist(visit.artistId);
    if (artist == null) return;
    final slot = await context.sheet<DateTime>(
      (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Move to', style: sheet.text.titleLarge),
          const SizedBox(height: Gap.lg),
          SlotPicker(
            artists: [artist],
            minutes: visit.minutes,
            selected: null,
            ignoreVisitId: visit.id,
            onSelected: (s, _) {
              if (s != null) sheet.pop(s);
            },
          ),
        ],
      ),
    );
    if (slot == null || !context.mounted) return;
    context.saveVisit(
      visit
          .copyWith(start: slot)
          .logged(
            DateTime.now(),
            'Moved to ${Fmt.weekday(slot)} at ${Fmt.time(slot)}',
            byStaff: staff,
          ),
      'Moved to ${Fmt.weekday(slot)}, ${Fmt.time(slot)}',
      undoTo: visit,
    );
  }

  Future<void> _cancel(
    BuildContext context,
    int fee, {
    required bool staff,
  }) async {
    final credit = [
      if (visit.pointsSpent > 0) '${visit.pointsSpent} points',
      if (visit.giftCents > 0) '${money(visit.giftCents)} gift credit',
    ].join(' and ');
    final sure = await context.confirm(
      title: 'Cancel this visit?',
      message: [
        fee == 0
            ? 'Cancelling now is free.'
            : 'Less than a day is left, so ${money(fee)} is due.',
        if (credit.isNotEmpty) 'Your $credit will be returned.',
      ].join(' '),
      action: 'Cancel visit',
    );
    if (!sure || !context.mounted) return;
    context.saveVisit(
      visit
          .copyWith(status: VisitStatus.cancelled, feeCents: fee)
          .logged(
            DateTime.now(),
            fee == 0
                ? 'Cancelled free of charge'
                : 'Cancelled late, ${money(fee)} fee',
            byStaff: staff,
          ),
      'Visit cancelled',
      undoTo: visit,
    );
  }

  void _setStatus(BuildContext context, VisitStatus status, String text) =>
      context.saveVisit(
        visit
            .copyWith(
              status: status,
              feeCents: status == VisitStatus.noShow
                  ? (visit.subtotal * VisitPolicy.lateFeeShare).round()
                  : 0,
            )
            .logged(DateTime.now(), text, byStaff: true),
        text,
        undoTo: visit,
      );

  @override
  Widget build(BuildContext context) {
    final staff = Salon.watch(context).prefs.isStaff;
    final now = DateTime.now();
    final fee = VisitPolicy.cancelFee(visit, now, staff: staff);
    final canMove = VisitPolicy.canMove(visit, now, staff: staff);
    if (!visit.isActive) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.sm,
      children: [
        if (staff && visit.status == VisitStatus.booked)
          FilledButton(
            onPressed: visit.start.isSameDay(now)
                ? () => _setStatus(context, VisitStatus.checkedIn, 'Checked in')
                : null,
            child: Text(
              visit.start.isSameDay(now)
                  ? 'Check in'
                  : 'Check in opens on the day',
            ),
          ),
        if (staff && visit.status == VisitStatus.checkedIn)
          FilledButton(
            onPressed: () => context.push<void>(CheckoutPage(visit: visit)),
            child: Text('Take payment · ${money(visit.dueCents)}'),
          ),
        if (visit.status == VisitStatus.booked)
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: canMove
                      ? () => _move(context, staff: staff)
                      : null,
                  child: const Text('Reschedule'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: fee == null
                      ? null
                      : () => _cancel(context, fee, staff: staff),
                  child: Text(
                    fee == null || fee == 0
                        ? 'Cancel'
                        : 'Cancel · ${money(fee)}',
                  ),
                ),
              ),
            ],
          ),
        if (staff && VisitPolicy.canMarkNoShow(visit, now))
          TextButton(
            onPressed: () =>
                _setStatus(context, VisitStatus.noShow, 'Marked as no-show'),
            child: const Text('Guest did not come'),
          ),
        if (!staff && !canMove && visit.status == VisitStatus.booked)
          Text(
            'Changes close four hours before the visit. Please call us.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
      ],
    );
  }
}
