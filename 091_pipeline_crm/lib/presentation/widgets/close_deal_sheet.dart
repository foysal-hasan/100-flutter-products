import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../cubits/sales_desk.dart';

/// Confirms the outcome: the final value for a win, the reason for a loss.
class CloseDealSheet extends StatefulWidget {
  const CloseDealSheet(this.deal, {super.key, required this.won});

  final Deal deal;
  final bool won;

  @override
  State<CloseDealSheet> createState() => _CloseDealSheetState();
}

class _CloseDealSheetState extends State<CloseDealSheet> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(
    text: widget.deal.value.toStringAsFixed(0),
  );
  LossReason? _reason;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    final desk = SalesDesk.of(context);
    if (widget.won) {
      if (!_form.currentState!.validate()) return;
      final value = double.parse(_value.text.replaceAll(',', ''));
      desk.moveDeal(widget.deal.withValue(value), DealStage.won);
    } else {
      desk.moveDeal(widget.deal, DealStage.lost, reason: _reason);
    }
    context
      ..toast(widget.won ? 'Deal won. Well done!' : 'Deal closed as lost')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.won ? 'Close as won' : 'Why was it lost?',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: 4),
      Text(
        widget.won
            ? 'Confirm the agreed value. It counts towards your target.'
            : 'The reason feeds the loss analysis in Insights.',
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 16),
      if (widget.won)
        Form(
          key: _form,
          child: TextFormField(
            controller: _value,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Final value'),
            validator: Validators.number(min: 1, max: 1e9),
          ),
        )
      else
        RadioGroup<LossReason>(
          groupValue: _reason,
          onChanged: (r) => setState(() => _reason = r),
          child: Column(
            children: [
              for (final reason in LossReason.values)
                RadioListTile<LossReason>(
                  contentPadding: EdgeInsets.zero,
                  value: reason,
                  title: Text(reason.label),
                ),
            ],
          ),
        ),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: widget.won || _reason != null ? _save : null,
        child: Text(widget.won ? 'Mark as won' : 'Close deal'),
      ),
    ],
  );
}
