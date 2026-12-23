import 'package:budgetbee/core/core.dart';

import '../../domain/bill.dart';
import '../../domain/budget.dart';
import '../../domain/insights.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../cubits/month_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/bill_tile.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import '../widgets/move_form.dart';
import '../widgets/move_tile.dart';
import '../widgets/spend_tile.dart';
import 'envelope_edit_page.dart';
import 'spend_edit_page.dart';

class EnvelopeDetailPage extends StatelessWidget {
  const EnvelopeDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final month = context.watch<MonthCubit>().state;
    final status = book.month(month).of(id);
    if (status == null) return const GonePage(what: 'Envelope');
    final envelope = status.envelope;
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final spends = const SpendFilter()
        .apply(book.spends, now)
        .where((s) => s.splits.any((p) => p.envelopeId == id))
        .toList();
    final moves =
        book.moves.where((m) => m.fromId == id || m.toId == id).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final bills = context
        .watchAll<Bill>()
        .where((b) => b.envelopeId == id)
        .toList();
    final trend = spendingTrend(book, month, envelopeId: id);
    final upcoming = upcomingFor(id, bills, now);
    return Scaffold(
      appBar: AppBar(
        title: Text(envelope.name),
        actions: [
          IconButton(
            tooltip: 'Edit envelope',
            onPressed: () =>
                context.push<void>(EnvelopeEditPage(existing: envelope)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Balance(status: status, month: month),
          const SizedBox(height: 14),
          if (isCurrent && status.available < 0)
            Notice(
              'Cover ${context.money(-status.available)} from another envelope',
              icon: Icons.healing_rounded,
              color: context.colors.error,
              onTap: () => context.sheet<void>(
                (_) => MoveForm(toId: id, amount: -status.available),
              ),
            )
          else if (isCurrent && upcoming > status.available)
            Notice(
              '${context.money(upcoming)} in bills is still due this month, more than this envelope holds',
              icon: Icons.event_busy_rounded,
              color: context.colors.error,
              onTap: () => context.sheet<void>(
                (_) => MoveForm(toId: id, amount: upcoming - status.available),
              ),
            )
          else if (isCurrent && status.available > 0 && envelope.goal == null)
            Notice(
              '${context.money(status.perDay(now))} a day lasts until month end',
              icon: Icons.today_rounded,
            ),
          const SizedBox(height: 14),
          ListCard(
            children: [
              InfoRow(
                label: 'Carried over',
                value: context.money(status.carried),
              ),
              InfoRow(label: 'Assigned', value: context.money(status.assigned)),
              InfoRow(label: 'Spent', value: context.money(status.spent)),
              InfoRow(
                label: 'Unspent money',
                value: envelope.rollover
                    ? 'Stays here next month'
                    : 'Returns to the pool',
              ),
            ],
          ),
          if (trend.any((m) => m.$2 > 0)) ...[
            const SectionHeader('Month by month'),
            BarChart(
              height: 150,
              color: toneOf(context, envelope),
              highlight: trend.length - 1,
              format: (v) =>
                  context.read<PrefsCubit>().state.symbol +
                  Fmt.compact(v.round()),
              points: [
                for (final (date, value) in trend)
                  ChartPoint(Fmt.pattern('MMM', date), value),
              ],
            ),
          ],
          if (bills.isNotEmpty) ...[
            const SectionHeader('Bills'),
            ListCard(
              indent: 70,
              children: [
                for (final bill in bills)
                  BillTile(bill: bill, envelope: envelope),
              ],
            ),
          ],
          const SectionHeader('Spending'),
          if (spends.isEmpty)
            const Text('Nothing spent from this envelope yet.')
          else
            ListCard(
              indent: 70,
              children: [
                for (final s in spends.take(12))
                  SpendTile(
                    spend: s,
                    envelopes: book.envelopes,
                    envelopeId: id,
                    showDate: true,
                  ),
              ],
            ),
          if (moves.isNotEmpty) ...[
            const SectionHeader('Moved money'),
            ListCard(
              indent: 70,
              children: [
                for (final m in moves)
                  MoveTile(move: m, envelopes: book.envelopes, viewedFrom: id),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: envelope.archived
          ? null
          : BottomBar(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: status.available > 0 && isCurrent
                          ? () =>
                                context.sheet<void>((_) => MoveForm(fromId: id))
                          : null,
                      child: const Text('Move out'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          context.push<void>(SpendEditPage(envelopeId: id)),
                      child: const Text('Spend'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.status, required this.month});

  final EnvelopeStatus status;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final envelope = status.envelope;
    final goal = envelope.goal;
    final over = status.available < 0;
    final tone = over ? context.colors.error : toneOf(context, envelope);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        spacing: 20,
        children: [
          ProgressRing(
            value: goal == null
                ? status.usedRatio
                : goal <= 0
                ? 0
                : status.available / goal,
            size: 104,
            thickness: 12,
            color: tone,
            child: Icon(iconFor(envelope), color: tone, size: 34),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  over
                      ? 'Overspent in ${Fmt.pattern('MMMM', month)}'
                      : 'Available in ${Fmt.pattern('MMMM', month)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  child: Text(
                    context.money(status.available.abs()),
                    style: context.text.headlineMedium?.copyWith(
                      color: over ? context.colors.error : null,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  goal == null
                      ? '${Fmt.percent(status.usedRatio)} of ${context.money(status.funded)} used'
                      : '${Fmt.percent(goal <= 0 ? 0 : status.available / goal)} of the ${context.money(goal, exact: false)} goal',
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
