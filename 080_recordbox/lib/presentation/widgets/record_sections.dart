import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../cubits/crate_prefs.dart';
import '../pages/shelf_page.dart';

/// Who has the record and until when.
class RecordLoanNotice extends StatelessWidget {
  const RecordLoanNotice({super.key, required this.loan});

  final Loan loan;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isLate = loan.isOverdue(now);
    return AppCard(
      child: Row(
        children: [
          Avatar(loan.borrower, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('With ${loan.borrower}', style: context.text.titleMedium),
                Text(
                  isLate
                      ? '${loan.daysLate(now)} days late'
                      : 'Due ${Fmt.weekday(loan.dueAt)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: isLate ? context.colors.error : null,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => context.markReturned(loan),
            child: const Text('Returned'),
          ),
        ],
      ),
    );
  }
}

/// Estimated value, gain and condition.
class RecordValueCard extends StatelessWidget {
  const RecordValueCard({super.key, required this.record});

  final VinylRecord record;

  @override
  Widget build(BuildContext context) {
    final gain = record.valueCents - record.paidCents;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  context.money(record.valueCents),
                  style: context.text.headlineMedium,
                ),
              ),
              Text(
                '${gain >= 0 ? 'up' : 'down'} ${context.money(gain.abs())}',
                style: context.text.titleSmall?.copyWith(
                  color: gain >= 0 ? context.positive : context.colors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Paid ${context.money(record.paidCents)} in '
            '${Fmt.pattern('MMMM y', record.acquiredAt)}. A mint copy goes for '
            '${context.money(record.mintCents)}.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          for (final (label, grade) in [
            ('Disc', record.media),
            ('Sleeve', record.sleeve),
          ])
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  SizedBox(width: 56, child: Text(label)),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: 1 - grade.index / (Grade.values.length - 1),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ),
                  SizedBox(
                    width: 118,
                    child: Text(
                      grade.label,
                      textAlign: TextAlign.end,
                      style: context.text.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Cleaning status and shelf.
class RecordCare extends StatelessWidget {
  const RecordCare({super.key, required this.crate, required this.record});

  final Crate crate;
  final VinylRecord record;

  @override
  Widget build(BuildContext context) {
    final every = context.watch<CratePrefsCubit>().state.cleanEvery;
    final since = crate.spinsSinceCleaning(record);
    final shelf = crate.shelf(record.shelfId);
    final isDue = crate.needsCleaning(record, every);
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.water_drop_outlined,
            color: isDue ? context.colors.error : null,
          ),
          title: Text(
            record.cleanedAt == null
                ? 'Never cleaned here'
                : 'Cleaned ${Fmt.date(record.cleanedAt!)}',
          ),
          subtitle: Text(
            isDue
                ? '$since spins since then. Time for a clean.'
                : '$since of $every spins until the next clean',
          ),
          trailing: TextButton(
            onPressed: () => context.markCleaned(record),
            child: const Text('Cleaned'),
          ),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.shelves),
          title: Text(shelf?.name ?? 'Not on a shelf'),
          subtitle: shelf == null
              ? const Text('Edit the record to file it')
              : null,
          trailing: shelf == null
              ? null
              : const Icon(Icons.chevron_right_rounded),
          onTap: shelf == null
              ? null
              : () => context.push<void>(ShelfPage(id: shelf.id)),
        ),
      ],
    );
  }
}

/// Listens and past loans, newest first.
class RecordHistory extends StatelessWidget {
  const RecordHistory({super.key, required this.crate, required this.record});

  final Crate crate;
  final VinylRecord record;

  @override
  Widget build(BuildContext context) {
    final spins = crate.spinsOf(record.id);
    final past = crate.loansOf(record.id).where((l) => !l.isOut).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          spins.isEmpty
              ? 'Never played'
              : spins.length == 1
              ? '1 spin'
              : '${spins.length} spins',
        ),
        for (final spin in spins.take(5))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Expanded(child: Text(Fmt.weekday(spin.at))),
                Text(
                  'Side ${spin.sides.join(', ')}, '
                  '${(spin.seconds / 60).round()} min',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        if (past.isNotEmpty) const SectionHeader('Past loans'),
        for (final loan in past)
          Text(
            '${loan.borrower}, ${Fmt.dayMonth(loan.lentAt)} to '
            '${Fmt.date(loan.returnedAt!)}'
            '${loan.note.isEmpty ? '' : '\n${loan.note}'}',
            style: context.text.bodyMedium?.copyWith(height: 1.5),
          ),
      ],
    );
  }
}
