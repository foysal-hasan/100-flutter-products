import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/field.dart';
import '../field_actions.dart';
import '../field_scope.dart';
import '../widgets/hours_sheet.dart';
import 'opportunity_page.dart';
import 'shift_page.dart';

class ShiftsPage extends StatelessWidget {
  const ShiftsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your shifts')),
    body: CollectionView<Commitment>(
      builder: (context, items) {
        final now = DateTime.now();
        final field = context.watchField();
        List<Commitment> pick(bool Function(Commitment c) test) =>
            items.where(test).toList()
              ..sort((a, b) => a.start.compareTo(b.start));
        final toConfirm = pick((c) => c.isActive && !c.end.isAfter(now));
        final booked = pick((c) => c.isActive && c.end.isAfter(now));
        final waiting = pick(
          (c) => c.status == CommitmentStatus.waiting && c.start.isAfter(now),
        );
        final hosted = field.hosted.toList();
        if (toConfirm.isEmpty &&
            booked.isEmpty &&
            waiting.isEmpty &&
            hosted.isEmpty) {
          return EmptyState(
            icon: Icons.event_available_rounded,
            title: 'No shifts booked',
            message: 'Find something that suits your week.',
            actionLabel: 'Discover',
            onAction: () => AppShell.goTo(context, 1),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            if (toConfirm.isNotEmpty) const SectionHeader('How did it go?'),
            for (final c in toConfirm)
              _ShiftCard(
                commitment: c,
                action: FilledButton(
                  onPressed: () => showHoursSheet(context, c),
                  child: const Text('Confirm hours'),
                ),
              ),
            if (booked.isNotEmpty) const SectionHeader('Booked'),
            for (final c in booked)
              _ShiftCard(
                commitment: c,
                action: checkInProblem(c, now) == null
                    ? FilledButton(
                        onPressed: () => context.checkIn(c),
                        child: const Text('Check in'),
                      )
                    : null,
              ),
            if (waiting.isNotEmpty) const SectionHeader('Waiting list'),
            for (final c in waiting)
              _ShiftCard(
                commitment: c,
                action:
                    canClaim(c, field.shift(c.opportunityId, c.shiftId), now)
                    ? FilledButton(
                        onPressed: () => context.claimPlace(c),
                        child: const Text('A place opened. Take it'),
                      )
                    : null,
              ),
            if (hosted.isNotEmpty) const SectionHeader('Organised by you'),
            for (final o in hosted)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: o.cause.color,
                  child: Icon(o.cause.icon, size: 20, color: Colors.white),
                ),
                title: Text(o.title),
                subtitle: Text(_hostedLine(field, o.id, now)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push<void>(OpportunityPage(opportunityId: o.id)),
              ),
          ],
        );
      },
    ),
  );

  static String _hostedLine(Field field, String id, DateTime now) {
    final o = field.opportunity(id)!;
    final open = [
      for (final s in o.shifts)
        if (s.end.isBefore(now))
          ...field.rosterOf(s.id).where((x) => x.attended == null),
    ].length;
    if (open > 0) {
      return '$open ${open == 1 ? 'person' : 'people'} to check';
    }
    final next = o.upcoming(now).firstOrNull;
    return next == null
        ? 'No shifts planned'
        : '${Fmt.weekday(next.start)}, ${field.rosterOf(next.id).length} signed up';
  }
}

class _ShiftCard extends StatelessWidget {
  const _ShiftCard({required this.commitment, this.action});

  final Commitment commitment;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = commitment;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(ShiftPage(commitmentId: c.id)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 68,
                color: c.cause.color,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${c.start.day}',
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    Text(
                      Fmt.pattern('MMM', c.start),
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: context.text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.pattern('EEEE', c.start)}, ${Fmt.time(c.start)} to ${Fmt.time(c.end)}',
                        style: context.text.bodyMedium,
                      ),
                      Text(
                        c.status == CommitmentStatus.waiting
                            ? 'Number ${c.waitPosition} in line'
                            : c.status == CommitmentStatus.checkedIn
                            ? 'Checked in at ${Fmt.time(c.checkedInAt!)}'
                            : c.group,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (action != null) ...[
                        const SizedBox(height: Gap.md),
                        SizedBox(width: double.infinity, child: action),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
