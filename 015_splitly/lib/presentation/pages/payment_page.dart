import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import 'group_page.dart';

/// One recorded payment, which can be taken back.
class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key, required this.paymentId});

  final String paymentId;

  Future<void> _delete(BuildContext context, Payment payment) async {
    final cubit = context.read<CollectionCubit<Payment>>();
    if (!await cubit.remove(payment.id) || !context.mounted) return;
    context
      ..undoable('Payment deleted', () => cubit.add(payment))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final payment = book.payments.where((p) => p.id == paymentId).firstOrNull;
    if (payment == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.handshake_outlined,
          title: 'This payment was deleted',
        ),
      );
    }
    final group = book.group(payment.groupId);
    final currency = group?.currency ?? Currency.usd;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        actions: [
          IconButton(
            tooltip: 'Delete payment',
            onPressed: () => _delete(context, payment),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
            child: AvatarStack(
              [payment.from, payment.to],
              book: book,
              size: 84,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            currency.format(payment.cents),
            textAlign: TextAlign.center,
            style: context.text.displaySmall,
          ),
          Text(
            '${book.nameOf(payment.from)} paid ${book.inlineNameOf(payment.to)}',
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
          const SizedBox(height: Gap.xl),
          PickerRow(label: 'Date', value: Fmt.date(payment.date), onTap: null),
          const SizedBox(height: Gap.sm),
          PickerRow(label: 'Method', value: payment.method.label, onTap: null),
          if (payment.note.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            PickerRow(label: 'Note', value: payment.note, onTap: null),
          ],
          if (group != null) ...[
            const SizedBox(height: Gap.xl),
            OutlinedButton(
              onPressed: () => context.push<void>(GroupPage(groupId: group.id)),
              child: Text('Open ${group.name}'),
            ),
          ],
        ],
      ),
    );
  }
}
