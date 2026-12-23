import 'package:vaultbank/core/core.dart';

import '../../domain/payment.dart';
import '../bank_context.dart';
import '../cubits/payments_cubit.dart';
import '../widgets/fields.dart';
import 'receipt_page.dart';

/// Last look at a payment, with warnings, before the money leaves.
class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.fromId,
    required this.payeeId,
    required this.amount,
    required this.note,
  });

  final String fromId;
  final String payeeId;
  final double amount;
  final String note;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  String? _error;

  Future<void> _send() async {
    final result = await context.read<PaymentsCubit>().pay(
      fromId: widget.fromId,
      payeeId: widget.payeeId,
      amount: widget.amount,
      note: widget.note,
    );
    if (!mounted) return;
    final receipt = result.receipt;
    if (receipt == null) {
      setState(() => _error = result.problem);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptPage(transactionId: receipt.id),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bank = context.watchBank();
    final payee = bank.payee(widget.payeeId);
    final from = bank.account(widget.fromId);
    final busy = context.watch<PaymentsCubit>().state;
    final now = DateTime.now();
    final duplicate = PaymentPolicy.likelyDuplicate(
      bank.transactions,
      payeeId: widget.payeeId,
      amount: widget.amount,
      now: now,
    );
    final isNew = bank.paymentsTo(widget.payeeId).isEmpty;
    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Center(child: Avatar(payee?.name ?? '?', size: 68)),
          const SizedBox(height: Gap.md),
          Text(
            Fmt.money(widget.amount),
            textAlign: TextAlign.center,
            style: context.text.displaySmall,
          ),
          Text(
            'to ${payee?.name ?? 'deleted payee'}',
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
          const SizedBox(height: Gap.xl),
          DetailCard(
            rows: [
              DetailRow('Bank', payee?.bank ?? ''),
              DetailRow('Account number', payee?.number ?? ''),
              DetailRow('From', from?.name ?? ''),
              if (from != null)
                DetailRow(
                  'Balance after',
                  Fmt.money(from.balance - widget.amount),
                ),
              const DetailRow('Fee', 'Free'),
              if (widget.note.isNotEmpty) DetailRow('Message', widget.note),
            ],
          ),
          if (duplicate != null)
            _Warning(
              'You sent ${Fmt.money(widget.amount)} to ${payee?.name} '
              '${Fmt.ago(duplicate.date)}. Is this a second payment?',
            )
          else if (isNew)
            const _Warning(
              'This is your first payment to this person. Check the account '
              'number with them, a payment cannot be called back.',
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Text(
                _error!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: busy || payee == null ? null : _send,
            child: Text(busy ? 'Sending' : 'Send ${Fmt.money(widget.amount)}'),
          ),
          TextButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Change something'),
          ),
        ],
      ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Gap.md),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.shield_outlined, size: 21, color: context.colors.onSurface),
        const SizedBox(width: Gap.md),
        Expanded(child: Text(message, style: context.text.bodyMedium)),
      ],
    ),
  );
}
