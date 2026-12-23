import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import 'kit.dart';

/// Editable part of an expense.
class SplitDraft {
  SplitDraft(this.envelopeId, [double? amount])
    : field = TextEditingController(text: amount?.toStringAsFixed(2));

  String? envelopeId;
  final TextEditingController field;

  double get amount => MoneyField.parse(field.text);

  void dispose() => field.dispose();
}

/// One envelope picker, or several with amounts once the expense is split.
class SplitEditor extends StatelessWidget {
  const SplitEditor({
    super.key,
    required this.drafts,
    required this.choices,
    required this.total,
    required this.onChanged,
    required this.onEdited,
    this.error,
  });

  final List<SplitDraft> drafts;
  final List<EnvelopeStatus> choices;
  final double total;
  final String? error;

  /// Called with a new list when a part is added or removed.
  final ValueChanged<List<SplitDraft>> onChanged;

  /// Called when an existing part changes.
  final VoidCallback onEdited;

  double get _left => roundCents(total - sumMoney(drafts.map((d) => d.amount)));

  void _add() {
    if (drafts.length == 1 && total > 0) {
      drafts.single.field.text = total.toStringAsFixed(2);
    }
    onChanged([...drafts, SplitDraft(null, _left > 0 ? _left : null)]);
  }

  @override
  Widget build(BuildContext context) {
    final isSplit = drafts.length > 1;
    final symbol = context.watch<PrefsCubit>().state.symbol;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final draft in drafts)
          Row(
            key: ObjectKey(draft),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Expanded(
                flex: 6,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('split_${draft.envelopeId}'),
                  initialValue: draft.envelopeId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Envelope'),
                  validator: Validators.required,
                  selectedItemBuilder: (_) => [
                    for (final s in choices)
                      Text(s.envelope.name, overflow: TextOverflow.ellipsis),
                  ],
                  items: [
                    for (final s in choices)
                      DropdownMenuItem(
                        value: s.envelope.id,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.envelope.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              context.money(s.available),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    draft.envelopeId = v;
                    onEdited();
                  },
                ),
              ),
              if (isSplit) ...[
                Expanded(
                  flex: 5,
                  child: MoneyField(
                    controller: draft.field,
                    label: 'Amount',
                    symbol: symbol,
                    onChanged: (_) => onEdited(),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove part',
                  onPressed: () =>
                      onChanged(drafts.where((d) => d != draft).toList()),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ],
          ),
        Row(
          children: [
            TextButton.icon(
              onPressed: drafts.length < choices.length ? _add : null,
              icon: const Icon(Icons.call_split_rounded, size: 20),
              label: Text(isSplit ? 'Add another envelope' : 'Split it'),
            ),
            const Spacer(),
            if (isSplit)
              Flexible(
                child: Text(
                  _left == 0
                      ? 'Fully split'
                      : _left > 0
                      ? '${context.money(_left)} left'
                      : '${context.money(-_left)} over',
                  style: context.text.labelLarge?.copyWith(
                    color: _left == 0
                        ? context.colors.primary
                        : context.colors.error,
                  ),
                ),
              ),
          ],
        ),
        if (error != null)
          Text(error!, style: TextStyle(color: context.colors.error)),
      ],
    );
  }
}
