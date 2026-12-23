import 'package:vaultbank/core/core.dart';

import '../../domain/transaction.dart';
import '../bank_context.dart';
import '../widgets/fields.dart';

/// Reports a problem with a purchase, or shows the report that is open.
class DisputePage extends StatefulWidget {
  const DisputePage({super.key, required this.transactionId});

  final String transactionId;

  @override
  State<DisputePage> createState() => _DisputePageState();
}

class _DisputePageState extends State<DisputePage> {
  final _details = TextEditingController();
  DisputeReason _reason = DisputeReason.notMe;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit(BankTransaction t) async {
    if (_details.text.trim().length < 10) {
      setState(() => _error = 'Tell us a little more, at least 10 characters');
      return;
    }
    final saved = await context.read<CollectionCubit<Dispute>>().add(
      Dispute(
        id: newId(),
        transactionId: t.id,
        reason: _reason,
        openedAt: DateTime.now(),
        details: _details.text.trim(),
      ),
    );
    if (saved && mounted) context.toast('Report sent');
  }

  Future<void> _withdraw(Dispute dispute) async {
    final cubit = context.read<CollectionCubit<Dispute>>();
    final confirmed = await context.confirm(
      title: 'Withdraw this report?',
      message: 'We stop looking into the purchase.',
      action: 'Withdraw',
    );
    if (confirmed) await cubit.update(dispute.closed());
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final t = bank.transaction(widget.transactionId);
    final existing = bank.disputes
        .where((d) => d.transactionId == widget.transactionId && !d.isClosed)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'Report a problem' : 'Your report'),
      ),
      body: t == null
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Transaction not found',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                DetailCard(
                  rows: [
                    DetailRow('Purchase', t.title),
                    DetailRow('Amount', Fmt.money(-t.amount)),
                    DetailRow('Date', Fmt.date(t.date)),
                  ],
                ),
                if (existing != null)
                  _OpenReport(
                    dispute: existing,
                    onWithdraw: () => _withdraw(existing),
                  )
                else ...[
                  const SectionHeader('What went wrong?'),
                  RadioGroup<DisputeReason>(
                    groupValue: _reason,
                    onChanged: (value) =>
                        setState(() => _reason = value ?? _reason),
                    child: Card(
                      child: Column(
                        children: [
                          for (final r in DisputeReason.values)
                            RadioListTile<DisputeReason>(
                              value: r,
                              title: Text(r.label),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Gap.lg),
                  TextField(
                    key: const ValueKey('details'),
                    controller: _details,
                    minLines: 3,
                    maxLines: 6,
                    maxLength: 400,
                    decoration: InputDecoration(
                      labelText: 'What happened?',
                      alignLabelWithHint: true,
                      errorText: _error,
                    ),
                  ),
                  if (_reason == DisputeReason.notMe)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.md),
                      child: Text(
                        'Freeze the card on the Cards tab while we look into '
                        'it.',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: () => _submit(t),
                    child: const Text('Send report'),
                  ),
                ],
              ],
            ),
    );
  }
}

class _OpenReport extends StatelessWidget {
  const _OpenReport({required this.dispute, required this.onWithdraw});

  final Dispute dispute;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final decision = dispute.openedAt.add(const Duration(days: 10));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Progress'),
        for (final (done, title, detail) in [
          (true, 'Report received', Fmt.date(dispute.openedAt)),
          (true, 'Reviewing with the merchant', 'In progress'),
          (false, 'Decision', 'Expected by ${Fmt.date(decision)}'),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: done
                  ? const Color(0xFF1F9D61)
                  : context.colors.onSurfaceVariant,
            ),
            title: Text(title),
            subtitle: Text(detail),
          ),
        const SectionHeader('What you told us'),
        Text(dispute.reason.label, style: context.text.titleSmall),
        const SizedBox(height: 4),
        Text(dispute.details, style: context.text.bodyMedium),
        const SizedBox(height: Gap.xl),
        OutlinedButton(
          onPressed: onWithdraw,
          child: const Text('Withdraw report'),
        ),
      ],
    );
  }
}
