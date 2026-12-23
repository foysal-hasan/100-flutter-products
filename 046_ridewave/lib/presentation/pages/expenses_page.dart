import 'package:flutter/services.dart';
import 'package:ridewave/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../widgets/trip_rows.dart';

/// Monthly report of business trips with CSV export.
class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  Future<void> _export(List<Ride> rides) async {
    await Clipboard.setData(ClipboardData(text: expenseCsv(rides, _month)));
    if (mounted) context.toast('CSV copied to the clipboard');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Business expenses')),
    body: CollectionView<Ride>(
      builder: (context, all) {
        final rides = businessRides(all, _month);
        final total = rides.fold(0, (sum, r) => sum + r.total);
        final now = DateTime.now();
        final isCurrent = _month == DateTime(now.year, now.month);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  Fmt.pattern('MMMM y', _month),
                  style: context.text.titleMedium,
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: isCurrent ? null : () => _shift(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(cents(total), style: context.text.displaySmall),
                  Text(
                    '${rides.length} business trip'
                    '${rides.length == 1 ? '' : 's'}, tips included',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  FilledButton.icon(
                    onPressed: rides.isEmpty ? null : () => _export(all),
                    icon: const Icon(Icons.table_view_outlined, size: 20),
                    label: const Text('Copy as CSV'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.lg),
            if (rides.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: EmptyState(
                  icon: Icons.work_outline_rounded,
                  title: 'No business trips',
                  message:
                      'Switch a ride to Business before you request it, or '
                      'mark it on the receipt.',
                ),
              ),
            for (final ride in rides.reversed) RideRow(ride: ride),
          ],
        );
      },
    ),
  );
}
