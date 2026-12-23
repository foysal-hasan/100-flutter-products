import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/field.dart';
import '../../domain/opportunity.dart';
import '../field_actions.dart';
import '../pages/shift_page.dart';

/// One shift of an opportunity with places left and the fitting button.
class ShiftRow extends StatelessWidget {
  const ShiftRow({
    super.key,
    required this.opportunity,
    required this.shift,
    required this.field,
  });

  final Opportunity opportunity;
  final Shift shift;
  final Field field;

  @override
  Widget build(BuildContext context) {
    final mine = field.commitmentFor(shift.id);
    final isBooked = mine?.isActive ?? false;
    final free = shift.free - (isBooked ? 1 : 0);
    final taken = shift.taken + (isBooked ? 1 : 0);
    final fits = field.profile.isFree(shift);
    final isHost = opportunity.hostId == field.meId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: mine == null
            ? null
            : () => context.push<void>(ShiftPage(commitmentId: mine.id)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${Fmt.weekday(shift.start)}, ${Fmt.time(shift.start)}',
                    style: context.text.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 5,
                      value: shift.capacity == 0 ? 0 : taken / shift.capacity,
                      color: opportunity.cause.color,
                      backgroundColor: opportunity.cause.color.withValues(
                        alpha: 0.14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      '${hoursText(shift.hours)} h',
                      free > 0
                          ? '$free of ${shift.capacity} places left'
                          : 'Full, ${shift.waiting} waiting',
                      if (fits) 'fits your week',
                    ].join(' · '),
                    maxLines: 2,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            if (isHost)
              Text('$taken in', style: context.text.titleSmall)
            else if (mine != null)
              Pill(switch (mine.status) {
                CommitmentStatus.waiting => 'Number ${mine.waitPosition}',
                _ => 'Booked',
              }, icon: Icons.check_rounded)
            else
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(76, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: () => context.signUp(opportunity, shift),
                child: Text(free > 0 ? 'Join' : 'Wait'),
              ),
          ],
        ),
      ),
    );
  }
}
