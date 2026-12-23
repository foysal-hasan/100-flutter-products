import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';
import '../widgets/vinyl.dart';
import 'loan_form_page.dart';
import 'record_page.dart';

class LoansPage extends StatelessWidget {
  const LoansPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Loans'),
      actions: [
        IconButton(
          tooltip: 'Lend a record',
          onPressed: () => context.push<void>(const LoanFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Loan>(
      empty: EmptyState(
        icon: Icons.handshake_outlined,
        title: 'Every record is home',
        message: 'Lend one and we remember who has it.',
        actionLabel: 'Lend a record',
        onAction: () => context.push<void>(const LoanFormPage()),
      ),
      builder: (context, loans) {
        final crate = context.watchCrate();
        final out = loans.where((l) => l.isOut).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
        final back = loans.where((l) => !l.isOut).toList()
          ..sort((a, b) => b.returnedAt!.compareTo(a.returnedAt!));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text(
              out.isEmpty
                  ? 'Every record is home'
                  : out.length == 1
                  ? '1 record is out'
                  : '${out.length} records are out',
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 12),
            for (final loan in out)
              if (crate.record(loan.recordId) case final record?)
                _LoanCard(loan: loan, record: record),
            if (back.isNotEmpty) const SectionHeader('Returned'),
            for (final loan in back)
              if (crate.record(loan.recordId) case final record?)
                RecordTile(
                  record: record,
                  subtitle:
                      '${loan.borrower}, back ${Fmt.date(loan.returnedAt!)}',
                ),
          ],
        );
      },
    ),
  );
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan, required this.record});

  final Loan loan;
  final VinylRecord record;

  void _extend(BuildContext context) {
    final loans = context.read<CollectionCubit<Loan>>();
    final today = DateTime.now().dateOnly;
    final from = loan.dueAt.isBefore(today) ? today : loan.dueAt;
    final due = DateTime(from.year, from.month, from.day + 7);
    loans.update(loan.copyWith(dueAt: due));
    context.undoable('Now due ${Fmt.weekday(due)}', () => loans.update(loan));
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final late = loan.daysLate(now);
    final isLate = loan.isOverdue(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
        onTap: () => context.push<void>(RecordPage(id: record.id)),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 84,
                  child: RecordCover(record: record),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.title, style: context.text.titleMedium),
                      Text('With ${loan.borrower}'),
                      const SizedBox(height: 6),
                      Text(
                        isLate
                            ? late == 1
                                  ? '1 day late'
                                  : '$late days late'
                            : late == 0
                            ? 'Due today'
                            : 'Due in ${-late} days',
                        style: context.text.titleSmall?.copyWith(
                          color: isLate ? context.colors.error : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (loan.note.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(loan.note, style: context.text.bodyMedium),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _extend(context),
                  child: const Text('One more week'),
                ),
                TextButton(
                  onPressed: () => context.markReturned(loan),
                  child: const Text('Returned'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
