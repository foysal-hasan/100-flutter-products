import 'package:vaultbank/core/core.dart';

import '../../domain/money.dart';
import '../../domain/payment.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';
import '../widgets/home_sections.dart';
import '../widgets/transaction_tile.dart';
import 'payee_form_page.dart';
import 'schedule_form_page.dart';
import 'send_page.dart';

/// One payee with totals, scheduled payments and history.
class PayeePage extends StatelessWidget {
  const PayeePage({super.key, required this.payeeId});

  final String payeeId;

  Future<void> _delete(BuildContext context, Payee payee) async {
    final cubit = context.read<CollectionCubit<Payee>>();
    if (!await cubit.remove(payee.id) || !context.mounted) return;
    context
      ..undoable('${payee.name} removed', () => cubit.add(payee))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final payee = bank.payee(payeeId);
    if (payee == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This payee was removed',
        ),
      );
    }
    final history = bank.paymentsTo(payeeId);
    final scheduled = bank.scheduled
        .where((s) => s.payeeId == payeeId)
        .toList();
    final now = DateTime.now();
    final coolsAt = payee.addedAt.add(PaymentPolicy.coolingPeriod);
    final thisYear = -sumCents(
      history.where((t) => t.date.year == now.year).map((t) => t.amount),
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: payee.isFavourite ? 'Remove favourite' : 'Make favourite',
            onPressed: () => context.read<CollectionCubit<Payee>>().update(
              payee.copyWith(isFavourite: !payee.isFavourite),
            ),
            icon: Icon(
              payee.isFavourite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: payee.isFavourite ? const Color(0xFFFCA311) : null,
            ),
          ),
          IconButton(
            tooltip: 'Edit payee',
            onPressed: () => context.push<void>(PayeeFormPage(payee: payee)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove payee',
            onPressed: scheduled.isEmpty
                ? () => _delete(context, payee)
                : () => context.toast('Cancel the scheduled payments first'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Center(child: Avatar(payee.name, size: 76)),
          const SizedBox(height: Gap.md),
          Text(
            payee.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            '${payee.bank}, account ${payee.number}',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(ScheduleFormPage(payeeId: payeeId)),
                  child: const Text('Schedule'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      context.push<void>(SendPage(payeeId: payeeId)),
                  child: const Text('Send money'),
                ),
              ),
            ],
          ),
          if (coolsAt.isAfter(now)) ...[
            const SizedBox(height: Gap.md),
            AppCard(
              child: Row(
                children: [
                  const Icon(Icons.shield_outlined, size: 21),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(
                      'New payee: up to '
                      '${Fmt.money(PaymentPolicy.newPayeeCap, decimals: 0)} '
                      'per payment until ${Fmt.weekday(coolsAt)}, '
                      '${Fmt.time(coolsAt)}.',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Gap.md),
          DetailCard(
            rows: [
              DetailRow('Paid this year', Fmt.money(thisYear)),
              DetailRow('Payments', '${history.length}'),
              DetailRow('Added', Fmt.date(payee.addedAt)),
            ],
          ),
          if (scheduled.isNotEmpty) ...[
            const SectionHeader('Scheduled'),
            for (final s in scheduled)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: ScheduledTile(s, bank: bank),
              ),
          ],
          const SectionHeader('History'),
          if (history.isEmpty)
            Text(
              'You have not paid ${payee.name} yet.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final t in history)
            TransactionTile(
              t,
              detail: [
                Fmt.date(t.date),
                if (t.note.isNotEmpty) t.note,
              ].join(' · '),
            ),
        ],
      ),
    );
  }
}
