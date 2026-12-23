import 'package:flutter/services.dart';
import 'package:invoicely/core/core.dart';

import '../../domain/invoice.dart';
import '../books.dart';

enum _Tone { friendly, direct, firm }

/// Drafts a payment reminder to paste into any mail app.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({super.key, required this.view});

  final InvoiceView view;

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late _Tone _tone = switch (widget.view.daysLate) {
    <= 7 => _Tone.friendly,
    <= 30 => _Tone.direct,
    _ => _Tone.firm,
  };

  Future<void> _copy(String message) async {
    final invoices = context.store<Invoice>();
    await Clipboard.setData(ClipboardData(text: message));
    invoices.update(widget.view.invoice.remind(DateTime.now()));
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast('Copied and noted in the history');
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final business = context.business;
    final name =
        context.watchClient(view.invoice.clientId)?.name.split(' ').first ??
        'there';
    final code = business.code(view.invoice.number);
    final amount = context.money(view.balance);
    final due = Fmt.date(view.invoice.due);
    final late = view.daysLate > 0;
    final body = switch (_tone) {
      _Tone.friendly =>
        'A quick note about invoice $code for $amount, '
            '${late ? 'which was due on $due' : 'due on $due'}. '
            'If it is already on its way, please ignore this.',
      _Tone.direct =>
        'Invoice $code for $amount ${late ? 'was due on $due and is still open' : 'is due on $due'}. '
            'Could you let me know when I can expect the payment?',
      _Tone.firm =>
        'Invoice $code for $amount is ${late ? '${view.daysLate} days overdue' : 'due on $due'}. '
            'Please settle it within seven days, or contact me today if something is holding it up.',
    };
    final message =
        'Hi $name,\n\n$body\n\nPay to: ${business.payTo}\n\nThank you,\n${business.name}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Payment reminder', style: context.text.headlineSmall),
        SegmentedButton<_Tone>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: _Tone.friendly, label: Text('Friendly')),
            ButtonSegment(value: _Tone.direct, label: Text('Direct')),
            ButtonSegment(value: _Tone.firm, label: Text('Firm')),
          ],
          selected: {_tone},
          onSelectionChanged: (v) => setState(() => _tone = v.first),
        ),
        AppCard(child: SelectableText(message, style: context.text.bodyMedium)),
        FilledButton.icon(
          onPressed: () => _copy(message),
          icon: const Icon(Icons.copy_rounded, size: 20),
          label: const Text('Copy reminder'),
        ),
      ],
    );
  }
}
