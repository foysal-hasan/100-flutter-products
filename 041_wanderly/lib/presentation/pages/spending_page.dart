import 'package:flutter/services.dart';
import 'package:wanderly/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/expense_tile.dart';
import '../widgets/kinds.dart';
import 'expense_form_page.dart';
import 'expenses_page.dart';
import 'travellers_page.dart';

/// Actual spending against the budget: a tab with a trip picker, or the page of
/// a fixed [tripId].
class SpendingPage extends StatefulWidget {
  const SpendingPage({super.key, this.tripId});

  final String? tripId;

  @override
  State<SpendingPage> createState() => _SpendingPageState();
}

class _SpendingPageState extends State<SpendingPage> {
  late String? _id = widget.tripId;

  Trip _current(List<Trip> trips) {
    final now = DateTime.now();
    final open = trips.where((t) => !t.isPast(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return trips.where((t) => t.id == _id).firstOrNull ??
        open.firstOrNull ??
        trips.first;
  }

  Future<void> _export(Trip trip) async {
    final ledger = Ledger.of(trip, context.read<ExpenseCubit>().items);
    await Clipboard.setData(ClipboardData(text: ledger.toCsv()));
    if (mounted) {
      context.toast('${ledger.spending.length} expenses copied as CSV');
    }
  }

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripCubit>().items;
    final trip = trips.isEmpty ? null : _current(trips);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending'),
        actions: [
          if (trip != null)
            IconButton(
              tooltip: 'Copy as CSV',
              onPressed: () => _export(trip),
              icon: const Icon(Icons.table_view_outlined),
            ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: trip == null
          ? null
          : FloatingActionButton.extended(
              heroTag: 'addExpense${widget.tripId}',
              onPressed: () =>
                  context.push<void>(ExpenseFormPage(tripId: trip.id)),
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
            ),
      body: CollectionView<Trip>(
        empty: const EmptyState(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Plan a trip first',
          message: 'Spending is tracked per trip.',
        ),
        builder: (context, trips) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            if (widget.tripId == null) ...[
              ChoiceChips<String>(
                values: [for (final t in trips) t.id],
                selected: trip!.id,
                labelOf: (id) => trips.firstWhere((t) => t.id == id).title,
                onSelected: (id) => setState(() => _id = id),
              ),
              const SizedBox(height: 18),
            ],
            _SpendingBody(trip!),
          ],
        ),
      ),
    );
  }
}

class _SpendingBody extends StatelessWidget {
  const _SpendingBody(this.trip);

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final ledger = context.watchLedger(trip);
    final recent = filterExpenses(ledger.expenses).take(4);
    final open = ledger.settlements.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Summary(ledger),
        if (open > 0) ...[
          const SizedBox(height: 12),
          AppCard(
            onTap: () => context.push<void>(TravellersPage(tripId: trip.id)),
            child: Row(
              children: [
                const Icon(Icons.handshake_outlined, color: Color(0xFF8B5CF6)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    open == 1
                        ? '1 repayment to settle up'
                        : '$open repayments to settle up',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
        const SectionHeader('Spent and planned'),
        AppCard(
          child: Column(
            spacing: 16,
            children: [
              for (final kind in ActivityKind.values)
                _CategoryBar(ledger: ledger, kind: kind),
            ],
          ),
        ),
        SectionHeader(
          'Latest',
          actionLabel: ledger.expenses.isEmpty ? null : 'See all',
          onAction: () => context.push<void>(ExpensesPage(tripId: trip.id)),
        ),
        if (ledger.expenses.isEmpty)
          const Text('No expenses yet. Add the first one after booking.'),
        for (final e in recent) ExpenseTile(expense: e, trip: trip),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.ledger);

  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    final trip = ledger.trip;
    final isOver = ledger.leftCents < 0;
    final allowance = ledger.allowanceCents(DateTime.now());
    final tone = isOver ? context.colors.error : context.colors.primary;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          ProgressRing(
            value: ledger.used,
            size: 116,
            color: tone,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(Fmt.percent(ledger.used), style: context.text.titleLarge),
                Text('used', style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: Text(
                    cents(ledger.totalCents, trip.currency, exact: false),
                    style: context.text.headlineMedium,
                  ),
                ),
                Text('spent of ${money(trip.budget, trip.currency)}'),
                const SizedBox(height: 10),
                Text(
                  isOver
                      ? '${cents(-ledger.leftCents, trip.currency, exact: false)} over budget'
                      : allowance == null
                      ? '${cents(ledger.leftCents, trip.currency, exact: false)} under budget'
                      : '${cents(allowance, trip.currency, exact: false)} a day left',
                  style: context.text.titleSmall?.copyWith(color: tone),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.ledger, required this.kind});

  final Ledger ledger;
  final ActivityKind kind;

  @override
  Widget build(BuildContext context) {
    final spent = ledger.categoryCents(kind);
    final currency = ledger.trip.currency;
    final share = ledger.totalCents == 0 ? 0.0 : spent / ledger.totalCents;
    return Row(
      children: [
        Icon(kind.icon, color: kind.color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(kind.label, style: context.text.titleSmall),
                  ),
                  Text(
                    cents(spent, currency, exact: false),
                    style: context.text.titleSmall,
                  ),
                ],
              ),
              LinearProgressIndicator(
                value: share,
                minHeight: 6,
                color: kind.color,
                backgroundColor: kind.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(9),
              ),
              Text(
                '${money(ledger.trip.costOf(kind), currency)} in the itinerary',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
