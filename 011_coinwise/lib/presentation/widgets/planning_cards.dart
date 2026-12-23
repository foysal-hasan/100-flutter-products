import 'dart:math' as math;

import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/money.dart';
import '../../domain/period.dart';
import '../../domain/recurring.dart';
import '../../domain/wallet.dart';
import '../books_context.dart';

/// Spendable money after card debt and the bills left in the period.
class SafeToSpendCard extends StatelessWidget {
  const SafeToSpendCard({super.key, required this.books, required this.period});

  final Books books;
  final Period period;

  double _total(bool Function(Wallet w) test) => sumCents([
    for (final w in books.activeWallets)
      if (test(w)) books.balance(w),
  ]);

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final cash = _total(
      (w) => w.type == WalletType.checking || w.type == WalletType.cash,
    );
    final owed = math.min(0.0, _total((w) => w.isCredit)).abs();
    final bills = books.billsUntil(period.end);
    final safe = cents(cash - owed - bills);
    final days = period.remainingDays(DateTime.now());
    const onTone = Colors.white;
    void explain() => context.sheet<void>(
      (context) => _SafeBreakdown(
        rows: [
          ('In checking and cash', cash),
          ('Card debt', -owed),
          ('Bills due before ${Fmt.dayMonth(period.end)}', -bills),
        ],
        total: safe,
      ),
    );
    return Card(
      color: const Color(0xFF0B7A5C),
      child: InkWell(
        onTap: explain,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Safe to spend',
                      style: context.text.bodyMedium?.copyWith(color: onTone),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        prefs.money(safe),
                        style: context.text.headlineSmall?.copyWith(
                          color: onTone,
                        ),
                      ),
                    ),
                    Text(
                      safe > 0
                          ? '${prefs.money(safe / days)} a day for $days '
                                '${days == 1 ? 'day' : 'days'}'
                          : 'Bills and card debt exceed your cash',
                      style: context.text.bodySmall?.copyWith(color: onTone),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.info_outline_rounded, color: onTone),
            ],
          ),
        ),
      ),
    );
  }
}

class _SafeBreakdown extends StatelessWidget {
  const _SafeBreakdown({required this.rows, required this.total});

  final List<(String, double)> rows;
  final double total;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How this is calculated', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final (label, value) in [...rows, ('Safe to spend', total)]) ...[
          if (label == 'Safe to spend') const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(child: Text(label, style: context.text.bodyLarge)),
                Text(prefs.money(value), style: context.text.titleMedium),
              ],
            ),
          ),
        ],
        Text(
          'Savings accounts are left out. Income that has not arrived yet is '
          'not counted.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Bills that need a confirmation, collapsed into one row.
class WaitingCard extends StatelessWidget {
  const WaitingCard({super.key, required this.rules, required this.onTap});

  final List<RecurringRule> rules;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
    child: Row(
      children: [
        Icon(Icons.pending_actions_rounded, color: context.colors.error),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${rules.length} due, waiting for you',
                style: context.text.titleSmall,
              ),
              Text(
                rules.map((r) => r.title).join(', '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
