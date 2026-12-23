import 'package:flutter/services.dart';
import 'package:posly/core/core.dart';

import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/receipt_paper.dart';

/// Plain text receipt for messages.
String receiptText(Sale sale, Preferences preferences) => [
  preferences.shopName,
  'Receipt ${sale.number}, ${Fmt.date(sale.date)} ${Fmt.time(sale.date)}',
  '',
  for (final l in sale.ticket.lines)
    '${l.quantity} x ${l.name}${l.details.isEmpty ? '' : ' (${l.details})'}  ${preferences.money(l.totalCents)}',
  '',
  'Tax  ${preferences.money(sale.ticket.taxCents)}',
  'Total  ${preferences.money(sale.ticket.totalCents)}',
  '',
  preferences.receiptFooter,
].join('\n');

/// Shown right after a sale.
class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.saleId});

  final String saleId;

  @override
  Widget build(BuildContext context) {
    final sale = context.watch<CollectionCubit<Sale>>().byId(saleId);
    if (sale == null) return Scaffold(appBar: AppBar());
    final change = sale.changeCents;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        actions: [
          IconButton(
            tooltip: 'Copy receipt as text',
            onPressed: () {
              final preferences = context.read<PreferencesCubit>().state;
              Clipboard.setData(
                ClipboardData(text: receiptText(sale, preferences)),
              );
              context.toast('Receipt copied');
            },
            icon: const Icon(Icons.copy_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 56,
            color: Color(0xFF059669),
          ),
          const SizedBox(height: 8),
          Text(
            change > 0 ? 'Give ${context.money(change)} change' : 'Paid',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Muted('Sale ${sale.number} is saved', center: true),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: ReceiptPaper(sale),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: FilledButton(
          onPressed: () => context.pop<void>(),
          child: const Text('New sale'),
        ),
      ),
    );
  }
}
