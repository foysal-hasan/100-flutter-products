import 'package:clinicly/core/core.dart';

import '../../domain/billing.dart';
import '../widgets/layout.dart';
import 'visit_page.dart';

class BillsPage extends StatelessWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Bills')),
    body: CollectionView<Bill>(
      empty: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No bills',
        message: 'You receive one after each visit.',
      ),
      builder: (context, bills) {
        final sorted = [...bills]
          ..sort((a, b) => b.issuedAt.compareTo(a.issuedAt));
        final open = sorted.where((b) => b.paidAt == null).toList();
        final paid = sorted.where((b) => b.paidAt != null).toList();
        final year = DateTime.now().year;
        final thisYear = paid.where((b) => b.paidAt!.year == year);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            AppCard(
              child: MetricGrid(
                columns: 2,
                metrics: [
                  Metric(label: 'To pay', value: Fmt.money(outstanding(bills))),
                  Metric(
                    label: 'Paid in $year',
                    value: Fmt.money(
                      thisYear.fold<double>(0, (s, b) => s + b.due),
                    ),
                  ),
                ],
              ),
            ),
            for (final (label, group) in [('Open', open), ('Paid', paid)])
              if (group.isNotEmpty) ...[
                SectionHeader(label),
                for (final bill in group)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BillRow(bill: bill),
                  ),
              ],
          ],
        );
      },
    ),
  );
}

class BillRow extends StatelessWidget {
  const BillRow({super.key, required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final status = bill.statusAt(DateTime.now());
    final (text, color) = switch (status) {
      BillStatus.paid => (
        'Paid ${Fmt.dayMonth(bill.paidAt!)}',
        context.colors.onSurfaceVariant,
      ),
      BillStatus.due => (
        'Due ${Fmt.dayMonth(bill.dueBy)}',
        context.colors.primary,
      ),
      BillStatus.overdue => (
        'Overdue since ${Fmt.dayMonth(bill.dueBy)}',
        context.colors.error,
      ),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.sheet<void>((_) => BillSheet(bill: bill)),
      child: Row(
        children: [
          TintedIcon(
            status == BillStatus.paid
                ? Icons.check_rounded
                : Icons.receipt_long_outlined,
            color: color,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  text,
                  style: context.text.bodySmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(Fmt.money(bill.due), style: context.text.titleMedium),
        ],
      ),
    );
  }
}

/// Breakdown and payment of one bill.
class BillSheet extends StatefulWidget {
  const BillSheet({super.key, required this.bill});

  final Bill bill;

  @override
  State<BillSheet> createState() => _BillSheetState();
}

class _BillSheetState extends State<BillSheet> {
  static const _methods = ['Card ending 4417', 'Bank transfer', 'At reception'];
  String _method = _methods.first;

  Future<void> _pay() async {
    final cubit = context.read<CollectionCubit<Bill>>();
    context.pop<void>();
    await cubit.update(widget.bill.paid(DateTime.now(), _method));
  }

  @override
  Widget build(BuildContext context) {
    final bill = widget.bill;
    final isPaid = bill.paidAt != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(bill.title, style: context.text.headlineSmall),
        Text('Issued ${Fmt.date(bill.issuedAt)}'),
        const SizedBox(height: 18),
        for (final (label, amount, isTotal) in [
          ('Price', bill.total, false),
          ('Insurance', -bill.covered, false),
          ('Your share', bill.due, true),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: isTotal
                        ? context.text.titleMedium
                        : context.text.bodyLarge,
                  ),
                ),
                Text(
                  Fmt.money(amount),
                  style: isTotal
                      ? context.text.titleLarge
                      : context.text.bodyLarge,
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        if (isPaid)
          Text(
            'Paid ${Fmt.date(bill.paidAt!)}, ${bill.method}',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          )
        else ...[
          ChoiceChips<String>(
            values: _methods,
            selected: _method,
            onSelected: (m) => setState(() => _method = m),
          ),
          const SizedBox(height: 6),
          Text(
            'Demo: the bill is marked as paid, no money moves.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _pay,
            child: Text('Pay ${Fmt.money(bill.due)}'),
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context
            ..pop<void>()
            ..push<void>(VisitPage(visitId: bill.appointmentId)),
          child: const Text('Open visit'),
        ),
      ],
    );
  }
}
