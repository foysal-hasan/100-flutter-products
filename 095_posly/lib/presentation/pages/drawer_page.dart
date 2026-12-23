import 'package:posly/core/core.dart';

import '../../domain/sale.dart';
import '../../domain/shift.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/drawer_sheets.dart';
import '../widgets/form_fields.dart';
import '../widgets/tone_pill.dart';

/// The current shift and the history of closed ones.
class DrawerPage extends StatelessWidget {
  const DrawerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<CollectionCubit<Sale>>().items;
    final current = context.openShift;
    final closed =
        context
            .watch<CollectionCubit<Shift>>()
            .items
            .where((s) => !s.isOpen)
            .toList()
          ..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Cash drawer')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          if (current == null)
            AppCard(
              child: Column(
                spacing: 12,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 44,
                    color: context.colors.onSurfaceVariant,
                  ),
                  Text('The drawer is closed', style: context.text.titleLarge),
                  FilledButton(
                    onPressed: () =>
                        context.sheet<void>((_) => const OpenDrawerSheet()),
                    child: const Text('Open drawer'),
                  ),
                ],
              ),
            )
          else
            ShiftCard(DrawerSummary(current, sales)),
          if (closed.isNotEmpty) ...[
            const SectionHeader('Earlier shifts'),
            RowGroup(
              children: [
                for (final s in closed.take(20))
                  _ShiftTile(DrawerSummary(s, sales)),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: current == null
          ? null
          : BottomBar(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.sheet<void>(
                        (_) => CashMovementSheet(
                          current,
                          expectedCents: DrawerSummary(
                            current,
                            sales,
                          ).expectedCents,
                        ),
                      ),
                      child: const Text('Cash in or out'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: () =>
                          context.push<void>(CountCashPage(shift: current)),
                      child: const Text('Close drawer'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ShiftTile extends StatelessWidget {
  const _ShiftTile(this.summary);

  final DrawerSummary summary;

  @override
  Widget build(BuildContext context) {
    final shift = summary.shift;
    return InfoTile(
      onTap: () => context.push<void>(ShiftPage(shiftId: shift.id)),
      leading: Avatar(shift.closedBy, size: 38),
      title: Fmt.weekday(shift.openedAt),
      subtitle:
          '${plural(summary.sales.length, 'sale')}, ${context.money(summary.totalCents)}',
      trailing: VariancePill(summary.varianceCents ?? 0),
    );
  }
}

class VariancePill extends StatelessWidget {
  const VariancePill(this.cents, {super.key});

  final int cents;

  @override
  Widget build(BuildContext context) => TonePill(
    cents == 0
        ? 'Exact'
        : '${context.money(cents.abs())} ${cents < 0 ? 'short' : 'over'}',
    color: cents == 0
        ? const Color(0xFF059669)
        : cents < 0
        ? const Color(0xFFDC2626)
        : const Color(0xFFD97706),
  );
}

/// Cash calculation of one shift.
class ShiftCard extends StatelessWidget {
  const ShiftCard(this.summary, {super.key});

  final DrawerSummary summary;

  @override
  Widget build(BuildContext context) {
    final shift = summary.shift;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF064E3B),
            borderRadius: BorderRadius.circular(18),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shift.isOpen
                      ? 'Open since ${Fmt.time(shift.openedAt)}, ${shift.openedBy}'
                      : '${Fmt.weekday(shift.openedAt)}, ${Fmt.time(shift.openedAt)} – ${Fmt.time(shift.closedAt!)}',
                ),
                const SizedBox(height: 6),
                FittedBox(
                  child: Text(
                    context.money(shift.countedCents ?? summary.expectedCents),
                    style: context.text.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(shift.isOpen ? 'should be in the drawer' : 'counted'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        RowGroup(
          children: [
            DetailRow('Float', context.money(shift.floatCents)),
            DetailRow(
              'Cash sales',
              '+${context.money(summary.cashSalesCents)}',
            ),
            if (summary.cashRefundCents > 0)
              DetailRow(
                'Cash refunds',
                '−${context.money(summary.cashRefundCents)}',
              ),
            for (final m in shift.movements)
              DetailRow(
                m.reason,
                '${m.cents < 0 ? '−' : '+'}${context.money(m.cents.abs())}',
              ),
            DetailRow(
              'Expected',
              context.money(summary.expectedCents),
              strong: true,
            ),
          ],
        ),
      ],
    );
  }
}

class ShiftPage extends StatelessWidget {
  const ShiftPage({super.key, required this.shiftId});

  final String shiftId;

  @override
  Widget build(BuildContext context) {
    final shift = context.watch<CollectionCubit<Shift>>().byId(shiftId);
    if (shift == null) return Scaffold(appBar: AppBar());
    final summary = DrawerSummary(
      shift,
      context.watch<CollectionCubit<Sale>>().items,
    );
    final difference = summary.varianceCents;
    int method(PaymentMethod m) => summary.sales
        .expand((s) => s.payments)
        .where((p) => p.method == m)
        .fold(0, (sum, p) => sum + p.cents);
    return Scaffold(
      appBar: AppBar(title: const Text('Shift report')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          ShiftCard(summary),
          if (difference != null) ...[
            const SizedBox(height: 14),
            AppCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Difference', style: context.text.titleMedium),
                        Muted('Closed by ${shift.closedBy}'),
                      ],
                    ),
                  ),
                  VariancePill(difference),
                ],
              ),
            ),
          ],
          if (shift.note.isNotEmpty) ...[
            const SizedBox(height: 14),
            Callout(shift.note, icon: Icons.sticky_note_2_outlined),
          ],
          const SectionHeader('All payments'),
          RowGroup(
            children: [
              for (final m in PaymentMethod.values)
                DetailRow(m.label, context.money(method(m))),
              DetailRow(
                plural(summary.sales.length, 'sale'),
                context.money(summary.totalCents),
                strong: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
