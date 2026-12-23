import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/field.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../widgets/hours_sheet.dart';
import 'opportunity_page.dart';

/// Everything about one booking: status, times, what to bring, and actions.
class ShiftPage extends StatelessWidget {
  const ShiftPage({super.key, required this.commitmentId});

  final String commitmentId;

  @override
  Widget build(BuildContext context) {
    final field = context.watchField();
    final c = field.commitments.where((x) => x.id == commitmentId).firstOrNull;
    if (c == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'You are not on this shift',
        ),
      );
    }
    final now = DateTime.now();
    final opportunity = field.opportunity(c.opportunityId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shift'),
        actions: [
          if (c.isDone && !c.isApproved(now))
            IconButton(
              tooltip: 'Change hours',
              onPressed: () => showHoursSheet(context, c),
              icon: const Icon(Icons.edit_outlined),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Ticket(commitment: c, place: opportunity?.place),
          const SizedBox(height: Gap.lg),
          _Actions(commitment: c, field: field, now: now),
          if (c.impact > 0) ...[
            const SizedBox(height: Gap.lg),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.cause.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(Icons.eco_rounded, color: c.cause.color),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      '${c.isDone ? '' : 'About '}${Fmt.number(c.impact)} ${c.impactUnit}',
                      style: context.text.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (c.note.isNotEmpty) ...[
            const SectionHeader('Your note'),
            Text(c.note, style: context.text.bodyLarge),
          ],
          if (!c.isDone && (opportunity?.bring.isNotEmpty ?? false)) ...[
            const SectionHeader('Bring along'),
            for (final item in opportunity!.bring)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: context.colors.primary,
                    ),
                    const SizedBox(width: Gap.md),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
          ],
          if (opportunity != null) ...[
            const SizedBox(height: Gap.lg),
            OutlinedButton(
              onPressed: () => context.push<void>(
                OpportunityPage(opportunityId: opportunity.id),
              ),
              child: const Text('About this activity'),
            ),
          ],
        ],
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.commitment, required this.place});

  final Commitment commitment;
  final String? place;

  String _status(DateTime now) => switch (commitment.status) {
    CommitmentStatus.waiting => 'Number ${commitment.waitPosition} in line',
    CommitmentStatus.booked =>
      commitment.end.isAfter(now) ? 'Booked' : 'Waiting for your hours',
    CommitmentStatus.checkedIn =>
      'Checked in at ${Fmt.time(commitment.checkedInAt!)}',
    CommitmentStatus.submitted =>
      commitment.isApproved(now) ? 'Reviewed' : 'In review',
    CommitmentStatus.cancelled =>
      commitment.isLateCancel ? 'Cancelled late' : 'Cancelled',
  };

  @override
  Widget build(BuildContext context) {
    final c = commitment;
    const ink = Colors.white;
    return ArtTile(
      color: c.cause.color,
      seed: c.title.hashCode % 89,
      radius: 24,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  _status(DateTime.now()),
                  style: context.text.labelMedium?.copyWith(
                    color: c.cause.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: Gap.xl),
              Text(
                c.title,
                style: context.text.headlineSmall?.copyWith(color: ink),
              ),
              Text(c.group),
              const SizedBox(height: Gap.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${Fmt.weekday(c.start)}\n${Fmt.time(c.start)} to ${Fmt.time(c.end)}',
                      style: context.text.titleMedium?.copyWith(color: ink),
                    ),
                  ),
                  Text(
                    '${hoursText(c.hours)} h',
                    style: context.text.headlineSmall?.copyWith(color: ink),
                  ),
                ],
              ),
              if (place != null) ...[
                const SizedBox(height: Gap.sm),
                Row(
                  children: [
                    const Icon(Icons.place_rounded, size: 18, color: ink),
                    const SizedBox(width: 6),
                    Expanded(child: Text(place!)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.commitment,
    required this.field,
    required this.now,
  });

  final Commitment commitment;
  final Field field;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = commitment;
    final isOver = !c.end.isAfter(now);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final cancel = TextButton(
      onPressed: () => context.cancelShift(c),
      child: Text(
        c.status == CommitmentStatus.waiting
            ? 'Leave the waiting list'
            : 'Give up my place',
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (c.status) {
        CommitmentStatus.booked when isOver => [
          FilledButton(
            onPressed: () => showHoursSheet(context, c),
            child: const Text('Confirm hours'),
          ),
        ],
        CommitmentStatus.booked => [
          FilledButton.icon(
            onPressed: checkInProblem(c, now) == null
                ? () => context.checkIn(c)
                : null,
            icon: const Icon(Icons.login_rounded),
            label: const Text('Check in'),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            checkInProblem(c, now) ?? 'You can check in now',
            textAlign: TextAlign.center,
            style: muted,
          ),
          cancel,
          Text(
            isLateCancel(c, now)
                ? 'Less than 24 hours to go. Cancelling now counts as late.'
                : 'Free until ${Fmt.weekday(c.start.subtract(freeCancellation))}, ${Fmt.time(c.start)}',
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
        CommitmentStatus.checkedIn => [
          FilledButton.icon(
            onPressed: () =>
                showHoursSheet(context, c, hours: workedHours(c, now)),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Check out'),
          ),
        ],
        CommitmentStatus.waiting => [
          if (canClaim(c, field.shift(c.opportunityId, c.shiftId), now))
            FilledButton(
              onPressed: () => context.claimPlace(c),
              child: const Text('A place opened. Take it'),
            )
          else
            Text(
              'We tell you here when enough places open up.',
              textAlign: TextAlign.center,
              style: muted,
            ),
          cancel,
        ],
        CommitmentStatus.submitted => [
          Text(
            c.isApproved(now)
                ? 'These hours count for your certificate.'
                : '${c.group} can still object. You can change the hours until then.',
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
        CommitmentStatus.cancelled => [
          Text(
            'You gave up this place.',
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
      },
    );
  }
}
